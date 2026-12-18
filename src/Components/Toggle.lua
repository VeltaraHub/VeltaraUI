-- VesperUI :: Components/Toggle.lua
-- Elevated Liquid Glass Bento Toggle card with crisp iOS/visionOS cobalt pill switch & spring thumb.

local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Signal = require(script.Parent.Parent.Core.Signal)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Toggle = {}

export type ToggleOptions = {
	Title: string?,
	Description: string?,
	Default: boolean?,
	Flag: string?,
	Tooltip: string?,
	Locked: boolean?,
	FullWidth: boolean?,
	Column: ("Left" | "Right")?,
	Callback: ((boolean) -> ())?,
}

function Toggle.Create(ctx: any, options: ToggleOptions)
	local titleText = options.Title or "Toggle"
	local descText = options.Description or ""
	local value = options.Default == true
	local locked = options.Locked == true
	local callback = options.Callback
	local changedSignal = Signal.new()
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

	local hasDesc = descText ~= ""

	local card = Creator.New("TextButton", {
		Name = "Toggle_" .. titleText,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 6,
		Theme = {
			BackgroundColor3 = "Surface",
			BackgroundTransparency = "CardAlpha",
		},
		Parent = parentContainer,
	}, {
		Creator.Corner(16),
		Creator.Padding(16, 18, 16, 18),
	})

	local stroke = Creator.Stroke("Stroke", 1, 0.35)
	stroke.Parent = card

	local textWrap = Creator.New("Frame", {
		Name = "TextWrap",
		Size = UDim2.new(1, -60, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = card,
	}, {
		Creator.List(4),
	})

	local titleLabel = Creator.New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 7,
		Theme = { TextColor3 = "Text" },
		Parent = textWrap,
	})

	local descLabel = Creator.New("TextLabel", {
		Name = "Description",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = descText,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextWrapped = true,
		LineHeight = 1.25,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = hasDesc,
		ZIndex = 7,
		Theme = { TextColor3 = "TextSecondary" },
		Parent = textWrap,
	})

	-- Crisp Apple-style pill toggle (46x26)
	local track = Creator.New("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(46, 26),
		ZIndex = 8,
		Parent = card,
	}, {
		Creator.PillCorner(),
	})

	local trackStroke = Creator.Stroke("Stroke", 1, 0.35)
	trackStroke.Parent = track

	local thumb = Creator.New("Frame", {
		Name = "Thumb",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		ZIndex = 9,
		Parent = track,
	}, {
		Creator.PillCorner(),
		Creator.Stroke("Shadow", 1, 0.88),
	})

	local lockOverlay = Creator.New("Frame", {
		Name = "LockOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.5,
		Visible = locked,
		ZIndex = 12,
		Theme = { BackgroundColor3 = "Glass" },
		Parent = card,
	})

	local function renderState(instant: boolean?)
		local preset = if instant then "Instant" else "Spring"
		local colorPreset = if instant then "Instant" else "Snappy"
		if value then
			Animator.Tween(track, { BackgroundColor3 = ThemeManager.Get("Accent") }, colorPreset)
			Animator.Tween(trackStroke, { Color = ThemeManager.Get("Accent"), Transparency = 0.45 }, colorPreset)
			Animator.Tween(thumb, {
				Position = UDim2.new(0, 23, 0.5, 0),
			}, preset)
		else
			Animator.Tween(track, { BackgroundColor3 = ThemeManager.Get("Divider") }, colorPreset)
			Animator.Tween(trackStroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.25 }, colorPreset)
			Animator.Tween(thumb, {
				Position = UDim2.new(0, 3, 0.5, 0),
			}, preset)
		end
	end

	local themeConn = ThemeManager.OnChange(function()
		renderState(false)
	end)
	if ctx.Maid then
		ctx.Maid:GiveTask(themeConn)
	end

	renderState(true)

	card.MouseEnter:Connect(function()
		if locked then
			return
		end
		Animator.Tween(card, { BackgroundColor3 = ThemeManager.Get("SurfaceHover") }, "Snappy")
		Animator.Tween(stroke, { Color = ThemeManager.Get("Accent"), Transparency = 0.6 }, "Snappy")
	end)

	card.MouseLeave:Connect(function()
		Animator.Tween(card, { BackgroundColor3 = ThemeManager.Get("Surface") }, "Snappy")
		Animator.Tween(stroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.35 }, "Snappy")
	end)

	local api = {
		Type = "Toggle",
		Instance = card,
		Title = titleText,
		Flag = options.Flag,
		Value = value,
		Changed = changedSignal,
	}

	function api:SetValue(newVal: boolean, silent: boolean?)
		local boolVal = newVal == true
		if boolVal == value and not silent then
			renderState(false)
			return
		end
		value = boolVal
		api.Value = boolVal
		renderState(false)

		if not silent then
			changedSignal:Fire(boolVal)
			if callback then
				task.spawn(callback, boolVal)
			end
		end
	end

	function api:GetValue(): boolean
		return value
	end

	function api:Toggle()
		api:SetValue(not value)
	end

	function api:OnChanged(fn: (boolean) -> ())
		return changedSignal:Connect(fn)
	end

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
		card.Visible = vis
	end

	function api:Serialize()
		return value
	end

	function api:Deserialize(raw: any)
		if type(raw) == "boolean" then
			api:SetValue(raw, false)
		end
	end

	card.MouseButton1Click:Connect(function()
		if locked then
			return
		end
		Animator.PressBounce(thumb, 0.88)
		api:SetValue(not value, false)
	end)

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

return Toggle
