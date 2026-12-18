-- VesperUI :: Components/Tab.lua
-- Clean left sidebar tab item (with icon + label + icon-only collapse support) + 2-column Bento canvas.

local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local Normalize = require(script.Parent.Parent.Core.Normalize)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Section = require(script.Parent.Section)
local Label = require(script.Parent.Label)
local Paragraph = require(script.Parent.Paragraph)
local Divider = require(script.Parent.Divider)
local Button = require(script.Parent.Button)
local Toggle = require(script.Parent.Toggle)
local Slider = require(script.Parent.Slider)
local Dropdown = require(script.Parent.Dropdown)
local Input = require(script.Parent.Input)
local Keybind = require(script.Parent.Keybind)
local ColorPicker = require(script.Parent.ColorPicker)

local Tab = {}
Tab.__index = Tab

export type TabOptions = {
	Title: string?,
	Name: string?,
	Icon: string?,
	Columns: number?,
}

local function createBentoGrid(parent: Instance)
	local row = Creator.New("Frame", {
		Name = "BentoGroup",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = parent,
	})

	local leftCol = Creator.New("Frame", {
		Name = "LeftColumn",
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.new(0.5, -7, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = row,
	})
	local leftLayout = Creator.List(14)
	leftLayout.Parent = leftCol

	local rightCol = Creator.New("Frame", {
		Name = "RightColumn",
		Position = UDim2.new(0.5, 7, 0, 0),
		Size = UDim2.new(0.5, -7, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = row,
	})
	local rightLayout = Creator.List(14)
	rightLayout.Parent = rightCol

	local function syncRowHeight()
		local h = math.max(leftLayout.AbsoluteContentSize.Y, rightLayout.AbsoluteContentSize.Y)
		row.Size = UDim2.new(1, 0, 0, h)
	end

	leftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncRowHeight)
	rightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncRowHeight)

	return {
		Row = row,
		Left = leftCol,
		Right = rightCol,
		LeftCount = 0,
		RightCount = 0,
	}
end

function Tab.Create(window: any, optionsOrTitle: (TabOptions | string)?)
	local options = Normalize.Tab(optionsOrTitle)
	local titleText = options.Title or "Tab"
	local columns = options.Columns or 2

	local self = setmetatable({}, Tab)
	self.Title = titleText
	self.Window = window
	self._active = false
	self._searchItems = {}

	-- Clean sidebar navigation row (matches reference: 34px tall, icon + crisp label, subtle rounded pill)
	local navBtn = Creator.New("TextButton", {
		Name = "TabBtn_" .. titleText,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 7,
		Theme = { BackgroundColor3 = "AccentSoft" },
		Parent = window._tabList,
	}, {
		Creator.Corner(7),
		Creator.Padding(0, 10, 0, 11),
	})

	local navIcon = Icons.Create(options.Icon or "grid", 15, ThemeManager.Get("TextSecondary"), 8)
	navIcon.AnchorPoint = Vector2.new(0, 0.5)
	navIcon.Position = UDim2.new(0, 0, 0.5, 0)
	navIcon.Parent = navBtn

	local navLabel = Creator.New("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
		Theme = { TextColor3 = "TextSecondary" },
		Parent = navBtn,
	})

	window._tooltip:Attach(navBtn, titleText)

	-- Scrollable 2-Column Bento page
	local page = Creator.New("ScrollingFrame", {
		Name = "Page_" .. titleText,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		BorderSizePixel = 0,
		ZIndex = 5,
		Theme = { ScrollBarImageColor3 = "StrokeStrong" },
		Parent = window._pageHost,
	}, {
		Creator.Padding(16, 18, 22, 18),
	})

	local pageLayout = Creator.List(14)
	pageLayout.Parent = page

	pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.fromOffset(0, pageLayout.AbsoluteContentSize.Y + 40)
	end)

	navBtn.MouseEnter:Connect(function()
		if not self._active then
			Animator.Tween(navBtn, { BackgroundColor3 = ThemeManager.Get("SurfaceHover"), BackgroundTransparency = 0.25 }, "Snappy")
			Animator.Tween(navLabel, { TextColor3 = ThemeManager.Get("Text") }, "Snappy")
			Icons.SetColor(navIcon, ThemeManager.Get("Text"))
		end
	end)

	navBtn.MouseLeave:Connect(function()
		if not self._active then
			Animator.Tween(navBtn, { BackgroundTransparency = 1 }, "Snappy")
			Animator.Tween(navLabel, { TextColor3 = ThemeManager.Get("TextSecondary") }, "Snappy")
			Icons.SetColor(navIcon, ThemeManager.Get("TextSecondary"))
		end
	end)

	navBtn.MouseButton1Click:Connect(function()
		window:SelectTab(self)
	end)

	window._maid:GiveTask(ThemeManager.OnChange(function()
		self:_renderActive(true)
	end))

	-- Adaptive 2-column Bento resolver (places Section cards & standalone items cleanly into Left/Right columns)
	local activeGroup: any = nil
	local function resolveParent(itemOpts: { FullWidth: boolean?, Column: ("Left" | "Right")? }?): Instance
		if columns <= 1 or (itemOpts and itemOpts.FullWidth) then
			activeGroup = nil
			return page
		end
		if not activeGroup then
			activeGroup = createBentoGrid(page)
		end
		local col = if itemOpts then itemOpts.Column else nil
		if col == "Left" then
			activeGroup.LeftCount += 1
			return activeGroup.Left
		elseif col == "Right" then
			activeGroup.RightCount += 1
			return activeGroup.Right
		else
			if activeGroup.LeftCount <= activeGroup.RightCount then
				activeGroup.LeftCount += 1
				return activeGroup.Left
			else
				activeGroup.RightCount += 1
				return activeGroup.Right
			end
		end
	end

	self._navBtn = navBtn
	self._navIcon = navIcon
	self._navLabel = navLabel
	self._page = page

	self._ctx = {
		Container = page,
		ResolveParent = resolveParent,
		Maid = window._maid,
		Tooltip = window._tooltip,
		RegisterFlag = function(flag: string, control: any)
			window:RegisterFlag(flag, control)
		end,
		RegisterSearchable = function(inst: GuiObject, keywords: string)
			table.insert(self._searchItems, {
				Instance = inst,
				Keywords = string.lower(keywords),
			})
		end,
	}

	return self
