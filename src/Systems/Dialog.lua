-- VesperUI :: Systems/Dialog.lua
-- Centered Midnight Slate modal dialog with dimmed backdrop, spring pop, and pill action buttons.

local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Dialog = {}
Dialog.__index = Dialog

export type DialogButton = {
	Title: string,
	Variant: ("Primary" | "Secondary" | "Danger")?,
	Callback: (() -> ())?,
}

export type DialogOptions = {
	Title: string?,
	Content: string?,
	Icon: string?,
	DismissOnBackdrop: boolean?,
	Buttons: { DialogButton }?,
}

function Dialog.Show(parent: Instance, options: DialogOptions)
	local titleText = options.Title or "Confirm Action"
	local contentText = options.Content or ""
	local buttons = options.Buttons or {
		{ Title = "Confirm", Variant = "Primary" },
	}
	local dismissOnBackdrop = if options.DismissOnBackdrop == nil then true else options.DismissOnBackdrop

	local overlay = Creator.New("TextButton", {
		Name = "VesperDialogOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 150,
		Theme = { BackgroundColor3 = "Backdrop" },
		Parent = parent,
	})

	local modal = Creator.New("Frame", {
		Name = "ModalCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 396, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.01,
		ZIndex = 152,
		Theme = {
			BackgroundColor3 = "Section",
		},
		Parent = overlay,
	}, {
		Creator.Corner(12),
		Creator.Stroke("StrokeStrong", 1, 0.1),
		Creator.Padding(20, 22, 20, 22),
		Creator.List(14),
	})

	Creator.AmbientShadow(modal, 12)

	local modalScale = Creator.New("UIScale", {
		Scale = 0.9,
		Parent = modal,
	})

	local header = Creator.New("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		ZIndex = 153,
		Parent = modal,
	})

	local titleOffsetX = 0
	if options.Icon then
		local badge = Creator.New("Frame", {
			Size = UDim2.fromOffset(30, 30),
			ZIndex = 154,
			Theme = { BackgroundColor3 = "AccentSoft" },
			Parent = header,
		}, {
			Creator.PillCorner(),
		})
		local ico = Icons.Create(options.Icon, 14, ThemeManager.Get("Accent"), 155)
		ico.AnchorPoint = Vector2.new(0.5, 0.5)
		ico.Position = UDim2.fromScale(0.5, 0.5)
		ico.Parent = badge
		titleOffsetX = 40
	end

	Creator.New("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(titleOffsetX, 0),
		Size = UDim2.new(1, -titleOffsetX - 30, 1, 0),
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 154,
		Theme = { TextColor3 = "Text" },
		Parent = header,
	})

	local closeBtn = Creator.New("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 155,
		Theme = { BackgroundColor3 = "Input" },
		Parent = header,
	}, {
		Creator.PillCorner(),
	})
	local closeIco = Icons.Create("close", 11, ThemeManager.Get("TextMuted"), 156)
	closeIco.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIco.Position = UDim2.fromScale(0.5, 0.5)
	closeIco.Parent = closeBtn

	if contentText ~= "" then
		Creator.New("TextLabel", {
			Name = "Content",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = contentText,
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			LineHeight = 1.3,
			ZIndex = 153,
			Theme = { TextColor3 = "TextSecondary" },
			Parent = modal,
		})
	end

	Creator.New("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 1),
		ZIndex = 153,
		Theme = { BackgroundColor3 = "Divider" },
		Parent = modal,
	})

	local actions = Creator.New("Frame", {
		Name = "Actions",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		ZIndex = 153,
		Parent = modal,
	}, {
		Creator.List(10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center),
	})

	local closed = false
	local function close()
		if closed then
			return
		end
		closed = true
		Animator.Tween(overlay, { BackgroundTransparency = 1 }, "Exit")
		Animator.Tween(modalScale, { Scale = 0.92 }, "Exit", function()
			if overlay and overlay.Parent then
				overlay:Destroy()
			end
		end)
	end

	closeBtn.MouseEnter:Connect(function()
		Animator.Tween(closeBtn, { BackgroundTransparency = 0 }, "Snappy")
		Icons.SetColor(closeIco, ThemeManager.Get("Text"))
	end)
	closeBtn.MouseLeave:Connect(function()
		Animator.Tween(closeBtn, { BackgroundTransparency = 1 }, "Snappy")
		Icons.SetColor(closeIco, ThemeManager.Get("TextMuted"))
	end)
	closeBtn.MouseButton1Click:Connect(close)

	if dismissOnBackdrop then
		overlay.MouseButton1Click:Connect(close)
	end

	for i, spec in ipairs(buttons) do
		local variant = spec.Variant or (if i == #buttons then "Primary" else "Secondary")
		local bgToken = "Input"
		local hoverToken = "SurfaceHover"
		local textToken = "Text"
		local strokeToken: string? = "Stroke"

		if variant == "Primary" then
			bgToken = "Accent"
			hoverToken = "AccentHover"
			textToken = "TextOnAccent"
			strokeToken = nil
		elseif variant == "Danger" then
			bgToken = "Danger"
			hoverToken = "Danger"
			textToken = "TextOnAccent"
			strokeToken = nil
		end

		local btn = Creator.New("TextButton", {
			Name = "Action_" .. tostring(i),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 96, 0, 34),
			Text = spec.Title or "OK",
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			ClipsDescendants = true,
			ZIndex = 154,
			Theme = {
				BackgroundColor3 = bgToken,
				TextColor3 = textToken,
			},
			Parent = actions,
		}, {
			Creator.Corner(8),
			Creator.Padding(0, 16, 0, 16),
		})

		if strokeToken then
			Creator.Stroke(strokeToken, 1, 0.15).Parent = btn
		end

		btn.MouseEnter:Connect(function()
			Animator.Tween(btn, { BackgroundColor3 = ThemeManager.Get(hoverToken) }, "Snappy")
		end)
		btn.MouseLeave:Connect(function()
			Animator.Tween(btn, { BackgroundColor3 = ThemeManager.Get(bgToken) }, "Snappy")
		end)
		btn.MouseButton1Click:Connect(function()
			Animator.PressBounce(btn, 0.95)
			close()
			if spec.Callback then
				task.spawn(spec.Callback)
			end
		end)
	end

	Animator.Tween(overlay, { BackgroundTransparency = 0.55 }, "Smooth")
	Animator.Tween(modalScale, { Scale = 1 }, "Spring")

	return {
		Close = close,
	}
end

return Dialog
