-- VesperUI :: Components/Label.lua
-- Lightweight frameless live status caption (e.g. "Auto claim is off", "Peppermints: 350") matching reference.

local Creator = require(script.Parent.Parent.Core.Creator)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Label = {}

export type LabelOptions = {
	Text: string?,
	Title: string?,
	Name: string?,
	Color: (Color3 | string)?,
	FullWidth: boolean?,
	Column: ("Left" | "Right")?,
}

function Label.Create(ctx: any, optionsOrText: (LabelOptions | string)?)
	local options: LabelOptions = if type(optionsOrText) == "string"
		then { Text = optionsOrText }
		else (optionsOrText or {})

	local textVal = options.Text or options.Title or options.Name or ""
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

	local colorOpt = options.Color
	local labelProps: { [string]: any } = {
		Name = "StatusLabel",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = textVal,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextWrapped = true,
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 7,
		Parent = parentContainer,
	}

	if typeof(colorOpt) == "Color3" then
		labelProps.TextColor3 = colorOpt
	else
		labelProps.Theme = { TextColor3 = (colorOpt :: string?) or "TextMuted" }
	end

	local lbl = Creator.New("TextLabel", labelProps, {
		Creator.Padding(1, 2, 1, 2),
	})

	local api = {
		Type = "Label",
		Instance = lbl,
		Text = textVal,
	}

	function api:SetText(newText: string)
		api.Text = newText
		lbl.Text = newText
	end

	function api:Set(newText: string)
		api:SetText(newText)
	end

	function api:SetColor(colorOrToken: Color3 | string)
		if typeof(colorOrToken) == "Color3" then
			ThemeManager.Unbind(lbl, "TextColor3")
			lbl.TextColor3 = colorOrToken
		else
			ThemeManager.Bind(lbl, "TextColor3", colorOrToken)
		end
	end

	function api:SetVisible(vis: boolean)
		lbl.Visible = vis
	end

	if ctx.RegisterSearchable then
		ctx.RegisterSearchable(lbl, textVal)
	end

	return api
end

return Label