end

function Tab:_setCollapsed(collapsed: boolean)
	self._navLabel.Visible = not collapsed
end

function Tab:_renderActive(instant: boolean?)
	local preset = if instant then "Instant" else "Snappy"
	if self._active then
		Animator.Tween(self._navBtn, {
			BackgroundColor3 = ThemeManager.Get("AccentSoft"),
			BackgroundTransparency = 0,
		}, preset)
		Animator.Tween(self._navLabel, { TextColor3 = ThemeManager.Get("Text") }, preset)
		Icons.SetColor(self._navIcon, ThemeManager.Get("Text"))
	else
		Animator.Tween(self._navBtn, {
			BackgroundColor3 = ThemeManager.Get("SurfaceHover"),
			BackgroundTransparency = 1,
		}, preset)
		Animator.Tween(self._navLabel, { TextColor3 = ThemeManager.Get("TextSecondary") }, preset)
		Icons.SetColor(self._navIcon, ThemeManager.Get("TextSecondary"))
	end
end

function Tab:_setActive(active: boolean)
	self._active = active
	self:_renderActive(false)
	if active then
		self._page.Visible = true
		self._page.Position = UDim2.fromOffset(0, 8)
		Animator.Tween(self._page, { Position = UDim2.fromOffset(0, 0) }, "Smooth")
	else
		self._page.Visible = false
	end
end

function Tab:ApplySearch(query: string)
	local q = string.lower(query)
	for _, entry in ipairs(self._searchItems) do
		if entry.Instance and entry.Instance.Parent then
			entry.Instance.Visible = (q == "" or string.find(entry.Keywords, q, 1, true) ~= nil)
		end
	end
end

function Tab:AddSection(optionsOrTitle: (Section.SectionOptions | string)?)
	return Section.Create(self._ctx, optionsOrTitle)
end

function Tab:AddLabel(optionsOrText)
	return Label.Create(self._ctx, optionsOrText)
end

function Tab:AddParagraph(options)
	return Paragraph.Create(self._ctx, Normalize.Paragraph(options))
end

function Tab:AddDivider(label: string?)
	return Divider.Create(self._ctx, label)
end

function Tab:AddButton(options)
	return Button.Create(self._ctx, Normalize.Button(options))
end

function Tab:AddToggle(options)
	return Toggle.Create(self._ctx, Normalize.Toggle(options))
end

function Tab:AddSlider(options)
	return Slider.Create(self._ctx, Normalize.Slider(options))
end

function Tab:AddDropdown(options)
	return Dropdown.Create(self._ctx, Normalize.Dropdown(options))
end

function Tab:AddInput(options)
	return Input.Create(self._ctx, Normalize.Input(options))
end

function Tab:AddKeybind(options)
	return Keybind.Create(self._ctx, Normalize.Keybind(options))
end

function Tab:AddColorPicker(options)
	return ColorPicker.Create(self._ctx, Normalize.ColorPicker(options))
end

-- Luna / Rayfield friendly Create* aliases
Tab.CreateSection = Tab.AddSection
Tab.CreateLabel = Tab.AddLabel
Tab.CreateParagraph = Tab.AddParagraph
Tab.CreateDivider = Tab.AddDivider
Tab.CreateButton = Tab.AddButton
Tab.CreateToggle = Tab.AddToggle
Tab.CreateSlider = Tab.AddSlider
Tab.CreateDropdown = Tab.AddDropdown
Tab.CreateInput = Tab.AddInput
Tab.CreateKeybind = Tab.AddKeybind
Tab.CreateBind = Tab.AddKeybind
Tab.CreateColorPicker = Tab.AddColorPicker

return Tab
