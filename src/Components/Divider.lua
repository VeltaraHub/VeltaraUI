-- VesperUI :: Components/Divider.lua
-- Subtle frosted hairline separator spanning full width with optional centered label.

local Creator = require(script.Parent.Parent.Core.Creator)

local Divider = {}

function Divider.Create(ctx: any, labelText: string?)
	local hasLabel = labelText ~= nil and labelText ~= ""
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent({ FullWidth = true }) else ctx.Container

	local holder = Creator.New("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, if hasLabel then 20 else 10),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = parentContainer,
	})

	local line = Creator.New("Frame", {
		Name = "Line",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.25,
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Divider" },
		Parent = holder,
	})

	if hasLabel then
		line.BackgroundTransparency = 0.35
		Creator.New("TextLabel", {
			Name = "Label",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 18),
			Text = string.upper(labelText :: string),
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			ZIndex = 7,
			Theme = {
				BackgroundColor3 = "Glass",
				TextColor3 = "TextMuted",
			},
			Parent = holder,
		}, {
			Creator.PillCorner(),
			Creator.Padding(0, 10, 0, 10),
		})
	end

	return {
		Type = "Divider",
		Instance = holder,
	}
end

return Divider
