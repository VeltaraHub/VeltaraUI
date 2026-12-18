-- VesperUI :: Systems/Notification.lua
-- Midnight Slate floating toast pills with circular status badge & hairline bottom progress bar.

local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local Normalize = require(script.Parent.Parent.Core.Normalize)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Notification = {}
Notification.__index = Notification

export type NotifyOptions = {
	Title: string?,
	Content: string?,
	Duration: number?,
	Type: ("Info" | "Success" | "Warning" | "Danger" | "Accent")?,
	Icon: string?,
}

local TYPE_TOKEN_MAP = {
	Info = "Info",
	Success = "Success",
	Warning = "Warning",
	Danger = "Danger",
	Error = "Danger",
	Accent = "Accent",
}

local TYPE_ICON_MAP = {
	Info = "info",
	Success = "success",
	Warning = "warning",
	Danger = "error",
	Error = "error",
	Accent = "spark",
}

function Notification.new(screenGui: ScreenGui)
	local self = setmetatable({}, Notification)

	local container = Creator.New("Frame", {
		Name = "VesperNotifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24, 1, -24),
		Size = UDim2.new(0, 310, 1, -48),
		BackgroundTransparency = 1,
		ZIndex = 120,
		Parent = screenGui,
	}, {
		Creator.List(10, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom),
	})

	self._container = container
	return self
end

function Notification:Notify(rawOptions: NotifyOptions)
	local options = Normalize.Notify(rawOptions)
	local titleText = options.Title or "Notification"
	local contentText = options.Content or ""
	local duration = options.Duration or 4.0
	local kind = options.Type or "Info"
	local token = TYPE_TOKEN_MAP[kind] or "Info"
	local iconName = options.Icon or TYPE_ICON_MAP[kind] or "info"

	local wrapper = Creator.New("Frame", {
		Name = "ToastWrapper",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 120,
		Parent = self._container,
	})

	local card = Creator.New("Frame", {
		Name = "ToastPill",
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.02,
		ClipsDescendants = true,
		ZIndex = 121,
		Theme = {
			BackgroundColor3 = "Section",
		},
		Parent = wrapper,
	}, {
		Creator.Corner(10),
		Creator.Stroke("StrokeStrong", 1, 0.1),
	})

	local cardScale = Creator.New("UIScale", {
		Scale = 0.94,
		Parent = card,
	})

	local body = Creator.New("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 122,
		Parent = card,
	}, {
		Creator.Padding(13, 14, 15, 14),
	})

	-- Circular solid accent status icon badge (matches Concept 4 "Config Loaded" pill!)
	local iconCircle = Creator.New("Frame", {
		Name = "StatusCircle",
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.fromOffset(0, 1),
		ZIndex = 123,
		Theme = { BackgroundColor3 = token },
		Parent = body,
	}, {
		Creator.PillCorner(),
	})

	local ico = Icons.Create(iconName, 12, ThemeManager.Get("TextOnAccent"), 124)
	ico.AnchorPoint = Vector2.new(0.5, 0.5)
	ico.Position = UDim2.fromScale(0.5, 0.5)
	ico.Parent = iconCircle

	-- Text column
	local textCol = Creator.New("Frame", {
		Name = "TextCol",
		Position = UDim2.fromOffset(34, 2),
		Size = UDim2.new(1, -54, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 123,
		Parent = body,
	}, {
		Creator.List(3),
	})

	Creator.New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 123,
		Theme = { TextColor3 = "Text" },
		Parent = textCol,
	})

	if contentText ~= "" then
		Creator.New("TextLabel", {
			Name = "Content",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = contentText,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 123,
			Theme = { TextColor3 = "TextSecondary" },
			Parent = textCol,
		})
	end

	-- Dismiss micro-button
	local closeBtn = Creator.New("TextButton", {
		Name = "Dismiss",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 2, 0, 1),
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 125,
		Parent = body,
	})
	local closeIcon = Icons.Create("close", 10, ThemeManager.Get("TextMuted"), 126)
	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Position = UDim2.fromScale(0.5, 0.5)
	closeIcon.Parent = closeBtn

	-- Sleek hairline progress bar along bottom edge
	local progressTrack = Creator.New("Frame", {
		Name = "ProgressTrack",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 2.5),
		BackgroundTransparency = 0.65,
		ZIndex = 124,
		Theme = { BackgroundColor3 = "Divider" },
		Parent = card,
	})

	local progressFill = Creator.New("Frame", {
		Name = "Fill",
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 125,
		Theme = { BackgroundColor3 = token },
		Parent = progressTrack,
	})

	local dismissed = false
	local function dismiss()
		if dismissed then
			return
		end
		dismissed = true
		Animator.Tween(card, { Position = UDim2.fromOffset(42, 0), BackgroundTransparency = 1 }, "Exit")
		Animator.Tween(cardScale, { Scale = 0.92 }, "Exit")
		Animator.Tween(wrapper, { Size = UDim2.new(1, 0, 0, 0) }, "Exit", function()
			if wrapper and wrapper.Parent then
				wrapper:Destroy()
			end
		end)
	end

	closeBtn.MouseEnter:Connect(function()
		Icons.SetColor(closeIcon, ThemeManager.Get("Text"))
	end)
	closeBtn.MouseLeave:Connect(function()
		Icons.SetColor(closeIcon, ThemeManager.Get("TextMuted"))
	end)
	closeBtn.MouseButton1Click:Connect(dismiss)

	task.defer(function()
		if dismissed or not card.Parent then
			return
		end
		local measuredHeight = math.max(50, card.AbsoluteSize.Y)
		Animator.Tween(wrapper, { Size = UDim2.new(1, 0, 0, measuredHeight) }, "Smooth")
		Animator.Tween(card, { Position = UDim2.fromOffset(0, 0) }, "Spring")
		Animator.Tween(cardScale, { Scale = 1 }, "Spring")

		if duration > 0 then
			Animator.Tween(
				progressFill,
				{ Size = UDim2.new(0, 0, 1, 0) },
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
				dismiss
			)
		end
	end)

	return {
		Dismiss = dismiss,
	}
end

function Notification:Destroy()
	if self._container then
		self._container:Destroy()
	end
end

return Notification
