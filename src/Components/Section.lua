-- VesperUI :: Components/Section.lua
-- Collapsible Bento section grouping cards inside a clean 2-column adaptive grid.

local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local Normalize = require(script.Parent.Parent.Core.Normalize)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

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
	Icon: string?,
	Collapsible: boolean?,
	Opened: boolean?,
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

function Section.Create(parentCtx: any, optionsOrTitle: (SectionOptions | string)?)
	local options: SectionOptions = Normalize.Section(optionsOrTitle)

	local titleText = options.Title or "Section"
	local collapsible = if options.Collapsible == nil then true else options.Collapsible
	local opened = if options.Opened == nil then true else options.Opened
	local columns = options.Columns or 2

	local self = setmetatable({}, Section)
	self.Title = titleText
	self._opened = opened

	local hostContainer = if parentCtx.ResolveParent
		then parentCtx.ResolveParent({ FullWidth = true })
		else parentCtx.Container

	local wrapper = Creator.New("Frame", {
		Name = "Section_" .. titleText,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = hostContainer,
	}, {
		Creator.List(8),
	})

	local headerBtn = Creator.New("TextButton", {
		Name = "SectionHeader",
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Text = "",
		Active = collapsible,
		ZIndex = 6,
		Parent = wrapper,
	}, {
		Creator.Padding(4, 4, 0, 2),
	})

	local titleOffset = 0
	if options.Icon then
		local ico = Icons.Create(options.Icon, 14, ThemeManager.Get("Accent"), 7)
		ico.AnchorPoint = Vector2.new(0, 0.5)
		ico.Position = UDim2.new(0, 0, 0.5, 0)
		ico.Parent = headerBtn
		titleOffset = 21
	end

	local headerTitle = Creator.New("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(titleOffset, 0),
		Size = UDim2.new(1, -titleOffset - 24, 1, 0),
		BackgroundTransparency = 1,
		Text = string.upper(titleText),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 7,
		Theme = { TextColor3 = "TextMuted" },
		Parent = headerBtn,
	})

	local chevron: GuiObject? = nil
	if collapsible then
		chevron = Icons.Create("chevron", 10, ThemeManager.Get("TextMuted"), 7)
		chevron.AnchorPoint = Vector2.new(1, 0.5)
		chevron.Position = UDim2.new(1, -2, 0.5, 0)
		chevron.Rotation = if opened then 0 else -90
		chevron.Parent = headerBtn
	end

	local contentClip = Creator.New("Frame", {
		Name = "ContentClip",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = wrapper,
	})

	local contentList = Creator.New("Frame", {
		Name = "Content",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = contentClip,
	}, {
		Creator.Padding(2, 2, 4, 2),
	})

	local layout = Creator.List(14)
	layout.Parent = contentList

	local function syncHeight(instant: boolean?)
		local targetH = if self._opened then (layout.AbsoluteContentSize.Y + 8) else 0
		if instant then
			contentClip.Size = UDim2.new(1, 0, 0, targetH)
		else
			Animator.Tween(contentClip, { Size = UDim2.new(1, 0, 0, targetH) }, "Smooth")
		end
	end

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if self._opened then
			contentClip.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y + 8)
		end
	end)

	if collapsible then
		headerBtn.MouseEnter:Connect(function()
			Animator.Tween(headerTitle, { TextColor3 = ThemeManager.Get("Text") }, "Snappy")
		end)
		headerBtn.MouseLeave:Connect(function()
			Animator.Tween(headerTitle, { TextColor3 = ThemeManager.Get("TextMuted") }, "Snappy")
		end)
		headerBtn.MouseButton1Click:Connect(function()
			self:SetOpened(not self._opened)
		end)
	end

	-- Adaptive 2-column Bento resolver inside Section
	local activeGroup: any = nil
	local function resolveParent(itemOpts: { FullWidth: boolean?, Column: ("Left" | "Right")? }?): Instance
		if columns <= 1 or (itemOpts and itemOpts.FullWidth) then
			activeGroup = nil
			return contentList
		end
		if not activeGroup then
			activeGroup = createBentoGrid(contentList)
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

	self.Instance = wrapper
	self._contentClip = contentClip
	self._chevron = chevron
	self._syncHeight = syncHeight

	self._ctx = {
		Container = contentList,
		ResolveParent = resolveParent,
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
