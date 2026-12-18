-- VesperUI :: Components/Window.lua
-- Concept 4 Architecture: Detached Floating Vertical Icon Rail + Frameless Liquid Alabaster Glass Workspace.
-- Features gliding royal-cobalt circular rail highlight, collapse-to-rail minimize mode,
-- breadcrumb + bold page header, expanding pill search, mouse+touch drag & resize, and responsive scaling.

local Services = require(script.Parent.Parent.Core.Services)
local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local Maid = require(script.Parent.Parent.Core.Maid)
local Signal = require(script.Parent.Parent.Core.Signal)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Tooltip = require(script.Parent.Parent.Systems.Tooltip)
local Notification = require(script.Parent.Parent.Systems.Notification)
local Dialog = require(script.Parent.Parent.Systems.Dialog)
local ConfigManager = require(script.Parent.Parent.Systems.ConfigManager)
local MobileToggle = require(script.Parent.Parent.Systems.MobileToggle)
local Tab = require(script.Parent.Tab)

local UserInputService = Services.UserInputService

local Window = {}
Window.__index = Window

export type WindowOptions = {
	Title: string?,
	SubTitle: string?,
	Icon: string?,
	Size: UDim2?,
	MinSize: Vector2?,
	Theme: string?,
	ToggleKey: Enum.KeyCode?,
	ShowSearch: boolean?,
	ShowMobileToggle: boolean?,
	Resizable: boolean?,
	ConfigurationSaving: {
		Enabled: boolean?,
		FolderName: string?,
		FileName: string?,
	}?,
}

local RAIL_WIDTH = 54
local RAIL_GAP = 16

