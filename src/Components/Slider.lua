-- VesperUI :: Components/Slider.lua
-- Crisp Midnight Slate slider row with editable value pill, inset thumb, and mouse+touch dragging.

local Services = require(script.Parent.Parent.Core.Services)
local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Signal = require(script.Parent.Parent.Core.Signal)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local UserInputService = Services.UserInputService

local Slider = {}

export type SliderOptions = {
	Title: string?,
	Description: string?,
	Min: number?,
	Max: number?,
	Default: number?,
	Increment: number?,
	Suffix: string?,
	Flag: string?,
	Tooltip: string?,
	FullWidth: boolean?,
	Column: ("Left" | "Right")?,
	Callback: ((number) -> ())?,
}

local function roundToStep(val: number, step: number, minVal: number, maxVal: number): number
	local clamped = math.clamp(val, minVal, maxVal)
	if step <= 0 then
		return clamped
	end
	local snapped = minVal + math.floor((clamped - minVal) / step + 0.5) * step
	snapped = math.clamp(snapped, minVal, maxVal)
	local decimals = 0
	if step < 1 then
		local str = tostring(step)
		local dot = string.find(str, ".", 1, true)
		if dot then
			decimals = #str - dot
		end
	end
	local mult = 10 ^ decimals
	return math.floor(snapped * mult + 0.5) / mult
end

function Slider.Create(ctx: any, options: SliderOptions)
	local titleText = options.Title or "Slider"
	local descText = options.Description or ""
	local minVal = options.Min or 0
	local maxVal = options.Max or 100
	local step = options.Increment or 1
	local suffix = options.Suffix or ""
	local callback = options.Callback
	local changedSignal = Signal.new()
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

	local value = roundToStep(options.Default or minVal, step, minVal, maxVal)
	local hasDesc = descText ~= ""

	local card = Creator.New("Frame", {
		Name = "Slider_" .. titleText,
		Size = UDim2.new(1, 0, 0, if hasDesc then 74 else 60),
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Surface" },
		Parent = parentContainer,
	}, {
		Creator.Corner(8),
		Creator.Padding(10, 14, 10, 14),
	})

	local stroke = Creator.Stroke("Stroke", 1, 0)
	stroke.Parent = card

	local topRow = Creator.New("Frame", {
		Name = "TopRow",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = card,
	})

	local titleLabel = Creator.New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, -76, 1, 0),
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
		Theme = { TextColor3 = "Text" },
		Parent = topRow,
	})

	local valuePill = Creator.New("TextBox", {
		Name = "ValuePill",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(38, 20),
		Text = tostring(value) .. suffix,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		ClearTextOnFocus = false,
		ZIndex = 8,
		Theme = {
			BackgroundColor3 = "Input",
			TextColor3 = "Accent",
		},
		Parent = topRow,
	}, {
		Creator.Corner(5),
		Creator.Stroke("Stroke", 1, 0),
		Creator.Padding(0, 8, 0, 8),
	})

	if hasDesc then
		Creator.New("TextLabel", {
			Name = "Description",
			Position = UDim2.fromOffset(0, 21),
			Size = UDim2.new(1, -60, 0, 14),
			BackgroundTransparency = 1,
			Text = descText,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
			Theme = { TextColor3 = "TextMuted" },
			Parent = card,
		})
	end

	local hitArea = Creator.New("TextButton", {
		Name = "SliderHitArea",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 2),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 8,
		Parent = card,
	})

	local track = Creator.New("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 7, 0.5, 0),
		Size = UDim2.new(1, -14, 0, 4),
		ZIndex = 8,
		Theme = { BackgroundColor3 = "Input" },
		Parent = hitArea,
	}, {
		Creator.PillCorner(),
		Creator.Stroke("Stroke", 1, 0.3),
	})

	local fill = Creator.New("Frame", {
		Name = "Fill",
		Size = UDim2.new(0, 0, 1, 0),
		ZIndex = 9,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = track,
	}, {
		Creator.PillCorner(),
	})

	local thumb = Creator.New("Frame", {
		Name = "Thumb",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		ZIndex = 10,
		Parent = track,
	}, {
		Creator.PillCorner(),
		Creator.Stroke("Accent", 1.5, 0.25),
	})

	local thumbScale = Creator.New("UIScale", {
		Scale = 1,
		Parent = thumb,
	})

	local function renderValue(instant: boolean?)
		local alpha = 0
		if maxVal > minVal then
			alpha = math.clamp((value - minVal) / (maxVal - minVal), 0, 1)
		end

		if not valuePill:IsFocused() then
			valuePill.Text = tostring(value) .. suffix
		end

		local preset = if instant then "Instant" else "Snappy"
		Animator.Tween(fill, { Size = UDim2.new(alpha, 0, 1, 0) }, preset)
		Animator.Tween(thumb, { Position = UDim2.new(alpha, 0, 0.5, 0) }, preset)
	end

	renderValue(true)

	local api = {
		Type = "Slider",
		Instance = card,
		Title = titleText,
		Flag = options.Flag,
		Value = value,
		Changed = changedSignal,
	}

	function api:SetValue(newVal: number, silent: boolean?)
		local snapped = roundToStep(newVal, step, minVal, maxVal)
		local changed = snapped ~= value
		value = snapped
		api.Value = snapped
		renderValue(false)

		if changed and not silent then
			changedSignal:Fire(snapped)
			if callback then
				task.spawn(callback, snapped)
			end
		end
	end

	function api:GetValue(): number
		return value
	end

	function api:OnChanged(fn: (number) -> ())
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
		if type(raw) == "number" then
			api:SetValue(raw, false)
		end
	end

	local dragging = false
	local function updateFromX(inputX: number)
		local absPos = track.AbsolutePosition.X
		local absWidth = math.max(1, track.AbsoluteSize.X)
		local ratio = math.clamp((inputX - absPos) / absWidth, 0, 1)
		local rawVal = minVal + (maxVal - minVal) * ratio
		api:SetValue(rawVal, false)
	end

	hitArea.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			Animator.Tween(thumbScale, { Scale = 1.2 }, "SpringTight")
			Animator.Tween(stroke, { Color = ThemeManager.Get("Accent") }, "Snappy")
			updateFromX(input.Position.X)
		end
	end)

	local moveConn = UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)

	local endConn = UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			Animator.Tween(thumbScale, { Scale = 1 }, "SpringTight")
			Animator.Tween(stroke, { Color = ThemeManager.Get("Stroke") }, "Snappy")
		end
	end)

	if ctx.Maid then
		ctx.Maid:GiveTask(moveConn)
		ctx.Maid:GiveTask(endConn)
	end

	card.MouseEnter:Connect(function()
		Animator.Tween(card, { BackgroundColor3 = ThemeManager.Get("SurfaceHover") }, "Snappy")
		if not dragging then
			Animator.Tween(stroke, { Color = ThemeManager.Get("StrokeStrong") }, "Snappy")
		end
	end)
	card.MouseLeave:Connect(function()
		Animator.Tween(card, { BackgroundColor3 = ThemeManager.Get("Surface") }, "Snappy")
		if not dragging then
			Animator.Tween(stroke, { Color = ThemeManager.Get("Stroke") }, "Snappy")
		end
	end)

	valuePill.Focused:Connect(function()
		valuePill.Text = tostring(value)
	end)
	valuePill.FocusLost:Connect(function()
		local parsed = tonumber(valuePill.Text)
		if parsed then
			api:SetValue(parsed, false)
		else
			valuePill.Text = tostring(value) .. suffix
		end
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

return Slider
