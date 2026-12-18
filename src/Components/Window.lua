-- VesperUI :: Components/Window.lua
-- VesperUI v3.1 Midnight Slate Bento Dashboard:
--   • Official Logo B (Geometric V + Evening Star) in topbar & compact square minimize box (56x56)
--   • +20% generous desktop layout (912x588 default, responsive auto-scaling on small/mobile viewports)
--   • Pipe-separated topbar (Logo + Title | Invite | Version + expandable search, minimize-to-logo, close)
--   • Collapsible sidebar with Tier/Plan header, gliding sky-blue indicator, & 6-dot collapse grip
--   • Built-in default Configs tab (always pinned at bottom of sidebar: Theme, Accent, Transparency, Scale, Presets, Unload)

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
	Invite: string?,
	Version: string?,
	UserTitle: string?,
	UserSubtitle: string?,
	Icon: string?,
	Size: UDim2?,
	MinSize: Vector2?,
	SidebarWidth: number?,
	Theme: string?,
	Transparency: number?,
	ToggleKey: Enum.KeyCode?,
	ShowSearch: boolean?,
	ShowMobileToggle: boolean?,
	DefaultConfigsTab: boolean?,
	Resizable: boolean?,
	ConfigurationSaving: {
		Enabled: boolean?,
		FolderName: string?,
		FileName: string?,
	}?,
}

local TOPBAR_HEIGHT = 48
local COLLAPSED_SIDEBAR_WIDTH = 56