function Window.Create(options: WindowOptions, sharedFlags: { [string]: any }?)
	local self = setmetatable({}, Window)

	if options.Theme then
		ThemeManager.SetTheme(options.Theme, true)
	end

	local workspaceName = options.Title or "Vesper"
	local sheetBaseSize = options.Size or UDim2.fromOffset(660, 470)
	local minSize = options.MinSize or Vector2.new(500, 350)
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightControl
	local showSearch = if options.ShowSearch == nil then true else options.ShowSearch
	local resizable = if options.Resizable == nil then true else options.Resizable

	local maid = Maid.new()
	self._maid = maid
	self._tabs = {}
	self._activeTab = nil
	self._visible = true
	self._minimized = false
	self._toggleKey = toggleKey
	self._workspaceName = workspaceName
	self.Flags = sharedFlags or {}
	self.Destroyed = Signal.new()

	-- Zero-code ConfigurationSaving (debounced auto-save + auto-load)
	self._autoSaveEnabled = false
	self._autoSaveFile = "default"
	self._saveToken = 0
	self._loadingConfig = false
	self._hasLoadedConfig = false
	self.ConfigManager = nil

	if type(options.ConfigurationSaving) == "table" and options.ConfigurationSaving.Enabled then
		self._autoSaveEnabled = true
		self._autoSaveFile = options.ConfigurationSaving.FileName or "default"
		local folder = options.ConfigurationSaving.FolderName or (workspaceName .. "_Configs")
		self.ConfigManager = ConfigManager.new(folder, self)

		-- Automatically restore saved flags shortly after user finishes declaring tabs/controls
		task.delay(0.35, function()
			if not self._hasLoadedConfig and not self._maid._destroyed then
				self:LoadConfiguration()
			end
		end)
	end

	-- Root ScreenGui
	local screenGui = Creator.New("ScreenGui", {
		Name = "VesperUI_" .. workspaceName,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		Parent = Services.GetGuiParent(),
	})
	maid:GiveTask(screenGui)
	self.ScreenGui = screenGui

	-- Overlays
	self._tooltip = Tooltip.new(screenGui)
	maid:GiveTask(self._tooltip)

	self._notifications = Notification.new(screenGui)
	maid:GiveTask(self._notifications)

	-- Transparent root group holding BOTH the Detached Floating Icon Rail & the Frameless Glass Sheet
	local rootGroup = Creator.New("Frame", {
		Name = "VesperRootGroup",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(RAIL_WIDTH + RAIL_GAP + sheetBaseSize.X.Offset, sheetBaseSize.Y.Offset),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 2,
		Parent = screenGui,
	})
	self.Main = rootGroup

	local winScale = Creator.New("UIScale", {
		Scale = 0.92,
		Parent = rootGroup,
	})
	self._winScale = winScale

	local function getResponsiveScale(): number
		local vp = Services.GetViewportSize()
		local targetW = rootGroup.Size.X.Offset
		local targetH = rootGroup.Size.Y.Offset
		local scaleX = (vp.X - 28) / math.max(1, targetW)
		local scaleY = (vp.Y - 28) / math.max(1, targetH)
		return math.clamp(math.min(1, scaleX, scaleY), 0.56, 1)
	end
	self._getResponsiveScale = getResponsiveScale

	-- =========================================================================
	-- 1. DETACHED FLOATING VERTICAL ICON RAIL (Left Capsule — matches Concept 4!)
	-- =========================================================================
	local rail = Creator.New("Frame", {
		Name = "FloatingIconRail",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(RAIL_WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
		Theme = {
			BackgroundColor3 = "Rail",
			BackgroundTransparency = "RailAlpha",
		},
		Parent = rootGroup,
	}, {
		Creator.Corner(27),
		Creator.GlassRim(1.3),
		Creator.Padding(12, 8, 14, 8),
	})
	Creator.AmbientShadow(rail, 27, true)
	self._rail = rail

	local railInner = Creator.New("Frame", {
		Name = "RailStack",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = rail,
	}, {
		Creator.List(10, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top),
	})

	-- Top Brand Spark button (also acts as a subtle drag/collapse handle!)
	local brandBtn = Creator.New("TextButton", {
		Name = "BrandSpark",
		Size = UDim2.fromOffset(38, 38),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 8,
		Parent = railInner,
	}, {
		Creator.PillCorner(),
	})
	local brandIcon = Icons.Create(options.Icon or "spark", 18, ThemeManager.Get("Text"), 9)
	brandIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	brandIcon.Position = UDim2.fromScale(0.5, 0.5)
	brandIcon.Parent = brandBtn
	self._tooltip:Attach(brandBtn, workspaceName .. " — Click to collapse / expand")

	maid:GiveTask(ThemeManager.OnChange(function(palette)
		Icons.SetColor(brandIcon, palette.Text)
	end))

	brandBtn.MouseButton1Click:Connect(function()
		Animator.PressBounce(brandBtn, 0.9)
		self:SetMinimized(not self._minimized)
	end)

	-- Subtle hairline divider below brand spark
	Creator.New("Frame", {
		Name = "RailDivider",
		Size = UDim2.fromOffset(22, 1),
		BackgroundTransparency = 0.35,
		ZIndex = 7,
		Theme = { BackgroundColor3 = "Divider" },
		Parent = railInner,
	})

	-- Tab icons wrapper (holds gliding circular cobalt ActiveOrb behind tab buttons!)
	local railTabsHolder = Creator.New("Frame", {
		Name = "RailTabsHolder",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = railInner,
	})

	local activeOrb = Creator.New("Frame", {
		Name = "ActiveOrb",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(38, 38),
		Visible = false,
		ZIndex = 7,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = railTabsHolder,
	}, {
		Creator.PillCorner(),
		Creator.Stroke("Accent", 3, 0.78),
	})

	local railList = Creator.New("Frame", {
		Name = "RailTabList",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = railTabsHolder,
	}, {
		Creator.List(8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top),
	})

	self._railList = railList
	self._activeOrb = activeOrb

	-- Spacer + Bottom green online status dot (matches Concept 4!)
	local statusWrap = Creator.New("Frame", {
		Name = "StatusWrap",
		Size = UDim2.fromOffset(38, 28),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = railInner,
	})

	local localPlayer = Services.GetLocalPlayer()
	local userText = if localPlayer then localPlayer.DisplayName else "Studio User"
	local statusDot = Creator.New("Frame", {
		Name = "OnlineDot",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -2),
		Size = UDim2.fromOffset(10, 10),
		ZIndex = 9,
		Theme = { BackgroundColor3 = "Success" },
		Parent = statusWrap,
	}, {
		Creator.PillCorner(),
		Creator.Stroke("SurfaceElevated", 2, 0.2),
	})
	self._tooltip:Attach(statusWrap, userText .. " · Online")

	-- =========================================================================
	-- 2. FRAMELESS LIQUID GLASS WORKSPACE SHEET (Right Canvas — matches Concept 4!)
	-- =========================================================================
	local sheet = Creator.New("Frame", {
		Name = "LiquidGlassSheet",
		Position = UDim2.fromOffset(RAIL_WIDTH + RAIL_GAP, 0),
		Size = UDim2.new(0, sheetBaseSize.X.Offset, 1, 0),
		ClipsDescendants = false,
		ZIndex = 3,
		Theme = {
			BackgroundColor3 = "Glass",
			BackgroundTransparency = "GlassAlpha",
		},
		Parent = rootGroup,
	}, {
		Creator.Corner(22),
		Creator.GlassRim(1.4),
	})
	Creator.AmbientShadow(sheet, 22, false)
	self._sheet = sheet

	local sheetScale = Creator.New("UIScale", {
		Scale = 1,
		Parent = sheet,
	})
	self._sheetScale = sheetScale

	-- Clipped interior of glass sheet
	local sheetClip = Creator.New("Frame", {
		Name = "SheetInterior",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = sheet,
	}, {
		Creator.Corner(22),
	})

	-- Delicate top-to-bottom specular frosted light sheen inside glass sheet
	Creator.New("Frame", {
		Name = "GlassSheen",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.88,
		ZIndex = 4,
		Parent = sheetClip,
	}, {
		Creator.New("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0.0, 0.0),
				NumberSequenceKeypoint.new(0.35, 0.85),
				NumberSequenceKeypoint.new(1.0, 1.0),
			}),
		}),
	})

	-- Airy Integrated Header (78px — breadcrumb + bold page title on left, pill search + window controls on right)
	local header = Creator.New("Frame", {
		Name = "WorkspaceHeader",
		Size = UDim2.new(1, 0, 0, 78),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = sheetClip,
	}, {
		Creator.Padding(18, 24, 8, 24),
	})

	local titleBlock = Creator.New("Frame", {
		Name = "TitleBlock",
		Size = UDim2.new(0.52, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = header,
	}, {
		Creator.List(2),
	})

	local breadcrumbLabel = Creator.New("TextLabel", {
		Name = "Breadcrumb",
		Size = UDim2.new(1, 0, 0, 15),
		BackgroundTransparency = 1,
		Text = workspaceName .. " / Controls",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
		Theme = { TextColor3 = "TextMuted" },
		Parent = titleBlock,
	})
	self._breadcrumbLabel = breadcrumbLabel

	local activeTabLabel = Creator.New("TextLabel", {
		Name = "PageTitle",
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.GothamBold,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
		Theme = { TextColor3 = "Text" },
		Parent = titleBlock,
	})
	self._activeTabLabel = activeTabLabel

	-- Right header controls (Pill Search Bar + Minimize-to-Rail + Hide)
	local rightControls = Creator.New("Frame", {
		Name = "HeaderControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0.48, 0, 0, 34),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = header,
	}, {
		Creator.List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center),
	})

	if showSearch then
		local searchFrame = Creator.New("Frame", {
			Name = "SearchPill",
			Size = UDim2.fromOffset(174, 34),
			ZIndex = 8,
			Theme = {
				BackgroundColor3 = "Surface",
				BackgroundTransparency = "CardAlpha",
			},
			Parent = rightControls,
		}, {
			Creator.PillCorner(),
			Creator.Padding(0, 12, 0, 12),
		})
		local searchStroke = Creator.Stroke("Stroke", 1, 0.2)
		searchStroke.Parent = searchFrame

		local sIcon = Icons.Create("search-vector", 13, ThemeManager.Get("TextMuted"), 9)
		sIcon.AnchorPoint = Vector2.new(0, 0.5)
		sIcon.Position = UDim2.new(0, 0, 0.5, 0)
		sIcon.Parent = searchFrame

		local searchBox = Creator.New("TextBox", {
			Name = "SearchBox",
			Position = UDim2.fromOffset(20, 0),
			Size = UDim2.new(1, -20, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Search...",
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			ZIndex = 9,
			Theme = {
				TextColor3 = "Text",
				PlaceholderColor3 = "TextMuted",
			},
			Parent = searchFrame,
		})

		searchBox.Focused:Connect(function()
			Animator.Tween(searchStroke, { Color = ThemeManager.Get("Accent"), Transparency = 0 }, "Snappy")
			Animator.Tween(searchFrame, { Size = UDim2.fromOffset(204, 34) }, "Smooth")
		end)
		searchBox.FocusLost:Connect(function()
			Animator.Tween(searchStroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.2 }, "Snappy")
			if searchBox.Text == "" then
				Animator.Tween(searchFrame, { Size = UDim2.fromOffset(174, 34) }, "Smooth")
			end
		end)
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = searchBox.Text
			for _, tab in ipairs(self._tabs) do
				tab:ApplySearch(q)
			end
		end)
	end

	local function makeCircleBtn(iconName: string, hoverColorToken: string, tipText: string, onClick: () -> ())
		local b = Creator.New("TextButton", {
			Name = "Btn_" .. iconName,
			Size = UDim2.fromOffset(32, 32),
			BackgroundTransparency = 0,
			Text = "",
			ZIndex = 9,
			Theme = { BackgroundColor3 = "Surface" },
			Parent = rightControls,
		}, {
			Creator.PillCorner(),
			Creator.Stroke("Stroke", 1, 0.25),
		})
		local ico = Icons.Create(iconName, 11, ThemeManager.Get("TextSecondary"), 10)
		ico.AnchorPoint = Vector2.new(0.5, 0.5)
		ico.Position = UDim2.fromScale(0.5, 0.5)
		ico.Parent = b

		b.MouseEnter:Connect(function()
			Animator.Tween(b, { BackgroundColor3 = ThemeManager.Get("SurfaceHover") }, "Snappy")
			Icons.SetColor(ico, ThemeManager.Get(hoverColorToken))
		end)
		b.MouseLeave:Connect(function()
			Animator.Tween(b, { BackgroundColor3 = ThemeManager.Get("Surface") }, "Snappy")
			Icons.SetColor(ico, ThemeManager.Get("TextSecondary"))
		end)
		b.MouseButton1Click:Connect(onClick)
		self._tooltip:Attach(b, tipText)
		return b
	end

	makeCircleBtn("minimize", "Accent", "Collapse to Floating Rail", function()
		self:SetMinimized(true)
	end)

	makeCircleBtn("close", "Danger", "Hide UI (" .. toggleKey.Name .. " to reopen)", function()
		self:SetVisible(false)
	end)

	-- Subtle hairline separating header from Bento workspace
	Creator.New("Frame", {
		Name = "HeaderLine",
		Position = UDim2.new(0, 24, 0, 77),
		Size = UDim2.new(1, -48, 0, 1),
		BackgroundTransparency = 0.45,
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Divider" },
		Parent = sheetClip,
	})

	-- Bento Page Host
	local pageHost = Creator.New("Frame", {
		Name = "PageHost",
		Position = UDim2.fromOffset(0, 82),
		Size = UDim2.new(1, 0, 1, -82),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = sheetClip,
	})
	self._pageHost = pageHost

	-- Dragging (Mouse + Touch) from Header OR Floating Rail background
	local dragging = false
	local dragStart = Vector2.zero
	local startPos = rootGroup.Position

	local function beginDrag(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = rootGroup.Position
		end
	end

	header.InputBegan:Connect(beginDrag)
	rail.InputBegan:Connect(beginDrag)

	-- Bottom-right Resize Handle
	local resizing = false
	local resizeStart = Vector2.zero
	local resizeStartSheetW = sheetBaseSize.X.Offset
	local resizeStartH = sheetBaseSize.Y.Offset

	if resizable then
		local resizeHandle = Creator.New("TextButton", {
			Name = "ResizeHandle",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -6, 1, -6),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 20,
			Parent = sheetClip,
		})
		local resizeIco = Icons.Create("resize", 12, ThemeManager.Get("TextMuted"), 21)
		resizeIco.AnchorPoint = Vector2.new(0.5, 0.5)
		resizeIco.Position = UDim2.fromScale(0.5, 0.5)
		resizeIco.Parent = resizeHandle

		resizeHandle.MouseEnter:Connect(function()
			Icons.SetColor(resizeIco, ThemeManager.Get("Accent"))
		end)
		resizeHandle.MouseLeave:Connect(function()
			Icons.SetColor(resizeIco, ThemeManager.Get("TextMuted"))
		end)
		resizeHandle.InputBegan:Connect(function(input)
			if not self._minimized and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				resizing = true
				resizeStart = Vector2.new(input.Position.X, input.Position.Y)
				resizeStartSheetW = sheet.Size.X.Offset
				resizeStartH = rootGroup.Size.Y.Offset
			end
		end)
	end

	maid:GiveTask(UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if dragging then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			rootGroup.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		elseif resizing then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStart
			local scale = math.max(0.5, winScale.Scale)
			local newSheetW = math.max(minSize.X, resizeStartSheetW + delta.X / scale)
			local newH = math.max(minSize.Y, resizeStartH + delta.Y / scale)
			sheet.Size = UDim2.new(0, newSheetW, 1, 0)
			rootGroup.Size = UDim2.fromOffset(RAIL_WIDTH + RAIL_GAP + newSheetW, newH)
		end
	end))

	maid:GiveTask(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			resizing = false
		end
	end))

	-- Keyboard visibility toggle
	maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == self._toggleKey then
			self:Toggle()
		end
	end))

	-- Viewport resize responsiveness
	local cam = Services.Workspace.CurrentCamera
	if cam then
		maid:GiveTask(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if self._visible then
				Animator.Tween(winScale, { Scale = getResponsiveScale() }, "Snappy")
			end
		end))
	end

	-- Mobile floating glass orb toggle
	local showMobile = if options.ShowMobileToggle ~= nil then options.ShowMobileToggle else Services.HasTouch()
	if showMobile then
		self._mobileToggle = MobileToggle.Create(screenGui, maid, {
			Icon = options.Icon or "spark",
			OnToggle = function()
				self:Toggle()
			end,
		})
		maid:GiveTask(self._mobileToggle)
	end

	-- Entrance spring animation
	Animator.Tween(winScale, { Scale = getResponsiveScale() }, "Spring")

	return self
