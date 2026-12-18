-- VesperUI :: Components/ColorPicker.lua
-- Midnight Slate Bento Color Studio matching Concept 4:
-- Top title + editable #HEX pill with live circular dot, full rounded 2D Saturation/Value canvas,
-- horizontal full-spectrum rainbow Hue slider bar, optional Alpha slider, and collapsible drawer.

local Services = require(script.Parent.Parent.Core.Services)
local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Signal = require(script.Parent.Parent.Core.Signal)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local UserInputService = Services.UserInputService

local ColorPicker = {}

export type ColorPickerOptions = {
	Title: string?,
	Description: string?,
	Default: Color3?,
	Transparency: number?,
	AllowAlpha: boolean?,
	Expanded: boolean?,
	Flag: string?,
	Tooltip: string?,
	FullWidth: boolean?,
	Column: ("Left" | "Right")?,
	Callback: ((Color3, number) -> ())?,
}

local function colorToHex(c: Color3): string
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function hexToColor(hex: string): Color3?
	local cleaned = string.gsub(hex, "^#", "")
	if #cleaned ~= 6 then
		return nil
	end
	local r = tonumber(string.sub(cleaned, 1, 2), 16)
	local g = tonumber(string.sub(cleaned, 3, 4), 16)
	local b = tonumber(string.sub(cleaned, 5, 6), 16)
	if r and g and b then
		return Color3.fromRGB(r, g, b)
	end
	return nil
end

