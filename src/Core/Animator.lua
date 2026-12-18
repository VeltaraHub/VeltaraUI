-- VesperUI :: Core/Animator.lua
-- Fluid visionOS-inspired motion engine with curated easing curves, tween tracking, ripples, and scale pops.

local Services = require(script.Parent.Services)
local TweenService = Services.TweenService

local Animator = {}

Animator.Presets = {
	Instant = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Snappy = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Silk = TweenInfo.new(0.40, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	Spring = TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	SpringTight = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Exit = TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
	Linear = TweenInfo.new(0.25, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
}

local activeTweens: { [Instance]: { [string]: Tween } } = setmetatable({}, { __mode = "k" }) :: any

function Animator.ResolveInfo(presetOrInfo: (string | TweenInfo | number)?): TweenInfo
	if typeof(presetOrInfo) == "TweenInfo" then
		return presetOrInfo
	elseif type(presetOrInfo) == "string" then
		return Animator.Presets[presetOrInfo] or Animator.Presets.Smooth
	elseif type(presetOrInfo) == "number" then
		return TweenInfo.new(presetOrInfo, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
	return Animator.Presets.Smooth
end

function Animator.Tween(instance: Instance, properties: { [string]: any }, presetOrInfo: (string | TweenInfo | number)?, onComplete: (() -> ())?): Tween?
	if not instance or not instance.Parent then
		if instance then
			for prop, val in pairs(properties) do
				pcall(function()
					(instance :: any)[prop] = val
				end)
			end
		end
		if onComplete then
			task.spawn(onComplete)
		end
		return nil
	end

	local info = Animator.ResolveInfo(presetOrInfo)
	local bucket = activeTweens[instance]
	if not bucket then
		bucket = {}
		activeTweens[instance] = bucket
	end

	for prop in pairs(properties) do
		local existing = bucket[prop]
		if existing then
			pcall(function()
				existing:Cancel()
			end)
			bucket[prop] = nil
		end
	end

	local ok, tween = pcall(function()
		return TweenService:Create(instance, info, properties)
	end)
	if not ok or not tween then
		return nil
	end

	for prop in pairs(properties) do
		bucket[prop] = tween
	end

	tween.Completed:Connect(function(state)
		for prop, tracked in pairs(bucket) do
			if tracked == tween then
				bucket[prop] = nil
			end
		end
		if state == Enum.PlaybackState.Completed and onComplete then
			onComplete()
		end
	end)

	tween:Play()
	return tween
end

function Animator.Ripple(target: GuiObject, accentColor: Color3?, inputPosition: Vector2?)
	if not target or not target.Parent then
		return
	end

	local absPos = target.AbsolutePosition
	local absSize = target.AbsoluteSize
	local maxDim = math.max(absSize.X, absSize.Y) * 2.1

	local relX = 0.5
	local relY = 0.5
	if inputPosition and absSize.X > 0 and absSize.Y > 0 then
		relX = math.clamp((inputPosition.X - absPos.X) / absSize.X, 0, 1)
		relY = math.clamp((inputPosition.Y - absPos.Y) / absSize.Y, 0, 1)
	end

	local ripple = Instance.new("Frame")
	ripple.Name = "_VesperRipple"
	ripple.AnchorPoint = Vector2.new(0.5, 0.5)
	ripple.Position = UDim2.fromScale(relX, relY)
	ripple.Size = UDim2.fromOffset(0, 0)
	ripple.BackgroundColor3 = accentColor or Color3.fromRGB(37, 99, 235)
	ripple.BackgroundTransparency = 0.84
	ripple.BorderSizePixel = 0
	ripple.ZIndex = target.ZIndex + 4
	ripple.Active = false

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = ripple

	ripple.Parent = target

	local tween = TweenService:Create(
		ripple,
		TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{
			Size = UDim2.fromOffset(maxDim, maxDim),
			BackgroundTransparency = 1,
		}
	)
	tween.Completed:Connect(function()
		if ripple and ripple.Parent then
			ripple:Destroy()
		end
	end)
	tween:Play()
end

function Animator.PressBounce(target: GuiObject, scaleDown: number?)
	local uiScale = target:FindFirstChild("_VesperPressScale") :: UIScale?
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Name = "_VesperPressScale"
		uiScale.Scale = 1
		uiScale.Parent = target
	end

	Animator.Tween(uiScale :: UIScale, { Scale = scaleDown or 0.97 }, "Instant", function()
		if uiScale and uiScale.Parent then
			Animator.Tween(uiScale :: UIScale, { Scale = 1 }, "SpringTight")
		end
	end)
end

return Animator
