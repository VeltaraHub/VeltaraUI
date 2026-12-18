-- VesperUI :: Systems/MobileToggle.lua
-- Draggable square Logo B button for mobile & touch quick-toggle.

local Services = require(script.Parent.Parent.Core.Services)
local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local UserInputService = Services.UserInputService

local MobileToggle = {}
MobileToggle.__index = MobileToggle

export type MobileToggleOptions = {
	Icon: string?,
	Position: UDim2?,
	OnToggle: () -> (),
}

function MobileToggle.Create(screenGui: ScreenGui, maid: any, options: MobileToggleOptions)
	local self = setmetatable({}, MobileToggle)

	local btn = Creator.New("TextButton", {
		Name = "VesperMobileToggle",
		AnchorPoint = Vector2.new(0, 0),
		Position = options.Position or UDim2.new(0, 22, 1, -78),
		Size = UDim2.fromOffset(52, 52),
		BackgroundTransparency = 0.02,
		Text = "",
		ZIndex = 130,
		Theme = {
			BackgroundColor3 = "Canvas",
		},
		Parent = screenGui,
	}, {
		Creator.Corner(13),
		Creator.Stroke("StrokeStrong", 1.2, 0),
	})

	Creator.AmbientShadow(btn, 13, true)

	local orbScale = Creator.New("UIScale", {
		Scale = 1,
		Parent = btn,
	})

	local icon = Icons.Create(options.Icon or "vesper", 30, ThemeManager.Get("Accent"), 132)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Parent = btn

	maid:GiveTask(ThemeManager.OnChange(function(palette)
		Icons.SetColor(icon, palette.Accent)
	end))

	local dragging = false
	local moved = false
	local dragStart = Vector2.zero
	local startPos = btn.Position

	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = btn.Position
			Animator.Tween(orbScale, { Scale = 0.92 }, "Instant")
		end
	end)

	local moveConn = UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			if delta.Magnitude > 7 then
				moved = true
			end
			if moved then
				local viewport = Services.GetViewportSize()
				local newX = math.clamp(startPos.X.Offset + delta.X, 10, math.max(10, viewport.X - 60))
				local newY = math.clamp(startPos.Y.Offset + delta.Y, 10, math.max(10, viewport.Y - 60))
				btn.Position = UDim2.new(startPos.X.Scale, newX, startPos.Y.Scale, newY)
			end
		end
	end)

	local endConn = UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			Animator.Tween(orbScale, { Scale = 1 }, "SpringTight")
			if not moved and options.OnToggle then
				task.spawn(options.OnToggle)
			end
		end
	end)

	maid:GiveTask(moveConn)
	maid:GiveTask(endConn)

	self.Instance = btn
	return self
end

function MobileToggle:SetVisible(visible: boolean)
	self.Instance.Visible = visible
end

function MobileToggle:Destroy()
	if self.Instance then
		self.Instance:Destroy()
	end
end

return MobileToggle
