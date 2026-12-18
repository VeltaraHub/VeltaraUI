-- VesperUI :: Components/Button.lua
-- Crisp Midnight Slate action button row supporting Default, Primary, Danger, and Ghost variants.

local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Button = {}

export type ButtonOptions = {
	Title: string?,
	Description: string?,
	Variant: ("Default" | "Primary" | "Danger" | "Ghost")?,
	Icon: string?,
	Tooltip: string?,
	Locked: boolean?,
	FullWidth: boolean?,
	Column: ("Left" | "Right")?,
	Callback: (() -> ())?,
}

function Button.Create(ctx: any, options: ButtonOptions)
	local titleText = options.Title or "Button"
	local descText = options.Description or ""
	local variant = options.Variant or "Default"
	local locked = options.Locked == true
	local callback = options.Callback
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

	local bgToken = "Surface"
	local hoverToken = "SurfaceHover"
	local strokeToken = "Stroke"
	local titleToken = "Text"
	local descToken = "TextMuted"
	local isSolid = false

	if variant == "Primary" then
		bgToken = "Accent"
		hoverToken = "AccentHover"
		strokeToken = "Accent"
		titleToken = "TextOnAccent"
		descToken = "TextOnAccent"
		isSolid = true
	elseif variant == "Danger" then
		bgToken = "Danger"
		hoverToken = "Danger"
		strokeToken = "Danger"
		titleToken = "TextOnAccent"
		descToken = "TextOnAccent"
		isSolid = true
	elseif variant == "Ghost" then
		bgToken = "Input"
		hoverToken = "SurfaceHover"
		strokeToken = "Stroke"
	end

	local hasDesc = descText ~= ""

	local btn = Creator.New("TextButton", {
		Name = "Button_" .. titleText,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 6,
		Theme = { BackgroundColor3 = bgToken },
		Parent = parentContainer,
	}, {
		Creator.Corner(8),
		Creator.Padding(11, 14, 11, 14),
	})

	local stroke = Creator.Stroke(strokeToken, 1, if isSolid then 0.4 else 0)
	stroke.Parent = btn

	local leftOffset = 0
	if options.Icon then
		local ico = Icons.Create(options.Icon, 14, ThemeManager.Get(if isSolid then "TextOnAccent" else "TextSecondary"), 8)
		ico.AnchorPoint = Vector2.new(0, 0.5)
		ico.Position = UDim2.new(0, 0, 0.5, 0)
		ico.Parent = btn
		leftOffset = 22
	end

	local textWrap = Creator.New("Frame", {
		Name = "TextWrap",
		Position = UDim2.fromOffset(leftOffset, 0),
		Size = UDim2.new(1, -leftOffset - 22, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = btn,
	}, {
		Creator.List(3),
	})

	local titleLabel = Creator.New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 7,
		Theme = { TextColor3 = titleToken },
		Parent = textWrap,
	})

	local descLabel = Creator.New("TextLabel", {
		Name = "Description",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = descText,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextWrapped = true,
		TextTransparency = if isSolid then 0.2 else 0,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = hasDesc,
		ZIndex = 7,
		Theme = { TextColor3 = descToken },
		Parent = textWrap,
	})

	local arrow = Icons.Create("chevron-right", 11, ThemeManager.Get(if isSolid then "TextOnAccent" else "TextMuted"), 8)
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, 0, 0.5, 0)
	arrow.Parent = btn

	local lockOverlay = Creator.New("Frame", {
		Name = "LockOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.55,
		Visible = locked,
		ZIndex = 12,
		Theme = { BackgroundColor3 = "Canvas" },
		Parent = btn,
	})

	btn.MouseEnter:Connect(function()
		if locked then
			return
		end
		Animator.Tween(btn, { BackgroundColor3 = ThemeManager.Get(hoverToken) }, "Snappy")
		if not isSolid then
			Animator.Tween(stroke, { Color = ThemeManager.Get("StrokeStrong") }, "Snappy")
		end
		Animator.Tween(arrow, { Position = UDim2.new(1, 3, 0.5, 0) }, "Snappy")
	end)

	btn.MouseLeave:Connect(function()
		Animator.Tween(btn, { BackgroundColor3 = ThemeManager.Get(bgToken) }, "Snappy")
		Animator.Tween(stroke, { Color = ThemeManager.Get(strokeToken) }, "Snappy")
		Animator.Tween(arrow, { Position = UDim2.new(1, 0, 0.5, 0) }, "Snappy")
	end)

	btn.InputBegan:Connect(function(input)
		if locked then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Animator.Ripple(btn, ThemeManager.Get(if isSolid then "TextOnAccent" else "Accent"), Vector2.new(input.Position.X, input.Position.Y))
			Animator.PressBounce(btn, 0.985)
		end
	end)

	btn.MouseButton1Click:Connect(function()
		if locked then
			return
		end
		if callback then
			task.spawn(callback)
		end
	end)

	if options.Tooltip and ctx.Tooltip then
		ctx.Tooltip:Attach(btn, options.Tooltip)
	end

	local api = {
		Type = "Button",
		Instance = btn,
		Title = titleText,
	}

	function api:SetTitle(newTitle: string)
		api.Title = newTitle
		titleLabel.Text = newTitle
	end

	function api:SetDescription(newDesc: string)
		descLabel.Text = newDesc
		descLabel.Visible = newDesc ~= ""
	end

	function api:SetLocked(isLocked: boolean)
		locked = isLocked
		lockOverlay.Visible = isLocked
	end

	function api:SetVisible(vis: boolean)
		btn.Visible = vis
	end

	function api:Fire()
		if not locked and callback then
			task.spawn(callback)
		end
	end

	if ctx.RegisterSearchable then
		ctx.RegisterSearchable(btn, titleText .. " " .. descText)
	end

	return api
end

return Button
