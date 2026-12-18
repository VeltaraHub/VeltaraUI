-- VesperUI :: Components/Input.lua
-- Midnight Slate Bento text input card with crisp rounded input box, cobalt focus glow, and numeric filter.

local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Signal = require(script.Parent.Parent.Core.Signal)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Input = {}

export type InputOptions = {
	Title: string?,
	Description: string?,
	Default: string?,
	Placeholder: string?,
	Numeric: boolean?,
	Finished: boolean?,
	Flag: string?,
	Tooltip: string?,
	FullWidth: boolean?,
	Column: ("Left" | "Right")?,
	Callback: ((string) -> ())?,
}

function Input.Create(ctx: any, options: InputOptions)
	local titleText = options.Title or "Input"
	local descText = options.Description or ""
	local value = options.Default or ""
	local placeholder = options.Placeholder or "Type here..."
	local numeric = options.Numeric == true
	local onlyOnFinished = options.Finished == true
	local callback = options.Callback
	local changedSignal = Signal.new()
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

	local hasDesc = descText ~= ""

	local card = Creator.New("Frame", {
		Name = "Input_" .. titleText,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Surface" },
		Parent = parentContainer,
	}, {
		Creator.Corner(8),
		Creator.Padding(10, 14, 10, 14),
		Creator.List(5),
	})

	local stroke = Creator.Stroke("Stroke", 1, 0)
	stroke.Parent = card

	local titleLabel = Creator.New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 17),
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
		Theme = { TextColor3 = "Text" },
		Parent = card,
	})

	if hasDesc then
		Creator.New("TextLabel", {
			Name = "Description",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = descText,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 7,
			Theme = { TextColor3 = "TextMuted" },
			Parent = card,
		})
	end

	local inputWrap = Creator.New("Frame", {
		Name = "InputBoxWrap",
		Size = UDim2.new(1, 0, 0, 30),
		ZIndex = 8,
		Theme = { BackgroundColor3 = "Input" },
		Parent = card,
	}, {
		Creator.Corner(6),
		Creator.Padding(0, 10, 0, 10),
	})

	local boxStroke = Creator.Stroke("Stroke", 1, 0)
	boxStroke.Parent = inputWrap

	local textBox = Creator.New("TextBox", {
		Name = "TextBox",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = value,
		PlaceholderText = placeholder,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		ZIndex = 9,
		Theme = {
			TextColor3 = "Text",
			PlaceholderColor3 = "TextMuted",
		},
		Parent = inputWrap,
	})

	local api = {
		Type = "Input",
		Instance = card,
		Title = titleText,
		Flag = options.Flag,
		Value = value,
		Changed = changedSignal,
	}

	local function sanitize(raw: string): string
		if not numeric then
			return raw
		end
		return string.gsub(raw, "[^%d%.%-]", "")
	end

	local function commit(newVal: string, silent: boolean?)
		local clean = sanitize(newVal)
		value = clean
		api.Value = clean
		if textBox.Text ~= clean then
			textBox.Text = clean
		end
		if not silent then
			changedSignal:Fire(clean)
			if callback then
				task.spawn(callback, clean)
			end
		end
	end

	textBox.Focused:Connect(function()
		Animator.Tween(boxStroke, { Color = ThemeManager.Get("Accent"), Transparency = 0 }, "Snappy")
		Animator.Tween(stroke, { Color = ThemeManager.Get("Accent"), Transparency = 0.55 }, "Snappy")
	end)

	textBox.FocusLost:Connect(function()
		Animator.Tween(boxStroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.15 }, "Snappy")
		Animator.Tween(stroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.25 }, "Snappy")
		commit(textBox.Text, false)
	end)

	textBox:GetPropertyChangedSignal("Text"):Connect(function()
		if numeric then
			local clean = sanitize(textBox.Text)
			if clean ~= textBox.Text then
				textBox.Text = clean
				return
			end
		end
		if not onlyOnFinished then
			value = textBox.Text
			api.Value = value
			changedSignal:Fire(value)
			if callback then
				task.spawn(callback, value)
			end
		end
	end)

	function api:SetValue(newVal: string, silent: boolean?)
		commit(tostring(newVal or ""), silent)
	end

	function api:GetValue(): string
		return value
	end

	function api:OnChanged(fn: (string) -> ())
		return changedSignal:Connect(fn)
	end

	function api:SetTitle(newTitle: string)
		api.Title = newTitle
		titleLabel.Text = newTitle
	end

	function api:SetVisible(vis: boolean)
		card.Visible = vis
	end

	function api:Serialize()
		return value
	end

	function api:Deserialize(raw: any)
		if type(raw) == "string" or type(raw) == "number" then
			api:SetValue(tostring(raw), false)
		end
	end

	if options.Tooltip and ctx.Tooltip then
		ctx.Tooltip:Attach(card, options.Tooltip)
	end

	if options.Flag and ctx.RegisterFlag then
		ctx.RegisterFlag(options.Flag, api)
	end

	if ctx.RegisterSearchable then
		ctx.RegisterSearchable(card, titleText .. " " .. descText)
	end

	return api
end

return Input
