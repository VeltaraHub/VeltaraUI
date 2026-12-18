-- VesperUI :: Components/Divider.lua
-- Subtle 1px dark slate separator with optional centered uppercase label.

local Creator = require(script.Parent.Parent.Core.Creator)

local Divider = {}

function Divider.Create(ctx: any, labelText: string?)
	local hasLabel = labelText ~= nil and labelText ~= ""
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent({ FullWidth = true }) else ctx.Container

	local holder = Creator.New("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, if hasLabel then 18 else 8),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = parentContainer,
	})

	Creator.New("Frame", {
		Name = "Line",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Divider" },
		Parent = holder,
	})

	if hasLabel then
		Creator.New("TextLabel", {
			Name = "Label",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 16),
			Text = string.upper(labelText :: string),
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			ZIndex = 7,
			Theme = {
				BackgroundColor3 = "Canvas",
				TextColor3 = "TextMuted",
			},
			Parent = holder,
		}, {
			Creator.Padding(0, 8, 0, 8),
		})
	end

	return {
		Type = "Divider",
		Instance = holder,
	}
end

return Divider
