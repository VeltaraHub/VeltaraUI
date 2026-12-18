-- VesperUI :: Components/Section.lua
-- Bordered Bento Section Card matching reference (e.g. "Advent Calendar", "Gift Rod", "Fischmas").
-- Lives inside the Tab's 2-column Bento grid and holds a clean vertical stack of controls & status labels.

local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local Normalize = require(script.Parent.Parent.Core.Normalize)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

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

local Section = {}
Section.__index = Section

export type SectionOptions = {
	Title: string?,
	Name: string?,
	Icon: string?,
	Collapsible: boolean?,
	Opened: boolean?,
	FullWidth: boolean?,
	Column: ("Left" | "Right")?,
}

function Section.Create(parentCtx: any, optionsOrTitle: (SectionOptions | string)?)
	local rawOpts: any = if type(optionsOrTitle) == "table" then optionsOrTitle else {}
	local options = Normalize.Section(optionsOrTitle)
	local titleText = options.Title or "Section"
	local collapsible = options.Collapsible == true
	local opened = if options.Opened == nil then true else options.Opened

	local self = setmetatable({}, Section)
	self.Title = titleText
	self._opened = opened

	-- Place this Section card into the Tab's 2-column Bento grid (respecting Column / FullWidth)
	local hostContainer = if parentCtx.ResolveParent
		then parentCtx.ResolveParent({
			FullWidth = rawOpts.FullWidth,
			Column = rawOpts.Column,
		})
		else parentCtx.Container

	local card = Creator.New("Frame", {
		Name = "Section_" .. titleText,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Section" },
		Parent = hostContainer,
	}, {
		Creator.Corner(12),
		Creator.Stroke("Stroke", 1, 0),
		Creator.Padding(15, 16, 15, 16),
		Creator.List(12),
	})

	-- Section Card Header: crisp 16px icon + Bold 15px white title
	local headerBtn = Creator.New("TextButton", {
		Name = "SectionHeader",
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = "",
		Active = collapsible,
		ZIndex = 6,
		Parent = card,
	})

	local titleOffset = 0
	if options.Icon then
		local ico = Icons.Create(options.Icon, 16, ThemeManager.Get("TextSecondary"), 7)
		ico.AnchorPoint = Vector2.new(0, 0.5)
		ico.Position = UDim2.new(0, 0, 0.5, 0)
		ico.Parent = headerBtn
		titleOffset = 24
	end

	local headerTitle = Creator.New("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(titleOffset, 0),
		Size = UDim2.new(1, -titleOffset - (if collapsible then 22 else 0), 1, 0),
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
		Theme = { TextColor3 = "Text" },
		Parent = headerBtn,
	})

	local chevron: GuiObject? = nil
	if collapsible then
		chevron = Icons.Create("chevron", 11, ThemeManager.Get("TextMuted"), 7)
		chevron.AnchorPoint = Vector2.new(1, 0.5)
		chevron.Position = UDim2.new(1, 0, 0.5, 0)
		chevron.Rotation = if opened then 0 else -90
		chevron.Parent = headerBtn
	end

	local contentClip = Creator.New("Frame", {
		Name = "ContentClip",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = card,
	})

	local contentList = Creator.New("Frame", {
		Name = "Content",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = contentClip,
	}, {
		Creator.Padding(1, 1, 2, 1),
	})

	local layout = Creator.List(10)
	layout.Parent = contentList

	local function syncHeight(instant: boolean?)
		local targetH = if self._opened then (layout.AbsoluteContentSize.Y + 4) else 0
		if instant then
			contentClip.Size = UDim2.new(1, 0, 0, targetH)
		else
			Animator.Tween(contentClip, { Size = UDim2.new(1, 0, 0, targetH) }, "Smooth")
		end
	end

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if self._opened then
			contentClip.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y + 4)
		end
	end)

	if collapsible then
		headerBtn.MouseEnter:Connect(function()
			Animator.Tween(headerTitle, { TextColor3 = ThemeManager.Get("Accent") }, "Snappy")
		end)
		headerBtn.MouseLeave:Connect(function()
			Animator.Tween(headerTitle, { TextColor3 = ThemeManager.Get("Text") }, "Snappy")
		end)
		headerBtn.MouseButton1Click:Connect(function()
			self:SetOpened(not self._opened)
		end)
	end

	self.Instance = card
	self._contentClip = contentClip
	self._chevron = chevron
	self._syncHeight = syncHeight

	-- Inside a Section card, items always stack cleanly in 1 column
	self._ctx = {
		Container = contentList,
		Maid = parentCtx.Maid,
		Tooltip = parentCtx.Tooltip,
		RegisterFlag = parentCtx.RegisterFlag,
		RegisterSearchable = parentCtx.RegisterSearchable,
	}

	task.defer(function()
		syncHeight(true)
	end)

	return self
end

function Section:SetOpened(state: boolean)
	self._opened = state == true
	self._syncHeight(false)
	if self._chevron then
		Animator.Tween(self._chevron, { Rotation = if self._opened then 0 else -90 }, "Smooth")
	end
end

function Section:SetVisible(vis: boolean)
	self.Instance.Visible = vis
end

function Section:AddLabel(optionsOrText)
	return Label.Create(self._ctx, optionsOrText)
end

function Section:AddParagraph(options)
	return Paragraph.Create(self._ctx, Normalize.Paragraph(options))
end

function Section:AddDivider(label: string?)
	return Divider.Create(self._ctx, label)
end

function Section:AddButton(options)
	return Button.Create(self._ctx, Normalize.Button(options))
end

function Section:AddToggle(options)
	return Toggle.Create(self._ctx, Normalize.Toggle(options))
end

function Section:AddSlider(options)
	return Slider.Create(self._ctx, Normalize.Slider(options))
end

function Section:AddDropdown(options)
	return Dropdown.Create(self._ctx, Normalize.Dropdown(options))
end

function Section:AddInput(options)
	return Input.Create(self._ctx, Normalize.Input(options))
end

function Section:AddKeybind(options)
	return Keybind.Create(self._ctx, Normalize.Keybind(options))
end

function Section:AddColorPicker(options)
	return ColorPicker.Create(self._ctx, Normalize.ColorPicker(options))
end

-- Luna / Rayfield friendly Create* aliases
Section.CreateLabel = Section.AddLabel
Section.CreateParagraph = Section.AddParagraph
Section.CreateDivider = Section.AddDivider
Section.CreateButton = Section.AddButton
Section.CreateToggle = Section.AddToggle
Section.CreateSlider = Section.AddSlider
Section.CreateDropdown = Section.AddDropdown
Section.CreateInput = Section.AddInput
Section.CreateKeybind = Section.AddKeybind
Section.CreateBind = Section.AddKeybind
Section.CreateColorPicker = Section.AddColorPicker

return Section