function Window.Create(options: WindowOptions, sharedFlags: { [string]: any }?)
	local self = setmetatable({}, Window)

	if options.Theme then
		ThemeManager.SetTheme(options.Theme, true)
	end

	local titleText = options.Title or "Vesper"
	local inviteText = if options.Invite and options.Invite ~= "" then options.Invite else (options.SubTitle or "")
	local versionText = options.Version or ""
	local iconName = options.Icon or "vesper"
	-- +20% larger default size (912x588 vs 760x490)
	local baseSize = options.Size or UDim2.fromOffset(912, 588)
	local minSize = options.MinSize or Vector2.new(660, 420)
	local sidebarWidth = options.SidebarWidth or 176
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightControl
	local showSearch = if options.ShowSearch == nil then true else options.ShowSearch
	local resizable = if options.Resizable == nil then true else options.Resizable
	local enableDefaultConfigs = if options.DefaultConfigsTab == nil then true else options.DefaultConfigsTab
	local initialTransparency = math.clamp(options.Transparency or ThemeManager.Get("WindowAlpha") or 0.02, 0, 0.55)

	local localPlayer = Services.GetLocalPlayer()
	local userTitle = if options.UserTitle and options.UserTitle ~= ""
		then options.UserTitle
		else (if localPlayer then localPlayer.DisplayName else "Premium")
	local userSubtitle = if options.UserSubtitle and options.UserSubtitle ~= ""
		then options.UserSubtitle
		else (if localPlayer then ("@" .. localPlayer.Name) else "Lifetime")

	local maid = Maid.new()
	self._maid = maid
	self._tabs = {}
	self._userTabOrder = 0
	self._activeTab = nil
	self._visible = true
	self._minimized = false
	self._sidebarCollapsed = false
	self._sidebarWidth = sidebarWidth
	self._toggleKey = toggleKey
	self._workspaceName = titleText
	self._savedSize = baseSize
	self._userScale = 1.0
	self._userTransparency = initialTransparency
	self._miniBoxPlaced = false
	self.Flags = sharedFlags or {}
	self.Destroyed = Signal.new()

	-- Zero-code ConfigurationSaving (debounced auto-save + auto-load)
	self._autoSaveEnabled = false
	self._autoSaveFile = "default"
	self._saveToken = 0
	self._loadingConfig = false
	self._hasLoadedConfig = false

	local cfgFolder = (type(options.ConfigurationSaving) == "table" and options.ConfigurationSaving.FolderName)
		or (titleText .. "_Configs")
	self.ConfigManager = ConfigManager.new(cfgFolder, self)

	if type(options.ConfigurationSaving) == "table" and options.ConfigurationSaving.Enabled then
		self._autoSaveEnabled = true
		self._autoSaveFile = options.ConfigurationSaving.FileName or "default"

		task.delay(0.35, function()
			if not self._hasLoadedConfig and not self._maid._destroyed then
				self:LoadConfiguration()
			end
		end)
	end

	-- Root ScreenGui
	local screenGui = Creator.New("ScreenGui", {
		Name = "VesperUI_" .. titleText,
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

	-- =========================================================================
	-- MAIN WINDOW SHELL (912x588 default — +20% spacious pro layout)
	-- =========================================================================
	local main = Creator.New("Frame", {
		Name = "VesperWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = baseSize,
		BackgroundTransparency = initialTransparency,
		ClipsDescendants = false,
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Canvas" },
		Parent = screenGui,
	}, {
		Creator.Corner(11),
		Creator.Stroke("StrokeStrong", 1, 0),
	})
	self.Main = main

	Creator.AmbientShadow(main, 11, false)

	local winScale = Creator.New("UIScale", {
		Scale = 0.93,
		Parent = main,
	})
	self._winScale = winScale

	local function getResponsiveScale(): number
		local vp = Services.GetViewportSize()
		local targetW = main.Size.X.Offset
		local targetH = main.Size.Y.Offset
		local scaleX = (vp.X - 24) / math.max(1, targetW)
		local scaleY = (vp.Y - 24) / math.max(1, targetH)
		local fit = math.clamp(math.min(1, scaleX, scaleY), 0.52, 1)
		return math.clamp(fit * self._userScale, 0.48, 1.25)
	end
	self._getResponsiveScale = getResponsiveScale

	local clipRoot = Creator.New("Frame", {
		Name = "Interior",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = main,
	}, {
		Creator.Corner(11),
	})

	-- =========================================================================
	-- COMPACT SQUARE LOGO B MINIMIZE BOX (56x56 — ONLY Logo B when minimized!)
	-- =========================================================================
	local miniBox = Creator.New("TextButton", {
		Name = "VesperMinimizedLogo",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(24, 24),
		Size = UDim2.fromOffset(56, 56),
		BackgroundTransparency = initialTransparency,
		Text = "",
		Visible = false,
		ZIndex = 110,
		Theme = { BackgroundColor3 = "Canvas" },
		Parent = screenGui,
	}, {
		Creator.Corner(14),
	})
	local miniStroke = Creator.Stroke("StrokeStrong", 1.4, 0)
	miniStroke.Parent = miniBox
	Creator.AmbientShadow(miniBox, 14, true)

	local miniScale = Creator.New("UIScale", {
		Scale = 0.85,
		Parent = miniBox,
	})

	local miniLogo = Icons.Create(iconName, 34, ThemeManager.Get("Accent"), 112)
	miniLogo.AnchorPoint = Vector2.new(0.5, 0.5)
	miniLogo.Position = UDim2.fromScale(0.5, 0.5)
	miniLogo.Parent = miniBox

	maid:GiveTask(ThemeManager.OnChange(function(palette)
		Icons.SetColor(miniLogo, palette.Accent)
	end))

	self._tooltip:Attach(miniBox, "Restore " .. titleText)
	self._miniBox = miniBox
	self._miniScale = miniScale

	miniBox.MouseEnter:Connect(function()
		Animator.Tween(miniScale, { Scale = 1.07 }, "SpringTight")
		Animator.Tween(miniStroke, { Color = ThemeManager.Get("Accent") }, "Snappy")
	end)
	miniBox.MouseLeave:Connect(function()
		Animator.Tween(miniScale, { Scale = 1 }, "Snappy")
		Animator.Tween(miniStroke, { Color = ThemeManager.Get("StrokeStrong") }, "Snappy")
	end)

	-- Draggable Logo B square (cleanly distinguishes drag vs tap-to-restore)
	local miniDragging = false
	local miniMoved = false
	local miniDragStart = Vector2.zero
	local miniStartPos = miniBox.Position

	miniBox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			miniDragging = true
			miniMoved = false
			miniDragStart = Vector2.new(input.Position.X, input.Position.Y)
			miniStartPos = miniBox.Position
			Animator.Tween(miniScale, { Scale = 0.92 }, "Instant")
		end
	end)

	-- =========================================================================
	-- 1. TOPBAR (48px — Logo B + Title | Invite | Version   ...   Search, Minimize-to-Logo, Close)
	-- =========================================================================
	local topbar = Creator.New("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, TOPBAR_HEIGHT),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = clipRoot,
	}, {
		Creator.Padding(0, 14, 0, 16),
	})

	Creator.New("Frame", {
		Name = "TopbarDivider",
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT),
		Size = UDim2.new(1, 0, 0, 1),
		ZIndex = 7,
		Theme = { BackgroundColor3 = "Divider" },
		Parent = clipRoot,
	})

	local brandRow = Creator.New("Frame", {
		Name = "BrandRow",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0.65, 0, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = topbar,
	}, {
		Creator.List(11, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
	})

	-- Official Logo B in the topbar
	local logoIcon = Icons.Create(iconName, 22, ThemeManager.Get("Accent"), 8)
	logoIcon.Parent = brandRow

	maid:GiveTask(ThemeManager.OnChange(function(palette)
		Icons.SetColor(logoIcon, palette.Accent)
	end))

	local titleLabel = Creator.New("TextLabel", {
		Name = "Title",
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		ZIndex = 8,
		Theme = { TextColor3 = "Text" },
		Parent = brandRow,
	})
	self._titleLabel = titleLabel

	local function addTopPipe()
		Creator.New("Frame", {
			Name = "Pipe",
			Size = UDim2.fromOffset(1, 14),
			ZIndex = 8,
			Theme = { BackgroundColor3 = "StrokeStrong" },
			Parent = brandRow,
		})
	end

	if inviteText ~= "" then
		addTopPipe()
		Creator.New("TextLabel", {
			Name = "InviteOrSub",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 22),
			BackgroundTransparency = 1,
			Text = inviteText,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			ZIndex = 8,
			Theme = { TextColor3 = "Text" },
			Parent = brandRow,
		})
	end

	if versionText ~= "" then
		addTopPipe()
		Creator.New("TextLabel", {
			Name = "Version",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 22),
			BackgroundTransparency = 1,
			Text = versionText,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			ZIndex = 8,
			Theme = { TextColor3 = "TextSecondary" },
			Parent = brandRow,
		})
	end

	local controlsRow = Creator.New("Frame", {
		Name = "Controls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0.45, 0, 0, 30),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = topbar,
	}, {
		Creator.List(5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center),
	})

	local searchOpen = false
	local searchWrap: Frame? = nil
	local searchBox: TextBox? = nil

	if showSearch then
		searchWrap = Creator.New("Frame", {
			Name = "InlineSearch",
			Size = UDim2.fromOffset(0, 28),
			ClipsDescendants = true,
			Visible = false,
			ZIndex = 8,
			Theme = { BackgroundColor3 = "Input" },
			Parent = controlsRow,
		}, {
			Creator.Corner(6),
			Creator.Stroke("Stroke", 1, 0),
			Creator.Padding(0, 9, 0, 9),
		})

		searchBox = Creator.New("TextBox", {
			Name = "SearchBox",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Search controls...",
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 9,
			Theme = {
				TextColor3 = "Text",
				PlaceholderColor3 = "TextMuted",
			},
			Parent = searchWrap,
		})

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = searchBox.Text
			for _, tab in ipairs(self._tabs) do
				tab:ApplySearch(q)
			end
		end)
	end

	local function makeTopBtn(iconNameArg: string, hoverColorToken: string, tipText: string, onClick: () -> ())
		local b = Creator.New("TextButton", {
			Name = "Btn_" .. iconNameArg,
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 9,
			Theme = { BackgroundColor3 = "SurfaceHover" },
			Parent = controlsRow,
		}, {
			Creator.Corner(6),
		})
		local ico = Icons.Create(iconNameArg, 14, ThemeManager.Get("TextSecondary"), 10)
		ico.AnchorPoint = Vector2.new(0.5, 0.5)
		ico.Position = UDim2.fromScale(0.5, 0.5)
		ico.Parent = b

		b.MouseEnter:Connect(function()
			Animator.Tween(b, { BackgroundTransparency = 0 }, "Snappy")
			Icons.SetColor(ico, ThemeManager.Get(hoverColorToken))
		end)
		b.MouseLeave:Connect(function()
			Animator.Tween(b, { BackgroundTransparency = 1 }, "Snappy")
			Icons.SetColor(ico, ThemeManager.Get("TextSecondary"))
		end)
		b.MouseButton1Click:Connect(onClick)
		self._tooltip:Attach(b, tipText)
		return b
	end

	if showSearch and searchWrap and searchBox then
		makeTopBtn("search-vector", "Text", "Search controls", function()
			searchOpen = not searchOpen
			if searchOpen then
				searchWrap.Visible = true
				Animator.Tween(searchWrap, { Size = UDim2.fromOffset(186, 28) }, "Smooth")
				searchBox:CaptureFocus()
			else
				searchBox.Text = ""
				Animator.Tween(searchWrap, { Size = UDim2.fromOffset(0, 28) }, "Smooth", function()
					if not searchOpen and searchWrap then
						searchWrap.Visible = false
					end
				end)
			end
		end)
	end

	makeTopBtn("collapse", "Accent", "Minimize to Logo", function()
		self:SetMinimized(true)
	end)

	makeTopBtn("close", "Danger", "Hide UI (" .. toggleKey.Name .. " to reopen)", function()
		self:SetVisible(false)
	end)

	-- =========================================================================
	-- 2. BODY SPLIT (Collapsible Sidebar + 6-Dot Grip + 2-Column Bento Workspace)
	-- =========================================================================
	local body = Creator.New("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT + 1),
		Size = UDim2.new(1, 0, 1, -(TOPBAR_HEIGHT + 1)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = clipRoot,
	})
	self._body = body

	local sidebar = Creator.New("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, sidebarWidth, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = body,
	})
	self._sidebar = sidebar

	local tierBlock = Creator.New("Frame", {
		Name = "TierHeader",
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = sidebar,
	}, {
		Creator.Padding(13, 14, 10, 18),
		Creator.List(3),
	})
	self._tierBlock = tierBlock

	local userTitleLabel = Creator.New("TextLabel", {
		Name = "UserTitle",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = userTitle,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
		Theme = { TextColor3 = "Text" },
		Parent = tierBlock,
	})
	self._userTitleLabel = userTitleLabel

	local userSubLabel = Creator.New("TextLabel", {
		Name = "UserSubtitle",
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = userSubtitle,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
		Theme = { TextColor3 = "TextMuted" },
		Parent = tierBlock,
	})
	self._userSubLabel = userSubLabel

	Creator.New("Frame", {
		Name = "TierDivider",
		Position = UDim2.fromOffset(0, 60),
		Size = UDim2.new(1, 0, 0, 1),
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Divider" },
		Parent = sidebar,
	})

	local tabScroll = Creator.New("ScrollingFrame", {
		Name = "TabScroll",
		Position = UDim2.fromOffset(0, 61),
		Size = UDim2.new(1, 0, 1, -61),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 2,
		BorderSizePixel = 0,
		ZIndex = 5,
		Theme = { ScrollBarImageColor3 = "StrokeStrong" },
		Parent = sidebar,
	}, {
		Creator.Padding(11, 10, 12, 10),
	})

	local tabList = Creator.New("Frame", {
		Name = "TabList",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = tabScroll,
	})
	local tabLayout = Creator.List(5)
	tabLayout.Parent = tabList

	tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		tabScroll.CanvasSize = UDim2.fromOffset(0, tabLayout.AbsoluteContentSize.Y + 24)
	end)

	local activeBar = Creator.New("Frame", {
		Name = "ActiveBar",
		Position = UDim2.fromOffset(0, 8),
		Size = UDim2.fromOffset(3, 18),
		Visible = false,
		ZIndex = 10,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = tabScroll,
	}, {
		Creator.PillCorner(),
	})

	self._tabList = tabList
	self._activeBar = activeBar

	local sidebarDivider = Creator.New("Frame", {
		Name = "SidebarDivider",
		Position = UDim2.fromOffset(sidebarWidth, 0),
		Size = UDim2.new(0, 1, 1, 0),
		ZIndex = 7,
		Theme = { BackgroundColor3 = "Divider" },
		Parent = body,
	})
	self._sidebarDivider = sidebarDivider

	-- 6-Dot Sidebar Collapse Grip Pill
	local gripBtn = Creator.New("TextButton", {
		Name = "SidebarGrip",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, sidebarWidth, 0.5, 0),
		Size = UDim2.fromOffset(10, 26),
		Text = "",
		ZIndex = 12,
		Theme = { BackgroundColor3 = "SurfaceElevated" },
		Parent = body,
	}, {
		Creator.Corner(5),
		Creator.Stroke("StrokeStrong", 1, 0.15),
	})
	self._gripBtn = gripBtn
	self._tooltip:Attach(gripBtn, "Toggle sidebar width")

	for r = 0, 2 do
		for c = 0, 1 do
			Creator.New("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, 3 + c * 4, 0, 8 + r * 5),
				Size = UDim2.fromOffset(2, 2),
				ZIndex = 13,
				Theme = { BackgroundColor3 = "TextMuted" },
				Parent = gripBtn,
			}, {
				Creator.PillCorner(),
			})
		end
	end

	gripBtn.MouseEnter:Connect(function()
		Animator.Tween(gripBtn, { BackgroundColor3 = ThemeManager.Get("AccentSoft") }, "Snappy")
	end)
	gripBtn.MouseLeave:Connect(function()
		Animator.Tween(gripBtn, { BackgroundColor3 = ThemeManager.Get("SurfaceElevated") }, "Snappy")
	end)
	gripBtn.MouseButton1Click:Connect(function()
		self:SetSidebarCollapsed(not self._sidebarCollapsed)
	end)

	local pageHost = Creator.New("Frame", {
		Name = "PageHost",
		Position = UDim2.fromOffset(sidebarWidth + 1, 0),
		Size = UDim2.new(1, -(sidebarWidth + 1), 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = body,
	})
	self._pageHost = pageHost

	-- Dragging & Resizing (Window + Minimized Logo Box)
	local dragging = false
	local dragStart = Vector2.zero
	local startPos = main.Position

	topbar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = main.Position
		end
	end)

	local resizing = false
	local resizeStart = Vector2.zero
	local resizeStartSize = baseSize

	if resizable then
		local resizeHandle = Creator.New("TextButton", {
			Name = "ResizeHandle",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -5, 1, -5),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 20,
			Parent = clipRoot,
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
				resizeStartSize = main.Size
			end
		end)
	end

	maid:GiveTask(UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if dragging then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			main.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		elseif resizing then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStart
			local scale = math.max(0.45, winScale.Scale)
			local newW = math.max(minSize.X, resizeStartSize.X.Offset + delta.X / scale)
			local newH = math.max(minSize.Y, resizeStartSize.Y.Offset + delta.Y / scale)
			main.Size = UDim2.fromOffset(newW, newH)
			self._savedSize = main.Size
		elseif miniDragging then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - miniDragStart
			if delta.Magnitude > 7 then
				miniMoved = true
			end
			if miniMoved then
				local vp = Services.GetViewportSize()
				local nx = math.clamp(miniStartPos.X.Offset + delta.X, 10, math.max(10, vp.X - 66))
				local ny = math.clamp(miniStartPos.Y.Offset + delta.Y, 10, math.max(10, vp.Y - 66))
				miniBox.Position = UDim2.fromOffset(nx, ny)
			end
		end
	end))

	maid:GiveTask(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			resizing = false
			if miniDragging then
				miniDragging = false
				Animator.Tween(miniScale, { Scale = 1 }, "SpringTight")
				if not miniMoved then
					self:SetMinimized(false)
				end
			end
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
			if self._visible and not self._minimized then
				Animator.Tween(winScale, { Scale = getResponsiveScale() }, "Snappy")
			end
		end))
	end

	-- Mobile floating square Logo B toggle (auto on touch devices or when explicitly requested)
	local showMobile = if options.ShowMobileToggle ~= nil then options.ShowMobileToggle else Services.HasTouch()
	if showMobile then
		self._mobileToggle = MobileToggle.Create(screenGui, maid, {
			Icon = iconName,
			OnToggle = function()
				if self._minimized then
					self:SetMinimized(false)
				else
					self:Toggle()
				end
			end,
		})
		maid:GiveTask(self._mobileToggle)
	end

	-- Automatically mount built-in default Configs tab pinned at the bottom of the sidebar!
	self.ConfigsTab = nil
	if enableDefaultConfigs then
		self:_buildDefaultConfigsTab()
	end

	-- Entrance spring animation
	Animator.Tween(winScale, { Scale = getResponsiveScale() }, "Spring")

	return self