end

function Window:AddTab(options: (Tab.TabOptions | string)?)
	local tab = Tab.Create(self, options)
	table.insert(self._tabs, tab)
	if #self._tabs == 1 then
		self:SelectTab(tab)
	end
	return tab
end

Window.CreateTab = Window.AddTab

-- Signature 1-line Liquid Glass Home Dashboard (inspired by Luna's Home Tab)
function Window:CreateHomeTab(options: {
	Title: string?,
	Icon: string?,
	Subtitle: string?,
	Badge: string?,
	DiscordInvite: string?,
	Changelog: { string }?,
	Credits: string?,
	ShowStats: boolean?,
	ShowThemeSwitcher: boolean?,
}?)
	local opts = options or {}
	local tab = self:AddTab({
		Title = opts.Title or "Home",
		Icon = opts.Icon or "home",
	})

	local player = Services.GetLocalPlayer()
	local displayName = if player then player.DisplayName else "Studio Developer"
	local userHandle = if player then ("@" .. player.Name) else "@Studio"

	-- Welcome Hero Banner
	tab:AddParagraph({
		Title = "Welcome back, " .. displayName,
		Content = opts.Subtitle or (userHandle .. " · Everything is running smoothly on " .. self._workspaceName .. "."),
		Icon = "spark",
		Accent = true,
		Badge = opts.Badge or "ONLINE",
		FullWidth = true,
	})

	-- Live Performance Bento Card (FPS + Ping)
	if opts.ShowStats ~= false then
		local statsCard = tab:AddParagraph({
			Title = "Session Telemetry",
			Content = "Measuring FPS & latency...",
			Icon = "bolt",
			FullWidth = false,
			Column = "Left",
		})

		local frames = 0
		local elapsed = 0
		local statsService: any = nil
		pcall(function()
			statsService = game:GetService("Stats")
		end)

		self._maid:GiveTask(Services.RunService.RenderStepped:Connect(function(dt)
			frames += 1
			elapsed += dt
			if elapsed >= 0.5 then
				local fps = math.floor(frames / elapsed + 0.5)
				frames = 0
				elapsed = 0

				local pingText = "Local"
				if statsService then
					local ok, pingVal = pcall(function()
						return statsService.Network.ServerStatsItem["Data Ping"]:GetValue()
					end)
					if ok and type(pingVal) == "number" then
						pingText = tostring(math.floor(pingVal + 0.5)) .. " ms"
					end
				end

				statsCard:SetContent(string.format("Framerate: %d FPS  ·  Ping: %s\nTheme: %s", fps, pingText, ThemeManager.CurrentName))
			end
		end))
	end

	-- Quick Glass Theme Switcher on Home Dashboard
	if opts.ShowThemeSwitcher ~= false then
		tab:AddDropdown({
			Title = "Quick Theme",
			Values = ThemeManager.GetThemeNames(),
			Default = ThemeManager.CurrentName,
			Column = "Right",
			Callback = function(themeName)
				if themeName then
					ThemeManager.SetTheme(themeName, false)
				end
			end,
		})
	end

	-- Optional 1-click Discord / Community Invite Card
	if opts.DiscordInvite and opts.DiscordInvite ~= "" then
		local invite = opts.DiscordInvite
		tab:AddButton({
			Title = "Join Community",
			Description = "Copy invite: " .. invite,
			Variant = "Primary",
			Icon = "globe",
			Column = "Left",
			Callback = function()
				local copied = Services.SetClipboard(invite)
				self:Notify({
					Title = if copied then "Invite Copied" else "Community Link",
					Content = if copied then ("Copied " .. invite .. " to your clipboard!") else invite,
					Type = "Success",
					Duration = 3.5,
				})
			end,
		})
	end

	-- Optional Changelog Bento Card
	if type(opts.Changelog) == "table" and #opts.Changelog > 0 then
		tab:AddParagraph({
			Title = "What's New",
			Content = table.concat(opts.Changelog, "\n"),
			Icon = "star",
			FullWidth = false,
			Column = "Right",
		})
	end

	-- Optional Credits Bento Card
	if opts.Credits and opts.Credits ~= "" then
		tab:AddParagraph({
			Title = "Credits",
			Content = opts.Credits,
			Icon = "info",
			FullWidth = true,
		})
	end

	return tab
end

Window.AddHomeTab = Window.CreateHomeTab

function Window:SelectTab(targetTab: any)
	if self._activeTab == targetTab then
		return
	end
	for _, tab in ipairs(self._tabs) do
		tab:_setActive(tab == targetTab)
	end
	self._activeTab = targetTab
	self._activeTabLabel.Text = targetTab.Title
	self._breadcrumbLabel.Text = self._workspaceName .. " / " .. targetTab.Title

	-- Glide circular Accent orb smoothly behind the selected icon on the Floating Rail
	task.defer(function()
		if not targetTab._navBtn or not targetTab._navBtn.Parent then
			return
		end
		local relY = targetTab._navBtn.AbsolutePosition.Y - self._railList.AbsolutePosition.Y
		self._activeOrb.Visible = true
		Animator.Tween(self._activeOrb, {
			Position = UDim2.new(0.5, 0, 0, relY),
		}, "Silk")
	end)
end

function Window:RegisterFlag(flag: string, control: any)
	self.Flags[flag] = control

	if self._autoSaveEnabled and control and control.Changed and type(control.Changed.Connect) == "function" then
		local conn = control.Changed:Connect(function()
			if self._loadingConfig or not self._autoSaveEnabled or not self.ConfigManager then
				return
			end
			self._saveToken += 1
			local token = self._saveToken
			task.delay(0.6, function()
				if token == self._saveToken and self.ConfigManager and not self._maid._destroyed then
					self.ConfigManager:Save(self._autoSaveFile)
				end
			end)
		end)
		self._maid:GiveTask(conn)
	end
end

function Window:SaveConfiguration(fileName: string?): (boolean, string)
	if not self.ConfigManager then
		self.ConfigManager = ConfigManager.new(self._workspaceName .. "_Configs", self)
	end
	return self.ConfigManager:Save(fileName or self._autoSaveFile)
end

function Window:LoadConfiguration(fileName: string?): (boolean, string)
	self._hasLoadedConfig = true
	if not self.ConfigManager then
		self.ConfigManager = ConfigManager.new(self._workspaceName .. "_Configs", self)
	end
	self._loadingConfig = true
	local ok, msg = self.ConfigManager:Load(fileName or self._autoSaveFile)
	self._loadingConfig = false
	return ok, msg
end

function Window:SetTitle(newWorkspaceName: string)
	self._workspaceName = newWorkspaceName
	if self._activeTab then
		self._breadcrumbLabel.Text = newWorkspaceName .. " / " .. self._activeTab.Title
	end
end

function Window:SetToggleKey(keyCode: Enum.KeyCode)
	self._toggleKey = keyCode
end

-- Collapse-to-Rail mode: smoothly hides the glass sheet leaving ONLY the floating vertical icon rail!
function Window:SetMinimized(minimized: boolean)
	self._minimized = minimized == true
	if self._minimized then
		Animator.Tween(self._sheetScale, { Scale = 0.92 }, "Exit", function()
			if self._minimized and self._sheet then
				self._sheet.Visible = false
			end
		end)
	else
		self._sheet.Visible = true
		self._sheetScale.Scale = 0.93
		Animator.Tween(self._sheetScale, { Scale = 1 }, "Spring")
	end
end

function Window:SetVisible(visible: boolean)
	self._visible = visible == true
	if self._visible then
		self.Main.Visible = true
		self._winScale.Scale = self._getResponsiveScale() * 0.92
		Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() }, "Spring")
	else
		Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() * 0.9 }, "Exit", function()
			if not self._visible and self.Main then
				self.Main.Visible = false
			end
		end)
	end
end

function Window:Toggle()
	self:SetVisible(not self._visible)
end

function Window:Notify(options: Notification.NotifyOptions)
	return self._notifications:Notify(options)
end

function Window:Dialog(options: Dialog.DialogOptions)
	return Dialog.Show(self.ScreenGui, options)
end

function Window:Destroy()
	self.Destroyed:Fire()
	self.Destroyed:Destroy()
	self._maid:Destroy()
end

return Window
