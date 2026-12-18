-- VesperUI :: Components/Paragraph.lua
-- Crisp Midnight Slate informational card with optional icon & badge.

local Creator = require(script.Parent.Parent.Core.Creator)
local Icons = require(script.Parent.Parent.Core.Icons)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Paragraph = {}

function Paragraph.Create(ctx: any, options: {
	Title: string?,
	Content: string?,
	Icon: string?,
	Accent: boolean?,
	Badge: string?,
	FullWidth: boolean?,
	Column: ("Left" | "Right")?,
})
	local titleText = options.Title or "Information"
	local contentText = options.Content or ""
	local accentStyle = options.Accent == true
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

	local card = Creator.New("Frame", {
		Name = "Paragraph_" .. titleText,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 6,
		Theme = {
			BackgroundColor3 = if accentStyle then "AccentSoft" else "Surface",
		},
		Parent = parentContainer,
	}, {
		Creator.Corner(8),
		Creator.Stroke(if accentStyle then "Accent" else "Stroke", 1, if accentStyle then 0.6 else 0),
		Creator.Padding(11, 14, 11, 14),
	})

	local leftOffset = 0
	if options.Icon then
		local ico = Icons.Create(options.Icon, 14, ThemeManager.Get(if accentStyle then "Accent" else "TextSecondary"), 8)
		ico.Position = UDim2.fromOffset(0, 2)
		ico.Parent = card
		leftOffset = 22
	end

	local body = Creator.New("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(leftOffset, 0),
		Size = UDim2.new(1, -leftOffset, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = card,
	}, {
		Creator.List(4),
	})

	local titleRow = Creator.New("Frame", {
		Name = "TitleRow",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = body,
	})

	local titleLabel = Creator.New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, if options.Badge then -68 else 0, 1, 0),
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
		Theme = { TextColor3 = "Text" },
		Parent = titleRow,
	})

	if options.Badge then
		Creator.New("TextLabel", {
			Name = "Badge",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 18),
			Text = options.Badge,
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			ZIndex = 8,
			Theme = {
				BackgroundColor3 = "AccentSoft",
				TextColor3 = "Accent",
			},
			Parent = titleRow,
		}, {
			Creator.Corner(5),
			Creator.Padding(0, 7, 0, 7),
		})
	end

	local contentLabel = Creator.New("TextLabel", {
		Name = "Content",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = contentText,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextWrapped = true,
		LineHeight = 1.3,
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = contentText ~= "",
		ZIndex = 7,
		Theme = { TextColor3 = "TextSecondary" },
		Parent = body,
	})

	local api = {
		Type = "Paragraph",
		Instance = card,
		Title = titleText,
	}

	function api:SetTitle(newTitle: string)
		api.Title = newTitle
		titleLabel.Text = newTitle
	end

	function api:SetContent(newContent: string)
		contentLabel.Text = newContent
		contentLabel.Visible = newContent ~= ""
	end

	function api:SetVisible(vis: boolean)
		card.Visible = vis
	end

	if ctx.RegisterSearchable then
		ctx.RegisterSearchable(card, titleText .. " " .. contentText)
	end

	return api
end

return Paragraph