end

-- Built-in Default UI Configuration Tab (Theme, Accent, Transparency, Scale, Keybind, Compact Sidebar, Presets, Unload)
function Window:_buildDefaultConfigsTab()
	local tab = Tab.Create(self, {
		Title = "Configs",
		Icon = "settings",
	})
	tab._isDefaultConfigs = true
	tab._navBtn.LayoutOrder = 9999
	tab:_setCollapsed(self._sidebarCollapsed)
	table.insert(self._tabs, tab)
	self.ConfigsTab = tab

	-- Left Column 1: UI Appearance (Theme, Accent Color, UI Transparency, UI Scale)
	local appearSec = tab:AddSection({
		Title = "UI Appearance",
		Icon = "palette",
		Column = "Left",
	})

	appearSec:AddDropdown({
		Title = "Color Theme",
		Description = "Live-transitions every surface, border & text color",
		Values = ThemeManager.GetThemeNames(),
		Default = ThemeManager.CurrentName,
		Flag = "_VesperTheme",
		Callback = function(themeName)
			if themeName then
				ThemeManager.SetTheme(themeName, false)
			end
		end,
	})

	appearSec:AddColorPicker({
		Title = "Accent Color",
		Default = ThemeManager.Get("Accent"),
		Expanded = false,
		Flag = "_VesperAccent",
		Callback = function(color)
			ThemeManager.SetAccent(color)
		end,
	})

	appearSec:AddSlider({
		Title = "UI Transparency",
		Description = "Adjust background opacity of the window",
		Min = 0,
		Max = 45,
		Default = math.floor(self._userTransparency * 100 + 0.5),
		Increment = 1,
		Suffix = "%",
		Flag = "_VesperTransparency",
		Callback = function(pct)
			self:SetTransparency(pct / 100)
		end,
	})

	appearSec:AddSlider({
		Title = "UI Scale",
		Description = "Resize the overall interface scale",
		Min = 80,
		Max = 120,
		Default = 100,
		Increment = 5,
		Suffix = "%",
		Flag = "_VesperScale",
		Callback = function(pct)
			self:SetScale(pct / 100)
		end,
	})

	-- Left Column 2: Interface Controls
	local uiSec = tab:AddSection({
		Title = "Interface",
		Icon = "sliders",
		Column = "Left",
	})

	uiSec:AddKeybind({
		Title = "Toggle Window Key",
		Description = "Press to hide or restore Vesper",
		Default = self._toggleKey,
		Flag = "_VesperToggleKey",
		ChangedCallback = function(newKey)
			if newKey then
				self:SetToggleKey(newKey)
			end
		end,
	})

	uiSec:AddToggle({
		Title = "Compact Sidebar",
		Description = "Collapse left navigation into icon-only mode",
		Default = false,
		Flag = "_VesperCompactSidebar",
		Callback = function(collapsed)
			self:SetSidebarCollapsed(collapsed)
		end,
	})

	uiSec:AddButton({
		Title = "Minimize to Logo",
		Description = "Collapse the window into the square Vesper logo box",
		Icon = "collapse",
		Callback = function()
			self:SetMinimized(true)
		end,
	})

	uiSec:AddButton({
		Title = "Unload Vesper",
		Description = "Cleanly disconnect all listeners and destroy the UI",
		Variant = "Danger",
		Callback = function()
			self:Dialog({
				Title = "Unload Interface",
				Content = "All listeners and UI elements will be destroyed cleanly. Continue?",
				Icon = "warning",
				Buttons = {
					{ Title = "Cancel", Variant = "Secondary" },
					{
						Title = "Unload",
						Variant = "Danger",
						Callback = function()
							self:Destroy()
						end,
					},
				},
			})
		end,
	})

	-- Right Column: Configuration Presets (Save / Load / Auto-Load / Delete)
	self.ConfigManager:IgnoreFlag("_VesperToggleKey")
	self.ConfigManager:BuildSection(tab, "Right")

	-- Only select Configs as fallback if no other tabs exist yet
	if #self._tabs == 1 then
		self:SelectTab(tab)
	end
