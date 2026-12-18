-- VesperUI :: Systems/Tooltip.lua
-- Floating Midnight Slate pill tooltip with smooth fade & viewport clamping.

local Services = require(script.Parent.Parent.Core.Services)
local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)

local Tooltip = {}
Tooltip.__index = Tooltip

function Tooltip.new(screenGui: ScreenGui)
	local self = setmetatable({}, Tooltip)
	self._activeTarget = nil
	self._showToken = 0

	local frame = Creator.New("Frame", {
		Name = "VesperTooltip",
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 200,
		Theme = { BackgroundColor3 = "SurfaceElevated" },
		Parent = screenGui,
	}, {
		Creator.Corner(10),
		Creator.Padding(6, 12, 6, 12),
	})

	local stroke = Creator.Stroke("Stroke", 1, 1)
	stroke.Parent = frame

	local label = Creator.New("TextLabel", {
		Name = "Text",
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Text = "",
		TextSize = 11,
		Font = Enum.Font.GothamMedium,
		TextWrapped = true,
		TextTransparency = 1,
		ZIndex = 201,
		Theme = { TextColor3 = "Text" },
		Parent = frame,
	}, {
		Creator.New("UISizeConstraint", {
			MaxSize = Vector2.new(240, 200),
		}),
	})

	self._frame = frame
	self._stroke = stroke
	self._label = label

	self._moveConn = Services.UserInputService.InputChanged:Connect(function(input)
		if self._frame.Visible and input.UserInputType == Enum.UserInputType.MouseMovement then
			self:_updatePosition(Vector2.new(input.Position.X, input.Position.Y))
		end
	end)

	return self
end

function Tooltip:_updatePosition(mousePos: Vector2)
	local viewport = Services.GetViewportSize()
	local size = self._frame.AbsoluteSize
	local x = mousePos.X + 14
	local y = mousePos.Y + 18

	if x + size.X + 12 > viewport.X then
		x = mousePos.X - size.X - 12
	end
	if y + size.Y + 12 > viewport.Y then
		y = mousePos.Y - size.Y - 12
	end

	self._frame.Position = UDim2.fromOffset(math.max(8, x), math.max(8, y))
end

function Tooltip:Attach(target: GuiObject, text: string)
	if not text or text == "" then
		return
	end

	target.MouseEnter:Connect(function(x, y)
		self._activeTarget = target
		self._showToken += 1
		local myToken = self._showToken

		task.delay(0.26, function()
			if self._showToken ~= myToken or self._activeTarget ~= target then
				return
			end
			self._label.Text = text
			self._frame.Visible = true
			self:_updatePosition(Vector2.new(x, y))
			Animator.Tween(self._frame, { BackgroundTransparency = 0.06 }, "Snappy")
			Animator.Tween(self._stroke, { Transparency = 0.2 }, "Snappy")
			Animator.Tween(self._label, { TextTransparency = 0 }, "Snappy")
		end)
	end)

	target.MouseLeave:Connect(function()
		if self._activeTarget == target then
			self._activeTarget = nil
			self._showToken += 1
			Animator.Tween(self._frame, { BackgroundTransparency = 1 }, "Instant")
			Animator.Tween(self._stroke, { Transparency = 1 }, "Instant")
			Animator.Tween(self._label, { TextTransparency = 1 }, "Instant", function()
				if not self._activeTarget and self._frame then
					self._frame.Visible = false
				end
			end)
		end
	end)
end

function Tooltip:Destroy()
	if self._moveConn then
		self._moveConn:Disconnect()
		self._moveConn = nil
	end
	if self._frame then
		self._frame:Destroy()
	end
end

return Tooltip