function ColorPicker.Create(ctx: any, options: ColorPickerOptions)
	local titleText = options.Title or "Accent Color"
	local descText = options.Description or ""
	local allowAlpha = options.AllowAlpha == true
	local isOpen = if options.Expanded == nil then false else options.Expanded
	local callback = options.Callback
	local changedSignal = Signal.new()
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

	local initialColor = options.Default or ThemeManager.Get("Accent")
	local hue, sat, val = initialColor:ToHSV()
	local alphaVal = math.clamp(options.Transparency or 0, 0, 1)

	local collapsedHeight = 46
	local openHeight = if allowAlpha then 212 else 188

	local card = Creator.New("Frame", {
		Name = "ColorPicker_" .. titleText,
		Size = UDim2.new(1, 0, 0, if isOpen then openHeight else collapsedHeight),
		ClipsDescendants = true,
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Surface" },
		Parent = parentContainer,
	}, {
		Creator.Corner(8),
		Creator.Padding(10, 14, 10, 14),
	})

	local stroke = Creator.Stroke("Stroke", 1, 0)
	stroke.Parent = card

	local headerBtn = Creator.New("TextButton", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 8,
		Parent = card,
	})

	local titleLabel = Creator.New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, -106, 1, 0),
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
		Theme = { TextColor3 = "Text" },
		Parent = headerBtn,
	})

	local hexPill = Creator.New("Frame", {
		Name = "HexPill",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(96, 24),
		ZIndex = 9,
		Theme = { BackgroundColor3 = "Input" },
		Parent = headerBtn,
	}, {
		Creator.Corner(6),
		Creator.Stroke("Stroke", 1, 0),
		Creator.Padding(0, 7, 0, 8),
	})

	local hexInput = Creator.New("TextBox", {
		Name = "HexInput",
		Size = UDim2.new(1, -20, 1, 0),
		BackgroundTransparency = 1,
		Text = colorToHex(initialColor),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 10,
		Theme = { TextColor3 = "TextSecondary" },
		Parent = hexPill,
	})

	local swatchDot = Creator.New("Frame", {
		Name = "SwatchDot",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = initialColor,
		ZIndex = 10,
		Parent = hexPill,
	}, {
		Creator.PillCorner(),
		Creator.Stroke("Stroke", 1, 0.3),
	})

	-- Studio body (below header)
	local studio = Creator.New("Frame", {
		Name = "Studio",
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, 0, 0, openHeight - 66),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = card,
	})

	-- 2D Saturation / Value rounded gradient square
	local svBox = Creator.New("TextButton", {
		Name = "SVSquare",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 106),
		BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
		Text = "",
		ClipsDescendants = true,
		ZIndex = 8,
		Parent = studio,
	}, {
		Creator.Corner(12),
		Creator.Stroke("Stroke", 1, 0.2),
	})

	local whiteLayer = Creator.New("Frame", {
		Name = "WhiteOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		ZIndex = 9,
		Parent = svBox,
	}, {
		Creator.New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})

	Creator.New("Frame", {
		Name = "BlackOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		ZIndex = 10,
		Parent = whiteLayer,
	}, {
		Creator.New("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}),
	})

	local svCursor = Creator.New("Frame", {
		Name = "Cursor",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(sat, 1 - val),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 0.15,
		BackgroundColor3 = initialColor,
		ZIndex = 12,
		Parent = svBox,
	}, {
		Creator.PillCorner(),
		Creator.Stroke(Color3.fromRGB(255, 255, 255), 2, 0),
	})

	-- Horizontal full-spectrum rainbow Hue bar (matches Concept 4!)
	local hueBar = Creator.New("TextButton", {
		Name = "HueBar",
		Position = UDim2.fromOffset(0, 118),
		Size = UDim2.new(1, 0, 0, 10),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Text = "",
		ClipsDescendants = false,
		ZIndex = 8,
		Parent = studio,
	}, {
		Creator.PillCorner(),
		Creator.New("UIGradient", {
			Rotation = 0,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
				ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
			}),
		}),
	})

	local hueCursor = Creator.New("Frame", {
		Name = "HueCursor",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(hue, 0.5),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
		ZIndex = 11,
		Parent = hueBar,
	}, {
		Creator.PillCorner(),
		Creator.Stroke(Color3.fromRGB(255, 255, 255), 2.5, 0),
	})

	local alphaBar: TextButton? = nil
	local alphaCursor: Frame? = nil
	if allowAlpha then
		alphaBar = Creator.New("TextButton", {
			Name = "AlphaBar",
			Position = UDim2.fromOffset(0, 140),
			Size = UDim2.new(1, 0, 0, 10),
			BackgroundColor3 = initialColor,
			Text = "",
			ZIndex = 8,
			Parent = studio,
		}, {
			Creator.PillCorner(),
			Creator.Stroke("Stroke", 1, 0.25),
			Creator.New("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		})

		alphaCursor = Creator.New("Frame", {
			Name = "AlphaCursor",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(alphaVal, 0.5),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex = 11,
			Parent = alphaBar,
		}, {
			Creator.PillCorner(),
			Creator.Stroke("Shadow", 1.2, 0.8),
		})
	end

	local api = {
		Type = "ColorPicker",
		Instance = card,
		Title = titleText,
		Flag = options.Flag,
		Value = initialColor,
		Transparency = alphaVal,
		Changed = changedSignal,
	}

	local function renderColor(silent: boolean?)
		local color = Color3.fromHSV(hue, sat, val)
		api.Value = color
		api.Transparency = alphaVal

		local pureHue = Color3.fromHSV(hue, 1, 1)
		svBox.BackgroundColor3 = pureHue
		svCursor.Position = UDim2.fromScale(sat, 1 - val)
		svCursor.BackgroundColor3 = color
		hueCursor.Position = UDim2.fromScale(hue, 0.5)
		hueCursor.BackgroundColor3 = pureHue
		swatchDot.BackgroundColor3 = color
		swatchDot.BackgroundTransparency = if allowAlpha then alphaVal * 0.7 else 0

		local hex = colorToHex(color)
		if not hexInput:IsFocused() then
			hexInput.Text = hex
		end

		if allowAlpha then
			if alphaBar then
				alphaBar.BackgroundColor3 = color
			end
			if alphaCursor then
				alphaCursor.Position = UDim2.fromScale(alphaVal, 0.5)
			end
		end

		if not silent then
			changedSignal:Fire(color, alphaVal)
			if callback then
				task.spawn(callback, color, alphaVal)
			end
		end
	end

	renderColor(true)

	local dragMode: ("SV" | "Hue" | "Alpha")? = nil

	local function handleDrag(pos: Vector2)
		if dragMode == "SV" then
			local p = svBox.AbsolutePosition
			local s = svBox.AbsoluteSize
			sat = math.clamp((pos.X - p.X) / math.max(1, s.X), 0, 1)
			val = 1 - math.clamp((pos.Y - p.Y) / math.max(1, s.Y), 0, 1)
			renderColor(false)
		elseif dragMode == "Hue" then
			local p = hueBar.AbsolutePosition
			local s = hueBar.AbsoluteSize
			hue = math.clamp((pos.X - p.X) / math.max(1, s.X), 0, 0.999)
			renderColor(false)
		elseif dragMode == "Alpha" and alphaBar then
			local p = alphaBar.AbsolutePosition
			local s = alphaBar.AbsoluteSize
			alphaVal = math.clamp((pos.X - p.X) / math.max(1, s.X), 0, 1)
			renderColor(false)
		end
	end

	svBox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragMode = "SV"
			handleDrag(Vector2.new(input.Position.X, input.Position.Y))
		end
	end)

	hueBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragMode = "Hue"
			handleDrag(Vector2.new(input.Position.X, input.Position.Y))
		end
	end)

	if alphaBar then
		alphaBar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragMode = "Alpha"
				handleDrag(Vector2.new(input.Position.X, input.Position.Y))
			end
		end)
	end

	local moveConn = UserInputService.InputChanged:Connect(function(input)
		if dragMode and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			handleDrag(Vector2.new(input.Position.X, input.Position.Y))
		end
	end)

	local endConn = UserInputService.InputEnded:Connect(function(input)
		if dragMode and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragMode = nil
		end
	end)

	if ctx.Maid then
		ctx.Maid:GiveTask(moveConn)
		ctx.Maid:GiveTask(endConn)
	end

	hexInput.FocusLost:Connect(function()
		local parsed = hexToColor(hexInput.Text)
		if parsed then
			hue, sat, val = parsed:ToHSV()
			renderColor(false)
		else
			hexInput.Text = colorToHex(api.Value)
		end
	end)

	headerBtn.MouseButton1Click:Connect(function()
		isOpen = not isOpen
		Animator.Tween(card, { Size = UDim2.new(1, 0, 0, if isOpen then openHeight else collapsedHeight) }, "Smooth")
	end)

	card.MouseEnter:Connect(function()
		Animator.Tween(stroke, { Color = ThemeManager.Get("Accent"), Transparency = 0.6 }, "Snappy")
	end)
	card.MouseLeave:Connect(function()
		Animator.Tween(stroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.25 }, "Snappy")
	end)

	function api:SetValue(color: Color3, transparency: number?, silent: boolean?)
		hue, sat, val = color:ToHSV()
		if transparency ~= nil then
			alphaVal = math.clamp(transparency, 0, 1)
		end
		renderColor(silent)
	end

	function api:GetValue(): (Color3, number)
		return api.Value, alphaVal
	end

	function api:OnChanged(fn: (Color3, number) -> ())
		return changedSignal:Connect(fn)
	end

	function api:SetVisible(vis: boolean)
		card.Visible = vis
	end

	function api:Serialize()
		local c = api.Value
		return {
			R = math.floor(c.R * 255 + 0.5),
			G = math.floor(c.G * 255 + 0.5),
			B = math.floor(c.B * 255 + 0.5),
			A = alphaVal,
		}
	end

	function api:Deserialize(raw: any)
		if type(raw) == "table" and raw.R and raw.G and raw.B then
			api:SetValue(Color3.fromRGB(raw.R, raw.G, raw.B), raw.A or 0, false)
		elseif type(raw) == "string" then
			local c = hexToColor(raw)
			if c then
				api:SetValue(c, alphaVal, false)
			end
		end
	end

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

return ColorPicker