end

function Window:SetTransparency(alpha: number)
	local clamped = math.clamp(alpha, 0, 0.55)
	self._userTransparency = clamped
	Animator.Tween(self.Main, { BackgroundTransparency = clamped }, "Snappy")
	if self._miniBox then
		Animator.Tween(self._miniBox, { BackgroundTransparency = clamped }, "Snappy")
	end
end

function Window:SetScale(scaleMult: number)
	self._userScale = math.clamp(scaleMult, 0.75, 1.25)
	if self._visible and not self._minimized then
		Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() }, "Smooth")
	end
end

function Window:SetSidebarCollapsed(collapsed: boolean)
	self._sidebarCollapsed = collapsed == true
	local targetW = if self._sidebarCollapsed then COLLAPSED_SIDEBAR_WIDTH else self._sidebarWidth

	self._userTitleLabel.Visible = not self._sidebarCollapsed
	self._userSubLabel.Visible = not self._sidebarCollapsed
	for _, tab in ipairs(self._tabs) do
		tab:_setCollapsed(self._sidebarCollapsed)
	end

	Animator.Tween(self._sidebar, { Size = UDim2.new(0, targetW, 1, 0) }, "Smooth")
	Animator.Tween(self._sidebarDivider, { Position = UDim2.fromOffset(targetW, 0) }, "Smooth")
	Animator.Tween(self._gripBtn, { Position = UDim2.new(0, targetW, 0.5, 0) }, "Smooth")
	Animator.Tween(self._pageHost, {
		Position = UDim2.fromOffset(targetW + 1, 0),
		Size = UDim2.new(1, -(targetW + 1), 1, 0),
	}, "Smooth")
end

function Window:AddTab(options: (Tab.TabOptions | string)?)
	local tab = Tab.Create(self, options)
	self._userTabOrder += 1
	tab._navBtn.LayoutOrder = self._userTabOrder
	tab:_setCollapsed(self._sidebarCollapsed)
	table.insert(self._tabs, tab)

	-- Auto-select the very first user-added tab (replacing the placeholder Configs tab selection)
	if self._userTabOrder == 1 then
		self:SelectTab(tab)
	end
	return tab
end

Window.CreateTab = Window.AddTab

-- Signature 1-line Bento Home Dashboard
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

	local overviewSec = tab:AddSection({
		Title = "Welcome back, " .. displayName,
		Icon = "vesper",
		Column = "Left",
	})
	overviewSec:AddLabel(opts.Subtitle or (userHandle .. " · " .. self._workspaceName .. " active"))

	if opts.ShowStats ~= false then
		local statsLabel = overviewSec:AddLabel("Measuring FPS & ping...")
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

				statsLabel:SetText(string.format("FPS: %d  ·  Ping: %s  ·  Theme: %s", fps, pingText, ThemeManager.CurrentName))
			end
		end))
	end

	if opts.DiscordInvite and opts.DiscordInvite ~= "" then
		local invite = opts.DiscordInvite
		overviewSec:AddButton({
			Title = "Join Community",
			Description = "Copy invite: " .. invite,
			Variant = "Primary",
			Icon = "globe",
			Callback = function()
				local copied = Services.SetClipboard(invite)
				self:Notify({
					Title = if copied then "Invite Copied" else "Community Link",
					Content = if copied then ("Copied " .. invite .. " to clipboard.") else invite,
					Type = "Success",
					Duration = 3.5,
				})
			end,
		})
	end

	if opts.ShowThemeSwitcher ~= false then
		local themeSec = tab:AddSection({
			Title = "Quick Appearance",
			Icon = "palette",
			Column = "Right",
		})
		themeSec:AddDropdown({
			Title = "Color Theme",
			Values = ThemeManager.GetThemeNames(),
			Default = ThemeManager.CurrentName,
			Callback = function(themeName)
				if themeName then
					ThemeManager.SetTheme(themeName, false)
				end
			end,
		})
	end

	if type(opts.Changelog) == "table" and #opts.Changelog > 0 then
		local logSec = tab:AddSection({
			Title = "Changelog",
			Icon = "changelog",
			Column = "Right",
		})
		for _, line in ipairs(opts.Changelog) do
			logSec:AddLabel(line)
		end
	end

	if opts.Credits and opts.Credits ~= "" then
		local credSec = tab:AddSection({
			Title = "Credits",
			Icon = "info",
			Column = "Left",
		})
		credSec:AddLabel(opts.Credits)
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

	task.defer(function()
		if not targetTab._navBtn or not targetTab._navBtn.Parent then
			return
		end
		local relY = targetTab._navBtn.AbsolutePosition.Y - self._tabList.AbsolutePosition.Y
		self._activeBar.Visible = true
		Animator.Tween(self._activeBar, {
			Position = UDim2.fromOffset(0, relY + 8),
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
	return self.ConfigManager:Save(fileName or self._autoSaveFile)
end

function Window:LoadConfiguration(fileName: string?): (boolean, string)
	self._hasLoadedConfig = true
	self._loadingConfig = true
	local ok, msg = self.ConfigManager:Load(fileName or self._autoSaveFile)
	self._loadingConfig = false
	return ok, msg
end

function Window:SetTitle(newTitle: string)
	self._workspaceName = newTitle
	self._titleLabel.Text = newTitle
end

function Window:SetToggleKey(keyCode: Enum.KeyCode)
	self._toggleKey = keyCode
end

-- Minimize to compact draggable 56x56 square Logo B box ONLY!
function Window:SetMinimized(minimized: boolean)
	self._minimized = minimized == true
	if self._minimized then
		if not self._miniBoxPlaced then
			self._miniBoxPlaced = true
			local absPos = self.Main.AbsolutePosition
			local vp = Services.GetViewportSize()
			local px = math.clamp(absPos.X, 16, math.max(16, vp.X - 72))
			local py = math.clamp(absPos.Y, 16, math.max(16, vp.Y - 72))
			self._miniBox.Position = UDim2.fromOffset(px, py)
		end

		Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() * 0.88 }, "Exit", function()
			if self._minimized and self.Main then
				self.Main.Visible = false
			end
		end)

		self._miniBox.Visible = true
		self._miniScale.Scale = 0.78
		Animator.Tween(self._miniScale, { Scale = 1 }, "Spring")
	else
		Animator.Tween(self._miniScale, { Scale = 0.8 }, "Exit", function()
			if not self._minimized and self._miniBox then
				self._miniBox.Visible = false
			end
		end)

		if self._visible then
			self.Main.Visible = true
			self._winScale.Scale = self._getResponsiveScale() * 0.91
			Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() }, "Spring")
		end
	end
end

function Window:SetVisible(visible: boolean)
	self._visible = visible == true
	if self._visible then
		if self._minimized then
			self._miniBox.Visible = true
			self._miniScale.Scale = 0.82
			Animator.Tween(self._miniScale, { Scale = 1 }, "Spring")
		else
			self.Main.Visible = true
			self._winScale.Scale = self._getResponsiveScale() * 0.92
			Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() }, "Spring")
		end
	else
		Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() * 0.9 }, "Exit", function()
			if not self._visible and self.Main then
				self.Main.Visible = false
			end
		end)
		if self._miniBox and self._miniBox.Visible then
			Animator.Tween(self._miniScale, { Scale = 0.8 }, "Exit", function()
				if not self._visible and self._miniBox then
					self._miniBox.Visible = false
				end
			end)
		end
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
