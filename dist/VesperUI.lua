--[[
    VesperUI v3.1.0 — Midnight Slate Bento Dashboard Roblox UI Library
    Built automatically from modular source (`src/`) via `scripts/build.py`.
    Supports Roblox Studio (LocalScript / ModuleScript) & standalone environments.
]]

local __VESPER_MODULES = {}
local __VESPER_CACHE = {}

local function __vesper_require(id)
	if __VESPER_CACHE[id] ~= nil then
		return __VESPER_CACHE[id]
	end
	local loader = __VESPER_MODULES[id]
	if not loader then
		error("[VesperUI] Missing internal module: " .. tostring(id))
	end
	local result = loader()
	__VESPER_CACHE[id] = result
	return result
end

-- === Module: Components/Button ===
__VESPER_MODULES["Components/Button"] = function()
	-- VesperUI :: Components/Button.lua
	-- Crisp Midnight Slate action button row supporting Default, Primary, Danger, and Ghost variants.

	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Icons = __vesper_require("Core/Icons")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Button = {}

	type ButtonOptions = {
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
end

-- === Module: Components/ColorPicker ===
__VESPER_MODULES["Components/ColorPicker"] = function()
	-- VesperUI :: Components/ColorPicker.lua
	-- Midnight Slate Bento Color Studio matching Concept 4:
	-- Top title + editable #HEX pill with live circular dot, full rounded 2D Saturation/Value canvas,
	-- horizontal full-spectrum rainbow Hue slider bar, optional Alpha slider, and collapsible drawer.

	local Services = __vesper_require("Core/Services")
	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Signal = __vesper_require("Core/Signal")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local UserInputService = Services.UserInputService

	local ColorPicker = {}

	type ColorPickerOptions = {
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
end

-- === Module: Components/Divider ===
__VESPER_MODULES["Components/Divider"] = function()
	-- VesperUI :: Components/Divider.lua
	-- Subtle 1px dark slate separator with optional centered uppercase label.

	local Creator = __vesper_require("Core/Creator")

	local Divider = {}

	function Divider.Create(ctx: any, labelText: string?)
		local hasLabel = labelText ~= nil and labelText ~= ""
		local parentContainer = if ctx.ResolveParent then ctx.ResolveParent({ FullWidth = true }) else ctx.Container

		local holder = Creator.New("Frame", {
			Name = "Divider",
			Size = UDim2.new(1, 0, 0, if hasLabel then 18 else 8),
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = parentContainer,
		})

		Creator.New("Frame", {
			Name = "Line",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 1),
			ZIndex = 6,
			Theme = { BackgroundColor3 = "Divider" },
			Parent = holder,
		})

		if hasLabel then
			Creator.New("TextLabel", {
				Name = "Label",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 16),
				Text = string.upper(labelText :: string),
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				ZIndex = 7,
				Theme = {
					BackgroundColor3 = "Canvas",
					TextColor3 = "TextMuted",
				},
				Parent = holder,
			}, {
				Creator.Padding(0, 8, 0, 8),
			})
		end

		return {
			Type = "Divider",
			Instance = holder,
		}
	end

	return Divider
end

-- === Module: Components/Dropdown ===
__VESPER_MODULES["Components/Dropdown"] = function()
	-- VesperUI :: Components/Dropdown.lua
	-- Midnight Slate Bento Dropdown with crisp select box, soft accent-highlighted active rows,
	-- pure-vector cobalt checkmarks, single/multi-select, live search, and Refresh().

	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Icons = __vesper_require("Core/Icons")
	local Signal = __vesper_require("Core/Signal")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Dropdown = {}

	type DropdownOptions = {
		Title: string?,
		Description: string?,
		Values: { string }?,
		Default: (string | { string })?,
		Multi: boolean?,
		AllowNull: boolean?,
		Searchable: boolean?,
		MaxVisible: number?,
		Opened: boolean?,
		Flag: string?,
		Tooltip: string?,
		FullWidth: boolean?,
		Column: ("Left" | "Right")?,
		Callback: ((any) -> ())?,
	}

	function Dropdown.Create(ctx: any, options: DropdownOptions)
		local titleText = options.Title or "Dropdown"
		local descText = options.Description or ""
		local items: { string } = table.clone(options.Values or {})
		local multi = options.Multi == true
		local allowNull = options.AllowNull == true
		local searchable = if options.Searchable ~= nil then options.Searchable else (#items >= 6)
		local maxVisible = options.MaxVisible or 4
		local callback = options.Callback
		local changedSignal = Signal.new()
		local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

		local selectedMap: { [string]: boolean } = {}
		local selectedSingle: string? = nil

		if multi then
			if type(options.Default) == "table" then
				for _, v in ipairs(options.Default :: { string }) do
					selectedMap[v] = true
				end
			elseif type(options.Default) == "string" then
				selectedMap[options.Default :: string] = true
			end
		else
			if type(options.Default) == "string" then
				selectedSingle = options.Default :: string
			elseif not allowNull and #items > 0 then
				selectedSingle = items[1]
			end
		end

		local hasDesc = descText ~= ""
		local baseHeight = if hasDesc then 86 else 72
		local isOpen = options.Opened == true

		local card = Creator.New("Frame", {
			Name = "Dropdown_" .. titleText,
			Size = UDim2.new(1, 0, 0, baseHeight),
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

		local titleLabel = Creator.New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Text = titleText,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
			Theme = { TextColor3 = "Text" },
			Parent = card,
		})

		local selectTopY = 23
		if hasDesc then
			Creator.New("TextLabel", {
				Name = "Description",
				Position = UDim2.fromOffset(0, 19),
				Size = UDim2.new(1, 0, 0, 14),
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
			selectTopY = 36
		end

		local selectBtn = Creator.New("TextButton", {
			Name = "SelectBox",
			Position = UDim2.fromOffset(0, selectTopY),
			Size = UDim2.new(1, 0, 0, 30),
			Text = "",
			ZIndex = 8,
			Theme = { BackgroundColor3 = "Input" },
			Parent = card,
		}, {
			Creator.Corner(6),
			Creator.Padding(0, 10, 0, 10),
		})

		local selectStroke = Creator.Stroke("Stroke", 1, 0)
		selectStroke.Parent = selectBtn

		local selectedLabel = Creator.New("TextLabel", {
			Name = "SelectedText",
			Size = UDim2.new(1, -20, 1, 0),
			BackgroundTransparency = 1,
			Text = "None",
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 9,
			Theme = { TextColor3 = "Text" },
			Parent = selectBtn,
		})

		local chevron = Icons.Create("chevron", 11, ThemeManager.Get("TextSecondary"), 9)
		chevron.AnchorPoint = Vector2.new(1, 0.5)
		chevron.Position = UDim2.new(1, 0, 0.5, 0)
		chevron.Parent = selectBtn

		-- Inline popover tray
		local trayTopY = selectTopY + 36
		local tray = Creator.New("Frame", {
			Name = "Tray",
			Position = UDim2.fromOffset(0, trayTopY),
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			ZIndex = 8,
			Parent = card,
		}, {
			Creator.List(6),
		})

		local searchBox: TextBox? = nil
		if searchable then
			local searchWrap = Creator.New("Frame", {
				Name = "SearchWrap",
				Size = UDim2.new(1, 0, 0, 30),
				ZIndex = 8,
				Theme = { BackgroundColor3 = "Input" },
				Parent = tray,
			}, {
				Creator.Corner(9),
				Creator.Stroke("Stroke", 1, 0.2),
				Creator.Padding(0, 10, 0, 10),
			})

			local searchIco = Icons.Create("search-vector", 11, ThemeManager.Get("TextMuted"), 9)
			searchIco.AnchorPoint = Vector2.new(0, 0.5)
			searchIco.Position = UDim2.new(0, 0, 0.5, 0)
			searchIco.Parent = searchWrap

			searchBox = Creator.New("TextBox", {
				Name = "SearchInput",
				Position = UDim2.fromOffset(18, 0),
				Size = UDim2.new(1, -18, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				PlaceholderText = "Filter options...",
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				ZIndex = 9,
				Theme = {
					TextColor3 = "Text",
					PlaceholderColor3 = "TextMuted",
				},
				Parent = searchWrap,
			})
		end

		local listScroll = Creator.New("ScrollingFrame", {
			Name = "OptionsScroll",
			Size = UDim2.new(1, 0, 0, 0),
			CanvasSize = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ScrollBarThickness = 3,
			BorderSizePixel = 0,
			ZIndex = 8,
			Theme = { ScrollBarImageColor3 = "Stroke" },
			Parent = tray,
		})

		local listLayout = Creator.List(4)
		listLayout.Parent = listScroll

		local optionRows: { { value: string, button: TextButton, check: GuiObject, label: TextLabel } } = {}

		local function getSummaryText(): string
			if multi then
				local picked = {}
				for _, item in ipairs(items) do
					if selectedMap[item] then
						table.insert(picked, item)
					end
				end
				if #picked == 0 then
					return "None"
				elseif #picked <= 2 then
					return table.concat(picked, ", ")
				else
					return picked[1] .. ", +" .. tostring(#picked - 1)
				end
			else
				return selectedSingle or "None"
			end
		end

		local function getCurrentValue(): any
			if multi then
				local list = {}
				for _, item in ipairs(items) do
					if selectedMap[item] then
						table.insert(list, item)
					end
				end
				return list
			else
				return selectedSingle
			end
		end

		local function updateSelectedLabel()
			local text = getSummaryText()
			selectedLabel.Text = text
			selectedLabel.TextColor3 = ThemeManager.Get(if text == "None" then "TextMuted" else "Text")
		end

		local function computeOpenHeight(): number
			local visibleCount = 0
			for _, row in ipairs(optionRows) do
				if row.button.Visible then
					visibleCount += 1
				end
			end
			local capped = math.min(math.max(1, visibleCount), maxVisible)
			local listH = capped * 32 + math.max(0, capped - 1) * 4
			listScroll.Size = UDim2.new(1, 0, 0, listH)
			listScroll.CanvasSize = UDim2.fromOffset(0, visibleCount * 32 + math.max(0, visibleCount - 1) * 4)

			local extra = (if searchable then 36 else 0) + listH + 8
			tray.Size = UDim2.new(1, 0, 0, extra)
			return baseHeight + extra + 4
		end

		local function refreshOptionVisuals()
			for _, row in ipairs(optionRows) do
				local active = if multi then (selectedMap[row.value] == true) else (selectedSingle == row.value)
				if active then
					Animator.Tween(row.button, { BackgroundColor3 = ThemeManager.Get("AccentSoft"), BackgroundTransparency = 0 }, "Snappy")
					Animator.Tween(row.label, { TextColor3 = ThemeManager.Get("Text") }, "Snappy")
					row.check.Visible = true
					Icons.SetColor(row.check, ThemeManager.Get("Accent"))
				else
					Animator.Tween(row.button, { BackgroundColor3 = ThemeManager.Get("Input"), BackgroundTransparency = 1 }, "Snappy")
					Animator.Tween(row.label, { TextColor3 = ThemeManager.Get("TextSecondary") }, "Snappy")
					row.check.Visible = false
				end
			end
			updateSelectedLabel()
		end

		local function setOpen(open: boolean, instant: boolean?)
			isOpen = open
			local preset = if instant then "Instant" else "Smooth"
			if open then
				local targetH = computeOpenHeight()
				Animator.Tween(card, { Size = UDim2.new(1, 0, 0, targetH) }, preset)
				Animator.Tween(chevron, { Rotation = 180 }, preset)
				Animator.Tween(selectStroke, { Color = ThemeManager.Get("Accent") }, "Snappy")
			else
				Animator.Tween(card, { Size = UDim2.new(1, 0, 0, baseHeight) }, preset)
				Animator.Tween(chevron, { Rotation = 0 }, preset)
				Animator.Tween(selectStroke, { Color = ThemeManager.Get("Stroke") }, "Snappy")
			end
		end

		local api = {
			Type = "Dropdown",
			Instance = card,
			Title = titleText,
			Flag = options.Flag,
			Value = getCurrentValue(),
			Changed = changedSignal,
		}

		local function fireChange()
			local val = getCurrentValue()
			api.Value = val
			changedSignal:Fire(val)
			if callback then
				task.spawn(callback, val)
			end
		end

		local function rebuildOptions()
			for _, child in ipairs(listScroll:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
			table.clear(optionRows)

			for idx, item in ipairs(items) do
				local optBtn = Creator.New("TextButton", {
					Name = "Opt_" .. tostring(idx),
					Size = UDim2.new(1, 0, 0, 32),
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = 9,
					Theme = { BackgroundColor3 = "Input" },
					Parent = listScroll,
				}, {
					Creator.Corner(9),
					Creator.Padding(0, 12, 0, 12),
				})

				local lbl = Creator.New("TextLabel", {
					Name = "Label",
					Size = UDim2.new(1, -22, 1, 0),
					BackgroundTransparency = 1,
					Text = item,
					Font = Enum.Font.GothamMedium,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 10,
					Theme = { TextColor3 = "TextSecondary" },
					Parent = optBtn,
				})

				-- Crisp cobalt vector checkmark on the right (matches Concept 4!)
				local check = Icons.Create("check-vector", 13, ThemeManager.Get("Accent"), 10)
				check.AnchorPoint = Vector2.new(1, 0.5)
				check.Position = UDim2.new(1, 0, 0.5, 0)
				check.Visible = false
				check.Parent = optBtn

				optBtn.MouseEnter:Connect(function()
					local active = if multi then (selectedMap[item] == true) else (selectedSingle == item)
					if not active then
						Animator.Tween(optBtn, { BackgroundTransparency = 0.2 }, "Snappy")
					end
				end)
				optBtn.MouseLeave:Connect(function()
					local active = if multi then (selectedMap[item] == true) else (selectedSingle == item)
					if not active then
						Animator.Tween(optBtn, { BackgroundTransparency = 1 }, "Snappy")
					end
				end)

				optBtn.MouseButton1Click:Connect(function()
					if multi then
						selectedMap[item] = not selectedMap[item]
						refreshOptionVisuals()
						fireChange()
					else
						if selectedSingle == item and allowNull then
							selectedSingle = nil
						else
							selectedSingle = item
						end
						refreshOptionVisuals()
						fireChange()
						setOpen(false)
					end
				end)

				table.insert(optionRows, {
					value = item,
					button = optBtn,
					check = check,
					label = lbl,
				})
			end

			refreshOptionVisuals()
			if isOpen then
				setOpen(true, true)
			end
		end

		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				local query = string.lower(searchBox.Text)
				for _, row in ipairs(optionRows) do
					row.button.Visible = (query == "" or string.find(string.lower(row.value), query, 1, true) ~= nil)
				end
				if isOpen then
					Animator.Tween(card, { Size = UDim2.new(1, 0, 0, computeOpenHeight()) }, "Snappy")
				end
			end)
		end

		selectBtn.MouseEnter:Connect(function()
			if not isOpen then
				Animator.Tween(selectStroke, { Color = ThemeManager.Get("Accent"), Transparency = 0.45 }, "Snappy")
			end
		end)
		selectBtn.MouseLeave:Connect(function()
			if not isOpen then
				Animator.Tween(selectStroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.1 }, "Snappy")
			end
		end)
		selectBtn.MouseButton1Click:Connect(function()
			setOpen(not isOpen)
		end)

		local themeConn = ThemeManager.OnChange(function()
			refreshOptionVisuals()
		end)
		if ctx.Maid then
			ctx.Maid:GiveTask(themeConn)
		end

		rebuildOptions()

		function api:SetValue(val: any, silent: boolean?)
			if multi then
				table.clear(selectedMap)
				if type(val) == "table" then
					for _, v in ipairs(val) do
						selectedMap[tostring(v)] = true
					end
				end
			else
				selectedSingle = if val == nil then nil else tostring(val)
			end
			api.Value = getCurrentValue()
			refreshOptionVisuals()
			if not silent then
				fireChange()
			end
		end

		function api:GetValue(): any
			return getCurrentValue()
		end

		function api:Refresh(newValues: { string }, clearSelection: boolean?)
			items = table.clone(newValues or {})
			if clearSelection then
				table.clear(selectedMap)
				selectedSingle = if not multi and not allowNull and #items > 0 then items[1] else nil
			end
			rebuildOptions()
		end

		function api:OnChanged(fn: (any) -> ())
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
			return getCurrentValue()
		end

		function api:Deserialize(raw: any)
			api:SetValue(raw, false)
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

	return Dropdown
end

-- === Module: Components/Input ===
__VESPER_MODULES["Components/Input"] = function()
	-- VesperUI :: Components/Input.lua
	-- Midnight Slate Bento text input card with crisp rounded input box, cobalt focus glow, and numeric filter.

	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Signal = __vesper_require("Core/Signal")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Input = {}

	type InputOptions = {
		Title: string?,
		Description: string?,
		Default: string?,
		Placeholder: string?,
		Numeric: boolean?,
		Finished: boolean?,
		Flag: string?,
		Tooltip: string?,
		FullWidth: boolean?,
		Column: ("Left" | "Right")?,
		Callback: ((string) -> ())?,
	}

	function Input.Create(ctx: any, options: InputOptions)
		local titleText = options.Title or "Input"
		local descText = options.Description or ""
		local value = options.Default or ""
		local placeholder = options.Placeholder or "Type here..."
		local numeric = options.Numeric == true
		local onlyOnFinished = options.Finished == true
		local callback = options.Callback
		local changedSignal = Signal.new()
		local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

		local hasDesc = descText ~= ""

		local card = Creator.New("Frame", {
			Name = "Input_" .. titleText,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 6,
			Theme = { BackgroundColor3 = "Surface" },
			Parent = parentContainer,
		}, {
			Creator.Corner(8),
			Creator.Padding(10, 14, 10, 14),
			Creator.List(5),
		})

		local stroke = Creator.Stroke("Stroke", 1, 0)
		stroke.Parent = card

		local titleLabel = Creator.New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, 0, 0, 17),
			BackgroundTransparency = 1,
			Text = titleText,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
			Theme = { TextColor3 = "Text" },
			Parent = card,
		})

		if hasDesc then
			Creator.New("TextLabel", {
				Name = "Description",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = descText,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7,
				Theme = { TextColor3 = "TextMuted" },
				Parent = card,
			})
		end

		local inputWrap = Creator.New("Frame", {
			Name = "InputBoxWrap",
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 8,
			Theme = { BackgroundColor3 = "Input" },
			Parent = card,
		}, {
			Creator.Corner(6),
			Creator.Padding(0, 10, 0, 10),
		})

		local boxStroke = Creator.Stroke("Stroke", 1, 0)
		boxStroke.Parent = inputWrap

		local textBox = Creator.New("TextBox", {
			Name = "TextBox",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = value,
			PlaceholderText = placeholder,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			ZIndex = 9,
			Theme = {
				TextColor3 = "Text",
				PlaceholderColor3 = "TextMuted",
			},
			Parent = inputWrap,
		})

		local api = {
			Type = "Input",
			Instance = card,
			Title = titleText,
			Flag = options.Flag,
			Value = value,
			Changed = changedSignal,
		}

		local function sanitize(raw: string): string
			if not numeric then
				return raw
			end
			return string.gsub(raw, "[^%d%.%-]", "")
		end

		local function commit(newVal: string, silent: boolean?)
			local clean = sanitize(newVal)
			value = clean
			api.Value = clean
			if textBox.Text ~= clean then
				textBox.Text = clean
			end
			if not silent then
				changedSignal:Fire(clean)
				if callback then
					task.spawn(callback, clean)
				end
			end
		end

		textBox.Focused:Connect(function()
			Animator.Tween(boxStroke, { Color = ThemeManager.Get("Accent"), Transparency = 0 }, "Snappy")
			Animator.Tween(stroke, { Color = ThemeManager.Get("Accent"), Transparency = 0.55 }, "Snappy")
		end)

		textBox.FocusLost:Connect(function()
			Animator.Tween(boxStroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.15 }, "Snappy")
			Animator.Tween(stroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.25 }, "Snappy")
			commit(textBox.Text, false)
		end)

		textBox:GetPropertyChangedSignal("Text"):Connect(function()
			if numeric then
				local clean = sanitize(textBox.Text)
				if clean ~= textBox.Text then
					textBox.Text = clean
					return
				end
			end
			if not onlyOnFinished then
				value = textBox.Text
				api.Value = value
				changedSignal:Fire(value)
				if callback then
					task.spawn(callback, value)
				end
			end
		end)

		function api:SetValue(newVal: string, silent: boolean?)
			commit(tostring(newVal or ""), silent)
		end

		function api:GetValue(): string
			return value
		end

		function api:OnChanged(fn: (string) -> ())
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
			if type(raw) == "string" or type(raw) == "number" then
				api:SetValue(tostring(raw), false)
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

	return Input
end

-- === Module: Components/Keybind ===
__VESPER_MODULES["Components/Keybind"] = function()
	-- VesperUI :: Components/Keybind.lua
	-- Midnight Slate Bento Keybind card with interactive frosted keycap pill & Toggle / Hold / Always modes.

	local Services = __vesper_require("Core/Services")
	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Signal = __vesper_require("Core/Signal")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local UserInputService = Services.UserInputService

	local Keybind = {}

	type KeybindOptions = {
		Title: string?,
		Description: string?,
		Default: (Enum.KeyCode | string)?,
		Mode: ("Toggle" | "Hold" | "Always")?,
		Flag: string?,
		Tooltip: string?,
		FullWidth: boolean?,
		Column: ("Left" | "Right")?,
		Callback: ((boolean) -> ())?,
		ChangedCallback: ((Enum.KeyCode?) -> ())?,
	}

	local SHORT_NAMES: { [string]: string } = {
		RightControl = "RCtrl",
		LeftControl = "LCtrl",
		RightShift = "RShift",
		LeftShift = "LShift",
		RightAlt = "RAlt",
		LeftAlt = "LAlt",
		Return = "Enter",
		Backspace = "Bksp",
		Escape = "Esc",
		Space = "Space",
	}

	local function resolveKeyCode(raw: (Enum.KeyCode | string)?): Enum.KeyCode?
		if typeof(raw) == "EnumItem" and raw.EnumType == Enum.KeyCode then
			return raw :: Enum.KeyCode
		elseif type(raw) == "string" and raw ~= "" and raw ~= "None" then
			local ok, kc = pcall(function()
				return (Enum.KeyCode :: any)[raw]
			end)
			if ok and kc then
				return kc
			end
		end
		return nil
	end

	local function formatKey(kc: Enum.KeyCode?): string
		if not kc or kc == Enum.KeyCode.Unknown then
			return "None"
		end
		return SHORT_NAMES[kc.Name] or kc.Name
	end

	function Keybind.Create(ctx: any, options: KeybindOptions)
		local titleText = options.Title or "Keybind"
		local descText = options.Description or ""
		local mode = options.Mode or "Toggle"
		local key: Enum.KeyCode? = resolveKeyCode(options.Default)
		local activeState = mode == "Always"
		local listening = false
		local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

		local callback = options.Callback
		local changedCallback = options.ChangedCallback
		local changedSignal = Signal.new()

		local hasDesc = descText ~= ""

		local card = Creator.New("Frame", {
			Name = "Keybind_" .. titleText,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 6,
			Theme = { BackgroundColor3 = "Surface" },
			Parent = parentContainer,
		}, {
			Creator.Corner(8),
			Creator.Padding(11, 14, 11, 14),
		})

		local stroke = Creator.Stroke("Stroke", 1, 0)
		stroke.Parent = card

		local textWrap = Creator.New("Frame", {
			Name = "TextWrap",
			Size = UDim2.new(1, -80, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 7,
			Parent = card,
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
			Theme = { TextColor3 = "Text" },
			Parent = textWrap,
		})

		if hasDesc then
			Creator.New("TextLabel", {
				Name = "Description",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = descText,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7,
				Theme = { TextColor3 = "TextMuted" },
				Parent = textWrap,
			})
		end

		local bindBtn = Creator.New("TextButton", {
			Name = "BindPill",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(52, 24),
			Text = formatKey(key),
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			ZIndex = 8,
			Theme = {
				BackgroundColor3 = "Input",
				TextColor3 = "Text",
			},
			Parent = card,
		}, {
			Creator.Corner(6),
			Creator.Padding(0, 10, 0, 10),
		})

		local pillStroke = Creator.Stroke("StrokeStrong", 1, 0.1)
		pillStroke.Parent = bindBtn

		local function renderPill()
			if listening then
				bindBtn.Text = "..."
				Animator.Tween(bindBtn, {
					BackgroundColor3 = ThemeManager.Get("AccentSoft"),
					TextColor3 = ThemeManager.Get("Accent"),
				}, "Snappy")
				Animator.Tween(pillStroke, { Color = ThemeManager.Get("Accent") }, "Snappy")
			else
				bindBtn.Text = formatKey(key)
				Animator.Tween(bindBtn, {
					BackgroundColor3 = ThemeManager.Get("Input"),
					TextColor3 = ThemeManager.Get(if key then "Text" else "TextMuted"),
				}, "Snappy")
				Animator.Tween(pillStroke, { Color = ThemeManager.Get("Stroke") }, "Snappy")
			end
		end

		renderPill()

		local api = {
			Type = "Keybind",
			Instance = card,
			Title = titleText,
			Flag = options.Flag,
			Value = key,
			Mode = mode,
			Changed = changedSignal,
		}

		function api:SetValue(newKey: (Enum.KeyCode | string)?, silent: boolean?)
			key = resolveKeyCode(newKey)
			api.Value = key
			listening = false
			renderPill()
			if not silent then
				changedSignal:Fire(key)
				if changedCallback then
					task.spawn(changedCallback, key)
				end
			end
		end

		function api:GetValue(): Enum.KeyCode?
			return key
		end

		function api:GetState(): boolean
			if mode == "Always" then
				return true
			end
			return activeState
		end

		function api:OnChanged(fn: (Enum.KeyCode?) -> ())
			return changedSignal:Connect(fn)
		end

		function api:SetVisible(vis: boolean)
			card.Visible = vis
		end

		function api:Serialize()
			return if key then key.Name else "None"
		end

		function api:Deserialize(raw: any)
			api:SetValue(raw, false)
		end

		bindBtn.MouseButton1Click:Connect(function()
			listening = true
			Animator.PressBounce(bindBtn, 0.93)
			renderPill()
		end)

		local beganConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if listening then
				if input.UserInputType == Enum.UserInputType.Keyboard then
					if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
						api:SetValue(nil, false)
					elseif input.KeyCode ~= Enum.KeyCode.Unknown then
						api:SetValue(input.KeyCode, false)
					end
				end
				return
			end

			if gameProcessed or not key then
				return
			end

			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == key then
				if mode == "Toggle" then
					activeState = not activeState
					if callback then
						task.spawn(callback, activeState)
					end
				elseif mode == "Hold" then
					activeState = true
					if callback then
						task.spawn(callback, true)
					end
				elseif mode == "Always" then
					if callback then
						task.spawn(callback, true)
					end
				end
			end
		end)

		local endedConn = UserInputService.InputEnded:Connect(function(input)
			if listening or not key then
				return
			end
			if mode == "Hold" and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == key then
				activeState = false
				if callback then
					task.spawn(callback, false)
				end
			end
		end)

		if ctx.Maid then
			ctx.Maid:GiveTask(beganConn)
			ctx.Maid:GiveTask(endedConn)
		end

		card.MouseEnter:Connect(function()
			Animator.Tween(stroke, { Color = ThemeManager.Get("Accent"), Transparency = 0.6 }, "Snappy")
		end)
		card.MouseLeave:Connect(function()
			Animator.Tween(stroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.25 }, "Snappy")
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

	return Keybind
end

-- === Module: Components/Label ===
__VESPER_MODULES["Components/Label"] = function()
	-- VesperUI :: Components/Label.lua
	-- Lightweight frameless live status caption (e.g. "Auto claim is off", "Peppermints: 350") matching reference.

	local Creator = __vesper_require("Core/Creator")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Label = {}

	type LabelOptions = {
		Text: string?,
		Title: string?,
		Name: string?,
		Color: (Color3 | string)?,
		FullWidth: boolean?,
		Column: ("Left" | "Right")?,
	}

	function Label.Create(ctx: any, optionsOrText: (LabelOptions | string)?)
		local options: LabelOptions = if type(optionsOrText) == "string"
			then { Text = optionsOrText }
			else (optionsOrText or {})

		local textVal = options.Text or options.Title or options.Name or ""
		local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

		local colorOpt = options.Color
		local labelProps: { [string]: any } = {
			Name = "StatusLabel",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = textVal,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextWrapped = true,
			RichText = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 7,
			Parent = parentContainer,
		}

		if typeof(colorOpt) == "Color3" then
			labelProps.TextColor3 = colorOpt
		else
			labelProps.Theme = { TextColor3 = (colorOpt :: string?) or "TextMuted" }
		end

		local lbl = Creator.New("TextLabel", labelProps, {
			Creator.Padding(1, 2, 1, 2),
		})

		local api = {
			Type = "Label",
			Instance = lbl,
			Text = textVal,
		}

		function api:SetText(newText: string)
			api.Text = newText
			lbl.Text = newText
		end

		function api:Set(newText: string)
			api:SetText(newText)
		end

		function api:SetColor(colorOrToken: Color3 | string)
			if typeof(colorOrToken) == "Color3" then
				ThemeManager.Unbind(lbl, "TextColor3")
				lbl.TextColor3 = colorOrToken
			else
				ThemeManager.Bind(lbl, "TextColor3", colorOrToken)
			end
		end

		function api:SetVisible(vis: boolean)
			lbl.Visible = vis
		end

		if ctx.RegisterSearchable then
			ctx.RegisterSearchable(lbl, textVal)
		end

		return api
	end

	return Label
end

-- === Module: Components/Paragraph ===
__VESPER_MODULES["Components/Paragraph"] = function()
	-- VesperUI :: Components/Paragraph.lua
	-- Crisp Midnight Slate informational card with optional icon & badge.

	local Creator = __vesper_require("Core/Creator")
	local Icons = __vesper_require("Core/Icons")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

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
end

-- === Module: Components/Section ===
__VESPER_MODULES["Components/Section"] = function()
	-- VesperUI :: Components/Section.lua
	-- Bordered Bento Section Card matching reference (e.g. "Advent Calendar", "Gift Rod", "Fischmas").
	-- Lives inside the Tab's 2-column Bento grid and holds a clean vertical stack of controls & status labels.

	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Icons = __vesper_require("Core/Icons")
	local Normalize = __vesper_require("Core/Normalize")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Label = __vesper_require("Components/Label")
	local Paragraph = __vesper_require("Components/Paragraph")
	local Divider = __vesper_require("Components/Divider")
	local Button = __vesper_require("Components/Button")
	local Toggle = __vesper_require("Components/Toggle")
	local Slider = __vesper_require("Components/Slider")
	local Dropdown = __vesper_require("Components/Dropdown")
	local Input = __vesper_require("Components/Input")
	local Keybind = __vesper_require("Components/Keybind")
	local ColorPicker = __vesper_require("Components/ColorPicker")

	local Section = {}
	Section.__index = Section

	type SectionOptions = {
		Title: string?,
		Name: string?,
		Icon: string?,
		Collapsible: boolean?,
		Opened: boolean?,
		FullWidth: boolean?,
		Column: ("Left" | "Right")?,
	}

	function Section.Create(parentCtx: any, optionsOrTitle: (SectionOptions | string)?)
		local rawOpts: any = if type(optionsOrTitle) == "table" then optionsOrTitle else {}
		local options = Normalize.Section(optionsOrTitle)
		local titleText = options.Title or "Section"
		local collapsible = options.Collapsible == true
		local opened = if options.Opened == nil then true else options.Opened

		local self = setmetatable({}, Section)
		self.Title = titleText
		self._opened = opened

		-- Place this Section card into the Tab's 2-column Bento grid (respecting Column / FullWidth)
		local hostContainer = if parentCtx.ResolveParent
			then parentCtx.ResolveParent({
				FullWidth = rawOpts.FullWidth,
				Column = rawOpts.Column,
			})
			else parentCtx.Container

		local card = Creator.New("Frame", {
			Name = "Section_" .. titleText,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 5,
			Theme = { BackgroundColor3 = "Section" },
			Parent = hostContainer,
		}, {
			Creator.Corner(12),
			Creator.Stroke("Stroke", 1, 0),
			Creator.Padding(15, 16, 15, 16),
			Creator.List(12),
		})

		-- Section Card Header: crisp 16px icon + Bold 15px white title
		local headerBtn = Creator.New("TextButton", {
			Name = "SectionHeader",
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Text = "",
			Active = collapsible,
			ZIndex = 6,
			Parent = card,
		})

		local titleOffset = 0
		if options.Icon then
			local ico = Icons.Create(options.Icon, 16, ThemeManager.Get("TextSecondary"), 7)
			ico.AnchorPoint = Vector2.new(0, 0.5)
			ico.Position = UDim2.new(0, 0, 0.5, 0)
			ico.Parent = headerBtn
			titleOffset = 24
		end

		local headerTitle = Creator.New("TextLabel", {
			Name = "Title",
			Position = UDim2.fromOffset(titleOffset, 0),
			Size = UDim2.new(1, -titleOffset - (if collapsible then 22 else 0), 1, 0),
			BackgroundTransparency = 1,
			Text = titleText,
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
			Theme = { TextColor3 = "Text" },
			Parent = headerBtn,
		})

		local chevron: GuiObject? = nil
		if collapsible then
			chevron = Icons.Create("chevron", 11, ThemeManager.Get("TextMuted"), 7)
			chevron.AnchorPoint = Vector2.new(1, 0.5)
			chevron.Position = UDim2.new(1, 0, 0.5, 0)
			chevron.Rotation = if opened then 0 else -90
			chevron.Parent = headerBtn
		end

		local contentClip = Creator.New("Frame", {
			Name = "ContentClip",
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 5,
			Parent = card,
		})

		local contentList = Creator.New("Frame", {
			Name = "Content",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = contentClip,
		}, {
			Creator.Padding(1, 1, 2, 1),
		})

		local layout = Creator.List(10)
		layout.Parent = contentList

		local function syncHeight(instant: boolean?)
			local targetH = if self._opened then (layout.AbsoluteContentSize.Y + 4) else 0
			if instant then
				contentClip.Size = UDim2.new(1, 0, 0, targetH)
			else
				Animator.Tween(contentClip, { Size = UDim2.new(1, 0, 0, targetH) }, "Smooth")
			end
		end

		layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			if self._opened then
				contentClip.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y + 4)
			end
		end)

		if collapsible then
			headerBtn.MouseEnter:Connect(function()
				Animator.Tween(headerTitle, { TextColor3 = ThemeManager.Get("Accent") }, "Snappy")
			end)
			headerBtn.MouseLeave:Connect(function()
				Animator.Tween(headerTitle, { TextColor3 = ThemeManager.Get("Text") }, "Snappy")
			end)
			headerBtn.MouseButton1Click:Connect(function()
				self:SetOpened(not self._opened)
			end)
		end

		self.Instance = card
		self._contentClip = contentClip
		self._chevron = chevron
		self._syncHeight = syncHeight

		-- Inside a Section card, items always stack cleanly in 1 column
		self._ctx = {
			Container = contentList,
			Maid = parentCtx.Maid,
			Tooltip = parentCtx.Tooltip,
			RegisterFlag = parentCtx.RegisterFlag,
			RegisterSearchable = parentCtx.RegisterSearchable,
		}

		task.defer(function()
			syncHeight(true)
		end)

		return self
	end

	function Section:SetOpened(state: boolean)
		self._opened = state == true
		self._syncHeight(false)
		if self._chevron then
			Animator.Tween(self._chevron, { Rotation = if self._opened then 0 else -90 }, "Smooth")
		end
	end

	function Section:SetVisible(vis: boolean)
		self.Instance.Visible = vis
	end

	function Section:AddLabel(optionsOrText)
		return Label.Create(self._ctx, optionsOrText)
	end

	function Section:AddParagraph(options)
		return Paragraph.Create(self._ctx, Normalize.Paragraph(options))
	end

	function Section:AddDivider(label: string?)
		return Divider.Create(self._ctx, label)
	end

	function Section:AddButton(options)
		return Button.Create(self._ctx, Normalize.Button(options))
	end

	function Section:AddToggle(options)
		return Toggle.Create(self._ctx, Normalize.Toggle(options))
	end

	function Section:AddSlider(options)
		return Slider.Create(self._ctx, Normalize.Slider(options))
	end

	function Section:AddDropdown(options)
		return Dropdown.Create(self._ctx, Normalize.Dropdown(options))
	end

	function Section:AddInput(options)
		return Input.Create(self._ctx, Normalize.Input(options))
	end

	function Section:AddKeybind(options)
		return Keybind.Create(self._ctx, Normalize.Keybind(options))
	end

	function Section:AddColorPicker(options)
		return ColorPicker.Create(self._ctx, Normalize.ColorPicker(options))
	end

	-- Luna / Rayfield friendly Create* aliases
	Section.CreateLabel = Section.AddLabel
	Section.CreateParagraph = Section.AddParagraph
	Section.CreateDivider = Section.AddDivider
	Section.CreateButton = Section.AddButton
	Section.CreateToggle = Section.AddToggle
	Section.CreateSlider = Section.AddSlider
	Section.CreateDropdown = Section.AddDropdown
	Section.CreateInput = Section.AddInput
	Section.CreateKeybind = Section.AddKeybind
	Section.CreateBind = Section.AddKeybind
	Section.CreateColorPicker = Section.AddColorPicker

	return Section
end

-- === Module: Components/Slider ===
__VESPER_MODULES["Components/Slider"] = function()
	-- VesperUI :: Components/Slider.lua
	-- Crisp Midnight Slate slider row with editable value pill, inset thumb, and mouse+touch dragging.

	local Services = __vesper_require("Core/Services")
	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Signal = __vesper_require("Core/Signal")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local UserInputService = Services.UserInputService

	local Slider = {}

	type SliderOptions = {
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
end

-- === Module: Components/Tab ===
__VESPER_MODULES["Components/Tab"] = function()
	-- VesperUI :: Components/Tab.lua
	-- Clean left sidebar tab item (with icon + label + icon-only collapse support) + 2-column Bento canvas.

	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Icons = __vesper_require("Core/Icons")
	local Normalize = __vesper_require("Core/Normalize")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Section = __vesper_require("Components/Section")
	local Label = __vesper_require("Components/Label")
	local Paragraph = __vesper_require("Components/Paragraph")
	local Divider = __vesper_require("Components/Divider")
	local Button = __vesper_require("Components/Button")
	local Toggle = __vesper_require("Components/Toggle")
	local Slider = __vesper_require("Components/Slider")
	local Dropdown = __vesper_require("Components/Dropdown")
	local Input = __vesper_require("Components/Input")
	local Keybind = __vesper_require("Components/Keybind")
	local ColorPicker = __vesper_require("Components/ColorPicker")

	local Tab = {}
	Tab.__index = Tab

	type TabOptions = {
		Title: string?,
		Name: string?,
		Icon: string?,
		Columns: number?,
	}

	local function createBentoGrid(parent: Instance)
		local row = Creator.New("Frame", {
			Name = "BentoGroup",
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = parent,
		})

		local leftCol = Creator.New("Frame", {
			Name = "LeftColumn",
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.new(0.5, -7, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = row,
		})
		local leftLayout = Creator.List(14)
		leftLayout.Parent = leftCol

		local rightCol = Creator.New("Frame", {
			Name = "RightColumn",
			Position = UDim2.new(0.5, 7, 0, 0),
			Size = UDim2.new(0.5, -7, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = row,
		})
		local rightLayout = Creator.List(14)
		rightLayout.Parent = rightCol

		local function syncRowHeight()
			local h = math.max(leftLayout.AbsoluteContentSize.Y, rightLayout.AbsoluteContentSize.Y)
			row.Size = UDim2.new(1, 0, 0, h)
		end

		leftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncRowHeight)
		rightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncRowHeight)

		return {
			Row = row,
			Left = leftCol,
			Right = rightCol,
			LeftCount = 0,
			RightCount = 0,
		}
	end

	function Tab.Create(window: any, optionsOrTitle: (TabOptions | string)?)
		local options = Normalize.Tab(optionsOrTitle)
		local titleText = options.Title or "Tab"
		local columns = options.Columns or 2

		local self = setmetatable({}, Tab)
		self.Title = titleText
		self.Window = window
		self._active = false
		self._searchItems = {}

		-- Clean sidebar navigation row (matches reference: 34px tall, icon + crisp label, subtle rounded pill)
		local navBtn = Creator.New("TextButton", {
			Name = "TabBtn_" .. titleText,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			Text = "",
			ClipsDescendants = true,
			ZIndex = 7,
			Theme = { BackgroundColor3 = "AccentSoft" },
			Parent = window._tabList,
		}, {
			Creator.Corner(7),
			Creator.Padding(0, 10, 0, 11),
		})

		local navIcon = Icons.Create(options.Icon or "grid", 15, ThemeManager.Get("TextSecondary"), 8)
		navIcon.AnchorPoint = Vector2.new(0, 0.5)
		navIcon.Position = UDim2.new(0, 0, 0.5, 0)
		navIcon.Parent = navBtn

		local navLabel = Creator.New("TextLabel", {
			Name = "Title",
			Position = UDim2.fromOffset(24, 0),
			Size = UDim2.new(1, -24, 1, 0),
			BackgroundTransparency = 1,
			Text = titleText,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 8,
			Theme = { TextColor3 = "TextSecondary" },
			Parent = navBtn,
		})

		window._tooltip:Attach(navBtn, titleText)

		-- Scrollable 2-Column Bento page
		local page = Creator.New("ScrollingFrame", {
			Name = "Page_" .. titleText,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			CanvasSize = UDim2.fromOffset(0, 0),
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Visible = false,
			BorderSizePixel = 0,
			ZIndex = 5,
			Theme = { ScrollBarImageColor3 = "StrokeStrong" },
			Parent = window._pageHost,
		}, {
			Creator.Padding(16, 18, 22, 18),
		})

		local pageLayout = Creator.List(14)
		pageLayout.Parent = page

		pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			page.CanvasSize = UDim2.fromOffset(0, pageLayout.AbsoluteContentSize.Y + 40)
		end)

		navBtn.MouseEnter:Connect(function()
			if not self._active then
				Animator.Tween(navBtn, { BackgroundColor3 = ThemeManager.Get("SurfaceHover"), BackgroundTransparency = 0.25 }, "Snappy")
				Animator.Tween(navLabel, { TextColor3 = ThemeManager.Get("Text") }, "Snappy")
				Icons.SetColor(navIcon, ThemeManager.Get("Text"))
			end
		end)

		navBtn.MouseLeave:Connect(function()
			if not self._active then
				Animator.Tween(navBtn, { BackgroundTransparency = 1 }, "Snappy")
				Animator.Tween(navLabel, { TextColor3 = ThemeManager.Get("TextSecondary") }, "Snappy")
				Icons.SetColor(navIcon, ThemeManager.Get("TextSecondary"))
			end
		end)

		navBtn.MouseButton1Click:Connect(function()
			window:SelectTab(self)
		end)

		window._maid:GiveTask(ThemeManager.OnChange(function()
			self:_renderActive(true)
		end))

		-- Adaptive 2-column Bento resolver (places Section cards & standalone items cleanly into Left/Right columns)
		local activeGroup: any = nil
		local function resolveParent(itemOpts: { FullWidth: boolean?, Column: ("Left" | "Right")? }?): Instance
			if columns <= 1 or (itemOpts and itemOpts.FullWidth) then
				activeGroup = nil
				return page
			end
			if not activeGroup then
				activeGroup = createBentoGrid(page)
			end
			local col = if itemOpts then itemOpts.Column else nil
			if col == "Left" then
				activeGroup.LeftCount += 1
				return activeGroup.Left
			elseif col == "Right" then
				activeGroup.RightCount += 1
				return activeGroup.Right
			else
				if activeGroup.LeftCount <= activeGroup.RightCount then
					activeGroup.LeftCount += 1
					return activeGroup.Left
				else
					activeGroup.RightCount += 1
					return activeGroup.Right
				end
			end
		end

		self._navBtn = navBtn
		self._navIcon = navIcon
		self._navLabel = navLabel
		self._page = page

		self._ctx = {
			Container = page,
			ResolveParent = resolveParent,
			Maid = window._maid,
			Tooltip = window._tooltip,
			RegisterFlag = function(flag: string, control: any)
				window:RegisterFlag(flag, control)
			end,
			RegisterSearchable = function(inst: GuiObject, keywords: string)
				table.insert(self._searchItems, {
					Instance = inst,
					Keywords = string.lower(keywords),
				})
			end,
		}

		return self
	end

	function Tab:_setCollapsed(collapsed: boolean)
		self._navLabel.Visible = not collapsed
	end

	function Tab:_renderActive(instant: boolean?)
		local preset = if instant then "Instant" else "Snappy"
		if self._active then
			Animator.Tween(self._navBtn, {
				BackgroundColor3 = ThemeManager.Get("AccentSoft"),
				BackgroundTransparency = 0,
			}, preset)
			Animator.Tween(self._navLabel, { TextColor3 = ThemeManager.Get("Text") }, preset)
			Icons.SetColor(self._navIcon, ThemeManager.Get("Text"))
		else
			Animator.Tween(self._navBtn, {
				BackgroundColor3 = ThemeManager.Get("SurfaceHover"),
				BackgroundTransparency = 1,
			}, preset)
			Animator.Tween(self._navLabel, { TextColor3 = ThemeManager.Get("TextSecondary") }, preset)
			Icons.SetColor(self._navIcon, ThemeManager.Get("TextSecondary"))
		end
	end

	function Tab:_setActive(active: boolean)
		self._active = active
		self:_renderActive(false)
		if active then
			self._page.Visible = true
			self._page.Position = UDim2.fromOffset(0, 8)
			Animator.Tween(self._page, { Position = UDim2.fromOffset(0, 0) }, "Smooth")
		else
			self._page.Visible = false
		end
	end

	function Tab:ApplySearch(query: string)
		local q = string.lower(query)
		for _, entry in ipairs(self._searchItems) do
			if entry.Instance and entry.Instance.Parent then
				entry.Instance.Visible = (q == "" or string.find(entry.Keywords, q, 1, true) ~= nil)
			end
		end
	end

	function Tab:AddSection(optionsOrTitle: (Section.SectionOptions | string)?)
		return Section.Create(self._ctx, optionsOrTitle)
	end

	function Tab:AddLabel(optionsOrText)
		return Label.Create(self._ctx, optionsOrText)
	end

	function Tab:AddParagraph(options)
		return Paragraph.Create(self._ctx, Normalize.Paragraph(options))
	end

	function Tab:AddDivider(label: string?)
		return Divider.Create(self._ctx, label)
	end

	function Tab:AddButton(options)
		return Button.Create(self._ctx, Normalize.Button(options))
	end

	function Tab:AddToggle(options)
		return Toggle.Create(self._ctx, Normalize.Toggle(options))
	end

	function Tab:AddSlider(options)
		return Slider.Create(self._ctx, Normalize.Slider(options))
	end

	function Tab:AddDropdown(options)
		return Dropdown.Create(self._ctx, Normalize.Dropdown(options))
	end

	function Tab:AddInput(options)
		return Input.Create(self._ctx, Normalize.Input(options))
	end

	function Tab:AddKeybind(options)
		return Keybind.Create(self._ctx, Normalize.Keybind(options))
	end

	function Tab:AddColorPicker(options)
		return ColorPicker.Create(self._ctx, Normalize.ColorPicker(options))
	end

	-- Luna / Rayfield friendly Create* aliases
	Tab.CreateSection = Tab.AddSection
	Tab.CreateLabel = Tab.AddLabel
	Tab.CreateParagraph = Tab.AddParagraph
	Tab.CreateDivider = Tab.AddDivider
	Tab.CreateButton = Tab.AddButton
	Tab.CreateToggle = Tab.AddToggle
	Tab.CreateSlider = Tab.AddSlider
	Tab.CreateDropdown = Tab.AddDropdown
	Tab.CreateInput = Tab.AddInput
	Tab.CreateKeybind = Tab.AddKeybind
	Tab.CreateBind = Tab.AddKeybind
	Tab.CreateColorPicker = Tab.AddColorPicker

	return Tab
end

-- === Module: Components/Toggle ===
__VESPER_MODULES["Components/Toggle"] = function()
	-- VesperUI :: Components/Toggle.lua
	-- Crisp Midnight Slate toggle row matching reference: subtle bordered card + clean pill switch & white thumb.

	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Signal = __vesper_require("Core/Signal")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Toggle = {}

	type ToggleOptions = {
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
			Theme = { BackgroundColor3 = "Surface" },
			Parent = parentContainer,
		}, {
			Creator.Corner(8),
			Creator.Padding(11, 14, 11, 14),
		})

		local stroke = Creator.Stroke("Stroke", 1, 0)
		stroke.Parent = card

		local textWrap = Creator.New("Frame", {
			Name = "TextWrap",
			Size = UDim2.new(1, -54, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 7,
			Parent = card,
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
			TextSize = 11,
			TextWrapped = true,
			LineHeight = 1.25,
			TextXAlignment = Enum.TextXAlignment.Left,
			Visible = hasDesc,
			ZIndex = 7,
			Theme = { TextColor3 = "TextMuted" },
			Parent = textWrap,
		})

		-- Clean pill switch (42x22) matching reference
		local track = Creator.New("Frame", {
			Name = "Track",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(42, 22),
			ZIndex = 8,
			Parent = card,
		}, {
			Creator.PillCorner(),
		})

		local trackStroke = Creator.Stroke("StrokeStrong", 1, 0.1)
		trackStroke.Parent = track

		local thumb = Creator.New("Frame", {
			Name = "Thumb",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex = 9,
			Parent = track,
		}, {
			Creator.PillCorner(),
		})

		local lockOverlay = Creator.New("Frame", {
			Name = "LockOverlay",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 0.55,
			Visible = locked,
			ZIndex = 12,
			Theme = { BackgroundColor3 = "Canvas" },
			Parent = card,
		})

		local function renderState(instant: boolean?)
			local preset = if instant then "Instant" else "Spring"
			local colorPreset = if instant then "Instant" else "Snappy"
			if value then
				Animator.Tween(track, { BackgroundColor3 = ThemeManager.Get("Accent") }, colorPreset)
				Animator.Tween(trackStroke, { Color = ThemeManager.Get("Accent"), Transparency = 0.35 }, colorPreset)
				Animator.Tween(thumb, { Position = UDim2.new(0, 23, 0.5, 0) }, preset)
			else
				Animator.Tween(track, { BackgroundColor3 = ThemeManager.Get("Input") }, colorPreset)
				Animator.Tween(trackStroke, { Color = ThemeManager.Get("StrokeStrong"), Transparency = 0.1 }, colorPreset)
				Animator.Tween(thumb, { Position = UDim2.new(0, 3, 0.5, 0) }, preset)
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
			Animator.Tween(stroke, { Color = ThemeManager.Get("StrokeStrong") }, "Snappy")
		end)

		card.MouseLeave:Connect(function()
			Animator.Tween(card, { BackgroundColor3 = ThemeManager.Get("Surface") }, "Snappy")
			Animator.Tween(stroke, { Color = ThemeManager.Get("Stroke") }, "Snappy")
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
end

-- === Module: Components/Window ===
__VESPER_MODULES["Components/Window"] = function()
	-- VesperUI :: Components/Window.lua
	-- VesperUI v3.1 Midnight Slate Bento Dashboard:
	--   • Official Logo B (Geometric V + Evening Star) in topbar & compact square minimize box (56x56)
	--   • +20% generous desktop layout (912x588 default, responsive auto-scaling on small/mobile viewports)
	--   • Pipe-separated topbar (Logo + Title | Invite | Version + expandable search, minimize-to-logo, close)
	--   • Collapsible sidebar with Tier/Plan header, gliding sky-blue indicator, & 6-dot collapse grip
	--   • Built-in default Configs tab (always pinned at bottom of sidebar: Theme, Accent, Transparency, Scale, Presets, Unload)

	local Services = __vesper_require("Core/Services")
	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Icons = __vesper_require("Core/Icons")
	local Maid = __vesper_require("Core/Maid")
	local Signal = __vesper_require("Core/Signal")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Tooltip = __vesper_require("Systems/Tooltip")
	local Notification = __vesper_require("Systems/Notification")
	local Dialog = __vesper_require("Systems/Dialog")
	local ConfigManager = __vesper_require("Systems/ConfigManager")
	local MobileToggle = __vesper_require("Systems/MobileToggle")
	local Tab = __vesper_require("Components/Tab")

	local UserInputService = Services.UserInputService

	local Window = {}
	Window.__index = Window

	type WindowOptions = {
		Title: string?,
		SubTitle: string?,
		Invite: string?,
		Version: string?,
		UserTitle: string?,
		UserSubtitle: string?,
		Icon: string?,
		Size: UDim2?,
		MinSize: Vector2?,
		SidebarWidth: number?,
		Theme: string?,
		Transparency: number?,
		ToggleKey: Enum.KeyCode?,
		ShowSearch: boolean?,
		ShowMobileToggle: boolean?,
		DefaultConfigsTab: boolean?,
		Resizable: boolean?,
		ConfigurationSaving: {
			Enabled: boolean?,
			FolderName: string?,
			FileName: string?,
		}?,
	}

	local TOPBAR_HEIGHT = 48
	local COLLAPSED_SIDEBAR_WIDTH = 56

	function Window.Create(options: WindowOptions, sharedFlags: { [string]: any }?)
		local self = setmetatable({}, Window)

		if options.Theme then
			ThemeManager.SetTheme(options.Theme, true)
		end

		local titleText = options.Title or "Vesper"
		local inviteText = if options.Invite and options.Invite ~= "" then options.Invite else (options.SubTitle or "")
		local versionText = options.Version or ""
		local iconName = options.Icon or "vesper"
		-- +20% larger default size (912x588 vs 760x490)
		local baseSize = options.Size or UDim2.fromOffset(912, 588)
		local minSize = options.MinSize or Vector2.new(660, 420)
		local sidebarWidth = options.SidebarWidth or 176
		local toggleKey = options.ToggleKey or Enum.KeyCode.RightControl
		local showSearch = if options.ShowSearch == nil then true else options.ShowSearch
		local resizable = if options.Resizable == nil then true else options.Resizable
		local enableDefaultConfigs = if options.DefaultConfigsTab == nil then true else options.DefaultConfigsTab
		local initialTransparency = math.clamp(options.Transparency or ThemeManager.Get("WindowAlpha") or 0.02, 0, 0.55)

		local localPlayer = Services.GetLocalPlayer()
		local userTitle = if options.UserTitle and options.UserTitle ~= ""
			then options.UserTitle
			else (if localPlayer then localPlayer.DisplayName else "Premium")
		local userSubtitle = if options.UserSubtitle and options.UserSubtitle ~= ""
			then options.UserSubtitle
			else (if localPlayer then ("@" .. localPlayer.Name) else "Lifetime")

		local maid = Maid.new()
		self._maid = maid
		self._tabs = {}
		self._userTabOrder = 0
		self._activeTab = nil
		self._visible = true
		self._minimized = false
		self._sidebarCollapsed = false
		self._sidebarWidth = sidebarWidth
		self._toggleKey = toggleKey
		self._workspaceName = titleText
		self._savedSize = baseSize
		self._userScale = 1.0
		self._userTransparency = initialTransparency
		self._miniBoxPlaced = false
		self.Flags = sharedFlags or {}
		self.Destroyed = Signal.new()

		-- Zero-code ConfigurationSaving (debounced auto-save + auto-load)
		self._autoSaveEnabled = false
		self._autoSaveFile = "default"
		self._saveToken = 0
		self._loadingConfig = false
		self._hasLoadedConfig = false

		local cfgFolder = (type(options.ConfigurationSaving) == "table" and options.ConfigurationSaving.FolderName)
			or (titleText .. "_Configs")
		self.ConfigManager = ConfigManager.new(cfgFolder, self)

		if type(options.ConfigurationSaving) == "table" and options.ConfigurationSaving.Enabled then
			self._autoSaveEnabled = true
			self._autoSaveFile = options.ConfigurationSaving.FileName or "default"

			task.delay(0.35, function()
				if not self._hasLoadedConfig and not self._maid._destroyed then
					self:LoadConfiguration()
				end
			end)
		end

		-- Root ScreenGui
		local screenGui = Creator.New("ScreenGui", {
			Name = "VesperUI_" .. titleText,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			DisplayOrder = 100,
			Parent = Services.GetGuiParent(),
		})
		maid:GiveTask(screenGui)
		self.ScreenGui = screenGui

		-- Overlays
		self._tooltip = Tooltip.new(screenGui)
		maid:GiveTask(self._tooltip)

		self._notifications = Notification.new(screenGui)
		maid:GiveTask(self._notifications)

		-- =========================================================================
		-- MAIN WINDOW SHELL (912x588 default — +20% spacious pro layout)
		-- =========================================================================
		local main = Creator.New("Frame", {
			Name = "VesperWindow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = baseSize,
			BackgroundTransparency = initialTransparency,
			ClipsDescendants = false,
			ZIndex = 2,
			Theme = { BackgroundColor3 = "Canvas" },
			Parent = screenGui,
		}, {
			Creator.Corner(11),
			Creator.Stroke("StrokeStrong", 1, 0),
		})
		self.Main = main

		Creator.AmbientShadow(main, 11, false)

		local winScale = Creator.New("UIScale", {
			Scale = 0.93,
			Parent = main,
		})
		self._winScale = winScale

		local function getResponsiveScale(): number
			local vp = Services.GetViewportSize()
			local targetW = main.Size.X.Offset
			local targetH = main.Size.Y.Offset
			local scaleX = (vp.X - 24) / math.max(1, targetW)
			local scaleY = (vp.Y - 24) / math.max(1, targetH)
			local fit = math.clamp(math.min(1, scaleX, scaleY), 0.52, 1)
			return math.clamp(fit * self._userScale, 0.48, 1.25)
		end
		self._getResponsiveScale = getResponsiveScale

		local clipRoot = Creator.New("Frame", {
			Name = "Interior",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = main,
		}, {
			Creator.Corner(11),
		})

		-- =========================================================================
		-- COMPACT SQUARE LOGO B MINIMIZE BOX (56x56 — ONLY Logo B when minimized!)
		-- =========================================================================
		local miniBox = Creator.New("TextButton", {
			Name = "VesperMinimizedLogo",
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromOffset(24, 24),
			Size = UDim2.fromOffset(56, 56),
			BackgroundTransparency = initialTransparency,
			Text = "",
			Visible = false,
			ZIndex = 110,
			Theme = { BackgroundColor3 = "Canvas" },
			Parent = screenGui,
		}, {
			Creator.Corner(14),
		})
		local miniStroke = Creator.Stroke("StrokeStrong", 1.4, 0)
		miniStroke.Parent = miniBox
		Creator.AmbientShadow(miniBox, 14, true)

		local miniScale = Creator.New("UIScale", {
			Scale = 0.85,
			Parent = miniBox,
		})

		local miniLogo = Icons.Create(iconName, 34, ThemeManager.Get("Accent"), 112)
		miniLogo.AnchorPoint = Vector2.new(0.5, 0.5)
		miniLogo.Position = UDim2.fromScale(0.5, 0.5)
		miniLogo.Parent = miniBox

		maid:GiveTask(ThemeManager.OnChange(function(palette)
			Icons.SetColor(miniLogo, palette.Accent)
		end))

		self._tooltip:Attach(miniBox, "Restore " .. titleText)
		self._miniBox = miniBox
		self._miniScale = miniScale

		miniBox.MouseEnter:Connect(function()
			Animator.Tween(miniScale, { Scale = 1.07 }, "SpringTight")
			Animator.Tween(miniStroke, { Color = ThemeManager.Get("Accent") }, "Snappy")
		end)
		miniBox.MouseLeave:Connect(function()
			Animator.Tween(miniScale, { Scale = 1 }, "Snappy")
			Animator.Tween(miniStroke, { Color = ThemeManager.Get("StrokeStrong") }, "Snappy")
		end)

		-- Draggable Logo B square (cleanly distinguishes drag vs tap-to-restore)
		local miniDragging = false
		local miniMoved = false
		local miniDragStart = Vector2.zero
		local miniStartPos = miniBox.Position

		miniBox.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				miniDragging = true
				miniMoved = false
				miniDragStart = Vector2.new(input.Position.X, input.Position.Y)
				miniStartPos = miniBox.Position
				Animator.Tween(miniScale, { Scale = 0.92 }, "Instant")
			end
		end)

		-- =========================================================================
		-- 1. TOPBAR (48px — Logo B + Title | Invite | Version   ...   Search, Minimize-to-Logo, Close)
		-- =========================================================================
		local topbar = Creator.New("Frame", {
			Name = "Topbar",
			Size = UDim2.new(1, 0, 0, TOPBAR_HEIGHT),
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = clipRoot,
		}, {
			Creator.Padding(0, 14, 0, 16),
		})

		Creator.New("Frame", {
			Name = "TopbarDivider",
			Position = UDim2.fromOffset(0, TOPBAR_HEIGHT),
			Size = UDim2.new(1, 0, 0, 1),
			ZIndex = 7,
			Theme = { BackgroundColor3 = "Divider" },
			Parent = clipRoot,
		})

		local brandRow = Creator.New("Frame", {
			Name = "BrandRow",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(0.65, 0, 0, 26),
			BackgroundTransparency = 1,
			ZIndex = 7,
			Parent = topbar,
		}, {
			Creator.List(11, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
		})

		-- Official Logo B in the topbar
		local logoIcon = Icons.Create(iconName, 22, ThemeManager.Get("Accent"), 8)
		logoIcon.Parent = brandRow

		maid:GiveTask(ThemeManager.OnChange(function(palette)
			Icons.SetColor(logoIcon, palette.Accent)
		end))

		local titleLabel = Creator.New("TextLabel", {
			Name = "Title",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 22),
			BackgroundTransparency = 1,
			Text = titleText,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			ZIndex = 8,
			Theme = { TextColor3 = "Text" },
			Parent = brandRow,
		})
		self._titleLabel = titleLabel

		local function addTopPipe()
			Creator.New("Frame", {
				Name = "Pipe",
				Size = UDim2.fromOffset(1, 14),
				ZIndex = 8,
				Theme = { BackgroundColor3 = "StrokeStrong" },
				Parent = brandRow,
			})
		end

		if inviteText ~= "" then
			addTopPipe()
			Creator.New("TextLabel", {
				Name = "InviteOrSub",
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 22),
				BackgroundTransparency = 1,
				Text = inviteText,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				ZIndex = 8,
				Theme = { TextColor3 = "Text" },
				Parent = brandRow,
			})
		end

		if versionText ~= "" then
			addTopPipe()
			Creator.New("TextLabel", {
				Name = "Version",
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 22),
				BackgroundTransparency = 1,
				Text = versionText,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				ZIndex = 8,
				Theme = { TextColor3 = "TextSecondary" },
				Parent = brandRow,
			})
		end

		local controlsRow = Creator.New("Frame", {
			Name = "Controls",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.new(0.45, 0, 0, 30),
			BackgroundTransparency = 1,
			ZIndex = 8,
			Parent = topbar,
		}, {
			Creator.List(5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center),
		})

		local searchOpen = false
		local searchWrap: Frame? = nil
		local searchBox: TextBox? = nil

		if showSearch then
			searchWrap = Creator.New("Frame", {
				Name = "InlineSearch",
				Size = UDim2.fromOffset(0, 28),
				ClipsDescendants = true,
				Visible = false,
				ZIndex = 8,
				Theme = { BackgroundColor3 = "Input" },
				Parent = controlsRow,
			}, {
				Creator.Corner(6),
				Creator.Stroke("Stroke", 1, 0),
				Creator.Padding(0, 9, 0, 9),
			})

			searchBox = Creator.New("TextBox", {
				Name = "SearchBox",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "",
				PlaceholderText = "Search controls...",
				Font = Enum.Font.Gotham,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				ZIndex = 9,
				Theme = {
					TextColor3 = "Text",
					PlaceholderColor3 = "TextMuted",
				},
				Parent = searchWrap,
			})

			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				local q = searchBox.Text
				for _, tab in ipairs(self._tabs) do
					tab:ApplySearch(q)
				end
			end)
		end

		local function makeTopBtn(iconNameArg: string, hoverColorToken: string, tipText: string, onClick: () -> ())
			local b = Creator.New("TextButton", {
				Name = "Btn_" .. iconNameArg,
				Size = UDim2.fromOffset(28, 28),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 9,
				Theme = { BackgroundColor3 = "SurfaceHover" },
				Parent = controlsRow,
			}, {
				Creator.Corner(6),
			})
			local ico = Icons.Create(iconNameArg, 14, ThemeManager.Get("TextSecondary"), 10)
			ico.AnchorPoint = Vector2.new(0.5, 0.5)
			ico.Position = UDim2.fromScale(0.5, 0.5)
			ico.Parent = b

			b.MouseEnter:Connect(function()
				Animator.Tween(b, { BackgroundTransparency = 0 }, "Snappy")
				Icons.SetColor(ico, ThemeManager.Get(hoverColorToken))
			end)
			b.MouseLeave:Connect(function()
				Animator.Tween(b, { BackgroundTransparency = 1 }, "Snappy")
				Icons.SetColor(ico, ThemeManager.Get("TextSecondary"))
			end)
			b.MouseButton1Click:Connect(onClick)
			self._tooltip:Attach(b, tipText)
			return b
		end

		if showSearch and searchWrap and searchBox then
			makeTopBtn("search-vector", "Text", "Search controls", function()
				searchOpen = not searchOpen
				if searchOpen then
					searchWrap.Visible = true
					Animator.Tween(searchWrap, { Size = UDim2.fromOffset(186, 28) }, "Smooth")
					searchBox:CaptureFocus()
				else
					searchBox.Text = ""
					Animator.Tween(searchWrap, { Size = UDim2.fromOffset(0, 28) }, "Smooth", function()
						if not searchOpen and searchWrap then
							searchWrap.Visible = false
						end
					end)
				end
			end)
		end

		makeTopBtn("collapse", "Accent", "Minimize to Logo", function()
			self:SetMinimized(true)
		end)

		makeTopBtn("close", "Danger", "Hide UI (" .. toggleKey.Name .. " to reopen)", function()
			self:SetVisible(false)
		end)

		-- =========================================================================
		-- 2. BODY SPLIT (Collapsible Sidebar + 6-Dot Grip + 2-Column Bento Workspace)
		-- =========================================================================
		local body = Creator.New("Frame", {
			Name = "Body",
			Position = UDim2.fromOffset(0, TOPBAR_HEIGHT + 1),
			Size = UDim2.new(1, 0, 1, -(TOPBAR_HEIGHT + 1)),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 4,
			Parent = clipRoot,
		})
		self._body = body

		local sidebar = Creator.New("Frame", {
			Name = "Sidebar",
			Size = UDim2.new(0, sidebarWidth, 1, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 5,
			Parent = body,
		})
		self._sidebar = sidebar

		local tierBlock = Creator.New("Frame", {
			Name = "TierHeader",
			Size = UDim2.new(1, 0, 0, 60),
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = sidebar,
		}, {
			Creator.Padding(13, 14, 10, 18),
			Creator.List(3),
		})
		self._tierBlock = tierBlock

		local userTitleLabel = Creator.New("TextLabel", {
			Name = "UserTitle",
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Text = userTitle,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
			Theme = { TextColor3 = "Text" },
			Parent = tierBlock,
		})
		self._userTitleLabel = userTitleLabel

		local userSubLabel = Creator.New("TextLabel", {
			Name = "UserSubtitle",
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = userSubtitle,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
			Theme = { TextColor3 = "TextMuted" },
			Parent = tierBlock,
		})
		self._userSubLabel = userSubLabel

		Creator.New("Frame", {
			Name = "TierDivider",
			Position = UDim2.fromOffset(0, 60),
			Size = UDim2.new(1, 0, 0, 1),
			ZIndex = 6,
			Theme = { BackgroundColor3 = "Divider" },
			Parent = sidebar,
		})

		local tabScroll = Creator.New("ScrollingFrame", {
			Name = "TabScroll",
			Position = UDim2.fromOffset(0, 61),
			Size = UDim2.new(1, 0, 1, -61),
			BackgroundTransparency = 1,
			CanvasSize = UDim2.fromOffset(0, 0),
			ScrollBarThickness = 2,
			BorderSizePixel = 0,
			ZIndex = 5,
			Theme = { ScrollBarImageColor3 = "StrokeStrong" },
			Parent = sidebar,
		}, {
			Creator.Padding(11, 10, 12, 10),
		})

		local tabList = Creator.New("Frame", {
			Name = "TabList",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = tabScroll,
		})
		local tabLayout = Creator.List(5)
		tabLayout.Parent = tabList

		tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			tabScroll.CanvasSize = UDim2.fromOffset(0, tabLayout.AbsoluteContentSize.Y + 24)
		end)

		local activeBar = Creator.New("Frame", {
			Name = "ActiveBar",
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.fromOffset(3, 18),
			Visible = false,
			ZIndex = 10,
			Theme = { BackgroundColor3 = "Accent" },
			Parent = tabScroll,
		}, {
			Creator.PillCorner(),
		})

		self._tabList = tabList
		self._activeBar = activeBar

		local sidebarDivider = Creator.New("Frame", {
			Name = "SidebarDivider",
			Position = UDim2.fromOffset(sidebarWidth, 0),
			Size = UDim2.new(0, 1, 1, 0),
			ZIndex = 7,
			Theme = { BackgroundColor3 = "Divider" },
			Parent = body,
		})
		self._sidebarDivider = sidebarDivider

		-- 6-Dot Sidebar Collapse Grip Pill
		local gripBtn = Creator.New("TextButton", {
			Name = "SidebarGrip",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, sidebarWidth, 0.5, 0),
			Size = UDim2.fromOffset(10, 26),
			Text = "",
			ZIndex = 12,
			Theme = { BackgroundColor3 = "SurfaceElevated" },
			Parent = body,
		}, {
			Creator.Corner(5),
			Creator.Stroke("StrokeStrong", 1, 0.15),
		})
		self._gripBtn = gripBtn
		self._tooltip:Attach(gripBtn, "Toggle sidebar width")

		for r = 0, 2 do
			for c = 0, 1 do
				Creator.New("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0, 3 + c * 4, 0, 8 + r * 5),
					Size = UDim2.fromOffset(2, 2),
					ZIndex = 13,
					Theme = { BackgroundColor3 = "TextMuted" },
					Parent = gripBtn,
				}, {
					Creator.PillCorner(),
				})
			end
		end

		gripBtn.MouseEnter:Connect(function()
			Animator.Tween(gripBtn, { BackgroundColor3 = ThemeManager.Get("AccentSoft") }, "Snappy")
		end)
		gripBtn.MouseLeave:Connect(function()
			Animator.Tween(gripBtn, { BackgroundColor3 = ThemeManager.Get("SurfaceElevated") }, "Snappy")
		end)
		gripBtn.MouseButton1Click:Connect(function()
			self:SetSidebarCollapsed(not self._sidebarCollapsed)
		end)

		local pageHost = Creator.New("Frame", {
			Name = "PageHost",
			Position = UDim2.fromOffset(sidebarWidth + 1, 0),
			Size = UDim2.new(1, -(sidebarWidth + 1), 1, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 4,
			Parent = body,
		})
		self._pageHost = pageHost

		-- Dragging & Resizing (Window + Minimized Logo Box)
		local dragging = false
		local dragStart = Vector2.zero
		local startPos = main.Position

		topbar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = Vector2.new(input.Position.X, input.Position.Y)
				startPos = main.Position
			end
		end)

		local resizing = false
		local resizeStart = Vector2.zero
		local resizeStartSize = baseSize

		if resizable then
			local resizeHandle = Creator.New("TextButton", {
				Name = "ResizeHandle",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -5, 1, -5),
				Size = UDim2.fromOffset(18, 18),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 20,
				Parent = clipRoot,
			})
			local resizeIco = Icons.Create("resize", 12, ThemeManager.Get("TextMuted"), 21)
			resizeIco.AnchorPoint = Vector2.new(0.5, 0.5)
			resizeIco.Position = UDim2.fromScale(0.5, 0.5)
			resizeIco.Parent = resizeHandle

			resizeHandle.MouseEnter:Connect(function()
				Icons.SetColor(resizeIco, ThemeManager.Get("Accent"))
			end)
			resizeHandle.MouseLeave:Connect(function()
				Icons.SetColor(resizeIco, ThemeManager.Get("TextMuted"))
			end)
			resizeHandle.InputBegan:Connect(function(input)
				if not self._minimized and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					resizing = true
					resizeStart = Vector2.new(input.Position.X, input.Position.Y)
					resizeStartSize = main.Size
				end
			end)
		end

		maid:GiveTask(UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			if dragging then
				local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
				main.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			elseif resizing then
				local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStart
				local scale = math.max(0.45, winScale.Scale)
				local newW = math.max(minSize.X, resizeStartSize.X.Offset + delta.X / scale)
				local newH = math.max(minSize.Y, resizeStartSize.Y.Offset + delta.Y / scale)
				main.Size = UDim2.fromOffset(newW, newH)
				self._savedSize = main.Size
			elseif miniDragging then
				local delta = Vector2.new(input.Position.X, input.Position.Y) - miniDragStart
				if delta.Magnitude > 7 then
					miniMoved = true
				end
				if miniMoved then
					local vp = Services.GetViewportSize()
					local nx = math.clamp(miniStartPos.X.Offset + delta.X, 10, math.max(10, vp.X - 66))
					local ny = math.clamp(miniStartPos.Y.Offset + delta.Y, 10, math.max(10, vp.Y - 66))
					miniBox.Position = UDim2.fromOffset(nx, ny)
				end
			end
		end))

		maid:GiveTask(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
				resizing = false
				if miniDragging then
					miniDragging = false
					Animator.Tween(miniScale, { Scale = 1 }, "SpringTight")
					if not miniMoved then
						self:SetMinimized(false)
					end
				end
			end
		end))

		-- Keyboard visibility toggle
		maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == self._toggleKey then
				self:Toggle()
			end
		end))

		-- Viewport resize responsiveness
		local cam = Services.Workspace.CurrentCamera
		if cam then
			maid:GiveTask(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				if self._visible and not self._minimized then
					Animator.Tween(winScale, { Scale = getResponsiveScale() }, "Snappy")
				end
			end))
		end

		-- Mobile floating square Logo B toggle (auto on touch devices or when explicitly requested)
		local showMobile = if options.ShowMobileToggle ~= nil then options.ShowMobileToggle else Services.HasTouch()
		if showMobile then
			self._mobileToggle = MobileToggle.Create(screenGui, maid, {
				Icon = iconName,
				OnToggle = function()
					if self._minimized then
						self:SetMinimized(false)
					else
						self:Toggle()
					end
				end,
			})
			maid:GiveTask(self._mobileToggle)
		end

		-- Automatically mount built-in default Configs tab pinned at the bottom of the sidebar!
		self.ConfigsTab = nil
		if enableDefaultConfigs then
			self:_buildDefaultConfigsTab()
		end

		-- Entrance spring animation
		Animator.Tween(winScale, { Scale = getResponsiveScale() }, "Spring")

		return self
	end

	-- Built-in Default UI Configuration Tab (Theme, Accent, Transparency, Scale, Keybind, Compact Sidebar, Presets, Unload)
	function Window:_buildDefaultConfigsTab()
		local tab = Tab.Create(self, {
			Title = "Configs",
			Icon = "settings",
		})
		tab._isDefaultConfigs = true
		tab._navBtn.LayoutOrder = 9999
		tab:_setCollapsed(self._sidebarCollapsed)
		table.insert(self._tabs, tab)
		self.ConfigsTab = tab

		-- Left Column 1: UI Appearance (Theme, Accent Color, UI Transparency, UI Scale)
		local appearSec = tab:AddSection({
			Title = "UI Appearance",
			Icon = "palette",
			Column = "Left",
		})

		appearSec:AddDropdown({
			Title = "Color Theme",
			Description = "Live-transitions every surface, border & text color",
			Values = ThemeManager.GetThemeNames(),
			Default = ThemeManager.CurrentName,
			Flag = "_VesperTheme",
			Callback = function(themeName)
				if themeName then
					ThemeManager.SetTheme(themeName, false)
				end
			end,
		})

		appearSec:AddColorPicker({
			Title = "Accent Color",
			Default = ThemeManager.Get("Accent"),
			Expanded = false,
			Flag = "_VesperAccent",
			Callback = function(color)
				ThemeManager.SetAccent(color)
			end,
		})

		appearSec:AddSlider({
			Title = "UI Transparency",
			Description = "Adjust background opacity of the window",
			Min = 0,
			Max = 45,
			Default = math.floor(self._userTransparency * 100 + 0.5),
			Increment = 1,
			Suffix = "%",
			Flag = "_VesperTransparency",
			Callback = function(pct)
				self:SetTransparency(pct / 100)
			end,
		})

		appearSec:AddSlider({
			Title = "UI Scale",
			Description = "Resize the overall interface scale",
			Min = 80,
			Max = 120,
			Default = 100,
			Increment = 5,
			Suffix = "%",
			Flag = "_VesperScale",
			Callback = function(pct)
				self:SetScale(pct / 100)
			end,
		})

		-- Left Column 2: Interface Controls
		local uiSec = tab:AddSection({
			Title = "Interface",
			Icon = "sliders",
			Column = "Left",
		})

		uiSec:AddKeybind({
			Title = "Toggle Window Key",
			Description = "Press to hide or restore Vesper",
			Default = self._toggleKey,
			Flag = "_VesperToggleKey",
			ChangedCallback = function(newKey)
				if newKey then
					self:SetToggleKey(newKey)
				end
			end,
		})

		uiSec:AddToggle({
			Title = "Compact Sidebar",
			Description = "Collapse left navigation into icon-only mode",
			Default = false,
			Flag = "_VesperCompactSidebar",
			Callback = function(collapsed)
				self:SetSidebarCollapsed(collapsed)
			end,
		})

		uiSec:AddButton({
			Title = "Minimize to Logo",
			Description = "Collapse the window into the square Vesper logo box",
			Icon = "collapse",
			Callback = function()
				self:SetMinimized(true)
			end,
		})

		uiSec:AddButton({
			Title = "Unload Vesper",
			Description = "Cleanly disconnect all listeners and destroy the UI",
			Variant = "Danger",
			Callback = function()
				self:Dialog({
					Title = "Unload Interface",
					Content = "All listeners and UI elements will be destroyed cleanly. Continue?",
					Icon = "warning",
					Buttons = {
						{ Title = "Cancel", Variant = "Secondary" },
						{
							Title = "Unload",
							Variant = "Danger",
							Callback = function()
								self:Destroy()
							end,
						},
					},
				})
			end,
		})

		-- Right Column: Configuration Presets (Save / Load / Auto-Load / Delete)
		self.ConfigManager:IgnoreFlag("_VesperToggleKey")
		self.ConfigManager:BuildSection(tab, "Right")

		-- Only select Configs as fallback if no other tabs exist yet
		if #self._tabs == 1 then
			self:SelectTab(tab)
		end
	end

	function Window:SetTransparency(alpha: number)
		local clamped = math.clamp(alpha, 0, 0.55)
		self._userTransparency = clamped
		Animator.Tween(self.Main, { BackgroundTransparency = clamped }, "Snappy")
		if self._miniBox then
			Animator.Tween(self._miniBox, { BackgroundTransparency = clamped }, "Snappy")
		end
	end

	function Window:SetScale(scaleMult: number)
		self._userScale = math.clamp(scaleMult, 0.75, 1.25)
		if self._visible and not self._minimized then
			Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() }, "Smooth")
		end
	end

	function Window:SetSidebarCollapsed(collapsed: boolean)
		self._sidebarCollapsed = collapsed == true
		local targetW = if self._sidebarCollapsed then COLLAPSED_SIDEBAR_WIDTH else self._sidebarWidth

		self._userTitleLabel.Visible = not self._sidebarCollapsed
		self._userSubLabel.Visible = not self._sidebarCollapsed
		for _, tab in ipairs(self._tabs) do
			tab:_setCollapsed(self._sidebarCollapsed)
		end

		Animator.Tween(self._sidebar, { Size = UDim2.new(0, targetW, 1, 0) }, "Smooth")
		Animator.Tween(self._sidebarDivider, { Position = UDim2.fromOffset(targetW, 0) }, "Smooth")
		Animator.Tween(self._gripBtn, { Position = UDim2.new(0, targetW, 0.5, 0) }, "Smooth")
		Animator.Tween(self._pageHost, {
			Position = UDim2.fromOffset(targetW + 1, 0),
			Size = UDim2.new(1, -(targetW + 1), 1, 0),
		}, "Smooth")
	end

	function Window:AddTab(options: (Tab.TabOptions | string)?)
		local tab = Tab.Create(self, options)
		self._userTabOrder += 1
		tab._navBtn.LayoutOrder = self._userTabOrder
		tab:_setCollapsed(self._sidebarCollapsed)
		table.insert(self._tabs, tab)

		-- Auto-select the very first user-added tab (replacing the placeholder Configs tab selection)
		if self._userTabOrder == 1 then
			self:SelectTab(tab)
		end
		return tab
	end

	Window.CreateTab = Window.AddTab

	-- Signature 1-line Bento Home Dashboard
	function Window:CreateHomeTab(options: {
		Title: string?,
		Icon: string?,
		Subtitle: string?,
		Badge: string?,
		DiscordInvite: string?,
		Changelog: { string }?,
		Credits: string?,
		ShowStats: boolean?,
		ShowThemeSwitcher: boolean?,
	}?)
		local opts = options or {}
		local tab = self:AddTab({
			Title = opts.Title or "Home",
			Icon = opts.Icon or "home",
		})

		local player = Services.GetLocalPlayer()
		local displayName = if player then player.DisplayName else "Studio Developer"
		local userHandle = if player then ("@" .. player.Name) else "@Studio"

		local overviewSec = tab:AddSection({
			Title = "Welcome back, " .. displayName,
			Icon = "vesper",
			Column = "Left",
		})
		overviewSec:AddLabel(opts.Subtitle or (userHandle .. " · " .. self._workspaceName .. " active"))

		if opts.ShowStats ~= false then
			local statsLabel = overviewSec:AddLabel("Measuring FPS & ping...")
			local frames = 0
			local elapsed = 0
			local statsService: any = nil
			pcall(function()
				statsService = game:GetService("Stats")
			end)

			self._maid:GiveTask(Services.RunService.RenderStepped:Connect(function(dt)
				frames += 1
				elapsed += dt
				if elapsed >= 0.5 then
					local fps = math.floor(frames / elapsed + 0.5)
					frames = 0
					elapsed = 0

					local pingText = "Local"
					if statsService then
						local ok, pingVal = pcall(function()
							return statsService.Network.ServerStatsItem["Data Ping"]:GetValue()
						end)
						if ok and type(pingVal) == "number" then
							pingText = tostring(math.floor(pingVal + 0.5)) .. " ms"
						end
					end

					statsLabel:SetText(string.format("FPS: %d  ·  Ping: %s  ·  Theme: %s", fps, pingText, ThemeManager.CurrentName))
				end
			end))
		end

		if opts.DiscordInvite and opts.DiscordInvite ~= "" then
			local invite = opts.DiscordInvite
			overviewSec:AddButton({
				Title = "Join Community",
				Description = "Copy invite: " .. invite,
				Variant = "Primary",
				Icon = "globe",
				Callback = function()
					local copied = Services.SetClipboard(invite)
					self:Notify({
						Title = if copied then "Invite Copied" else "Community Link",
						Content = if copied then ("Copied " .. invite .. " to clipboard.") else invite,
						Type = "Success",
						Duration = 3.5,
					})
				end,
			})
		end

		if opts.ShowThemeSwitcher ~= false then
			local themeSec = tab:AddSection({
				Title = "Quick Appearance",
				Icon = "palette",
				Column = "Right",
			})
			themeSec:AddDropdown({
				Title = "Color Theme",
				Values = ThemeManager.GetThemeNames(),
				Default = ThemeManager.CurrentName,
				Callback = function(themeName)
					if themeName then
						ThemeManager.SetTheme(themeName, false)
					end
				end,
			})
		end

		if type(opts.Changelog) == "table" and #opts.Changelog > 0 then
			local logSec = tab:AddSection({
				Title = "Changelog",
				Icon = "changelog",
				Column = "Right",
			})
			for _, line in ipairs(opts.Changelog) do
				logSec:AddLabel(line)
			end
		end

		if opts.Credits and opts.Credits ~= "" then
			local credSec = tab:AddSection({
				Title = "Credits",
				Icon = "info",
				Column = "Left",
			})
			credSec:AddLabel(opts.Credits)
		end

		return tab
	end

	Window.AddHomeTab = Window.CreateHomeTab

	function Window:SelectTab(targetTab: any)
		if self._activeTab == targetTab then
			return
		end
		for _, tab in ipairs(self._tabs) do
			tab:_setActive(tab == targetTab)
		end
		self._activeTab = targetTab

		task.defer(function()
			if not targetTab._navBtn or not targetTab._navBtn.Parent then
				return
			end
			local relY = targetTab._navBtn.AbsolutePosition.Y - self._tabList.AbsolutePosition.Y
			self._activeBar.Visible = true
			Animator.Tween(self._activeBar, {
				Position = UDim2.fromOffset(0, relY + 8),
			}, "Silk")
		end)
	end

	function Window:RegisterFlag(flag: string, control: any)
		self.Flags[flag] = control

		if self._autoSaveEnabled and control and control.Changed and type(control.Changed.Connect) == "function" then
			local conn = control.Changed:Connect(function()
				if self._loadingConfig or not self._autoSaveEnabled or not self.ConfigManager then
					return
				end
				self._saveToken += 1
				local token = self._saveToken
				task.delay(0.6, function()
					if token == self._saveToken and self.ConfigManager and not self._maid._destroyed then
						self.ConfigManager:Save(self._autoSaveFile)
					end
				end)
			end)
			self._maid:GiveTask(conn)
		end
	end

	function Window:SaveConfiguration(fileName: string?): (boolean, string)
		return self.ConfigManager:Save(fileName or self._autoSaveFile)
	end

	function Window:LoadConfiguration(fileName: string?): (boolean, string)
		self._hasLoadedConfig = true
		self._loadingConfig = true
		local ok, msg = self.ConfigManager:Load(fileName or self._autoSaveFile)
		self._loadingConfig = false
		return ok, msg
	end

	function Window:SetTitle(newTitle: string)
		self._workspaceName = newTitle
		self._titleLabel.Text = newTitle
	end

	function Window:SetToggleKey(keyCode: Enum.KeyCode)
		self._toggleKey = keyCode
	end

	-- Minimize to compact draggable 56x56 square Logo B box ONLY!
	function Window:SetMinimized(minimized: boolean)
		self._minimized = minimized == true
		if self._minimized then
			if not self._miniBoxPlaced then
				self._miniBoxPlaced = true
				local absPos = self.Main.AbsolutePosition
				local vp = Services.GetViewportSize()
				local px = math.clamp(absPos.X, 16, math.max(16, vp.X - 72))
				local py = math.clamp(absPos.Y, 16, math.max(16, vp.Y - 72))
				self._miniBox.Position = UDim2.fromOffset(px, py)
			end

			Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() * 0.88 }, "Exit", function()
				if self._minimized and self.Main then
					self.Main.Visible = false
				end
			end)

			self._miniBox.Visible = true
			self._miniScale.Scale = 0.78
			Animator.Tween(self._miniScale, { Scale = 1 }, "Spring")
		else
			Animator.Tween(self._miniScale, { Scale = 0.8 }, "Exit", function()
				if not self._minimized and self._miniBox then
					self._miniBox.Visible = false
				end
			end)

			if self._visible then
				self.Main.Visible = true
				self._winScale.Scale = self._getResponsiveScale() * 0.91
				Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() }, "Spring")
			end
		end
	end

	function Window:SetVisible(visible: boolean)
		self._visible = visible == true
		if self._visible then
			if self._minimized then
				self._miniBox.Visible = true
				self._miniScale.Scale = 0.82
				Animator.Tween(self._miniScale, { Scale = 1 }, "Spring")
			else
				self.Main.Visible = true
				self._winScale.Scale = self._getResponsiveScale() * 0.92
				Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() }, "Spring")
			end
		else
			Animator.Tween(self._winScale, { Scale = self._getResponsiveScale() * 0.9 }, "Exit", function()
				if not self._visible and self.Main then
					self.Main.Visible = false
				end
			end)
			if self._miniBox and self._miniBox.Visible then
				Animator.Tween(self._miniScale, { Scale = 0.8 }, "Exit", function()
					if not self._visible and self._miniBox then
						self._miniBox.Visible = false
					end
				end)
			end
		end
	end

	function Window:Toggle()
		self:SetVisible(not self._visible)
	end

	function Window:Notify(options: Notification.NotifyOptions)
		return self._notifications:Notify(options)
	end

	function Window:Dialog(options: Dialog.DialogOptions)
		return Dialog.Show(self.ScreenGui, options)
	end

	function Window:Destroy()
		self.Destroyed:Fire()
		self.Destroyed:Destroy()
		self._maid:Destroy()
	end

	return Window
end

-- === Module: Core/Animator ===
__VESPER_MODULES["Core/Animator"] = function()
	-- VesperUI :: Core/Animator.lua
	-- Fluid visionOS-inspired motion engine with curated easing curves, tween tracking, ripples, and scale pops.

	local Services = __vesper_require("Core/Services")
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
end

-- === Module: Core/Creator ===
__VESPER_MODULES["Core/Creator"] = function()
	-- VesperUI :: Core/Creator.lua
	-- Declarative Roblox UI builder with hairline strokes, corners, padding, hollow ambient shadows, and theme binding.

	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Creator = {}

	function Creator.New(className: string, props: { [string]: any }?, children: { Instance }?): any
		local inst = Instance.new(className)

		if inst:IsA("GuiObject") then
			inst.BorderSizePixel = 0
		end
		if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
			inst.Font = Enum.Font.GothamMedium
			inst.TextColor3 = ThemeManager.Get("Text")
		end
		if inst:IsA("TextButton") or inst:IsA("ImageButton") then
			inst.AutoButtonColor = false
		end

		local parent: Instance? = nil
		local themeMap: { [string]: any }? = nil

		if props then
			for k, v in pairs(props) do
				if k == "Parent" then
					parent = v
				elseif k == "Theme" then
					themeMap = v
				else
					(inst :: any)[k] = v
				end
			end
		end

		if themeMap then
			for prop, tokenOrSpec in pairs(themeMap) do
				if type(tokenOrSpec) == "string" then
					ThemeManager.Bind(inst, prop, tokenOrSpec)
				elseif type(tokenOrSpec) == "table" then
					ThemeManager.Bind(inst, prop, tokenOrSpec[1], tokenOrSpec[2])
				end
			end
		end

		if children then
			for _, child in ipairs(children) do
				if typeof(child) == "Instance" then
					child.Parent = inst
				end
			end
		end

		if parent then
			inst.Parent = parent
		end

		return inst
	end

	function Creator.Corner(radius: number): UICorner
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius)
		return c
	end

	function Creator.PillCorner(): UICorner
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		return c
	end

	function Creator.Stroke(tokenOrColor: (string | Color3)?, thickness: number?, transparency: number?): UIStroke
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Thickness = thickness or 1
		stroke.Transparency = transparency or 0

		if typeof(tokenOrColor) == "Color3" then
			stroke.Color = tokenOrColor
		else
			ThemeManager.Bind(stroke, "Color", (tokenOrColor :: string?) or "Stroke")
		end

		return stroke
	end

	function Creator.Padding(top: number, right: number?, bottom: number?, left: number?): UIPadding
		local p = Instance.new("UIPadding")
		local r = right or top
		local b = bottom or top
		local l = left or r
		p.PaddingTop = UDim.new(0, top)
		p.PaddingRight = UDim.new(0, r)
		p.PaddingBottom = UDim.new(0, b)
		p.PaddingLeft = UDim.new(0, l)
		return p
	end

	function Creator.List(padding: number?, direction: Enum.FillDirection?, hAlign: Enum.HorizontalAlignment?, vAlign: Enum.VerticalAlignment?): UIListLayout
		local list = Instance.new("UIListLayout")
		list.Padding = UDim.new(0, padding or 8)
		list.FillDirection = direction or Enum.FillDirection.Vertical
		list.HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left
		list.VerticalAlignment = vAlign or Enum.VerticalAlignment.Top
		list.SortOrder = Enum.SortOrder.LayoutOrder
		return list
	end

	-- Hollow feathered outer shadow (ONLY draws outside the glass perimeter via UIStroke — zero dark bleed through translucent glass!)
	function Creator.AmbientShadow(parent: GuiObject, radius: number?, soft: boolean?): Frame
		local r = radius or 20
		local holder = Creator.New("Frame", {
			Name = "AmbientShadow",
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, 0),
			BackgroundTransparency = 1,
			ZIndex = math.max(0, parent.ZIndex - 1),
			Parent = parent,
		})

		local rings = if soft
			then {
				{ thickness = 3, alpha = 0.90 },
				{ thickness = 7, alpha = 0.95 },
			}
			else {
				{ thickness = 3, alpha = 0.89 },
				{ thickness = 8, alpha = 0.94 },
				{ thickness = 15, alpha = 0.97 },
			}

		for i, spec in ipairs(rings) do
			local ring = Creator.New("Frame", {
				Name = "Halo" .. tostring(i),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = holder.ZIndex,
				Parent = holder,
			}, {
				Creator.Corner(r),
			})
			local s = Creator.Stroke("Shadow", spec.thickness, spec.alpha)
			s.Parent = ring
		end

		return holder
	end

	return Creator
end

-- === Module: Core/Icons ===
__VESPER_MODULES["Core/Icons"] = function()
	-- VesperUI :: Core/Icons.lua
	-- 100% Pure-Roblox Vector Icon Engine (zero Unicode tofu boxes, zero OS emojis, zero broken asset IDs)
	-- plus full support for custom rbxassetid:// icons via VesperUI:RegisterIcons().

	local Icons = {}

	local customAssets: { [string]: string } = {}

	function Icons.Register(map: { [string]: string })
		for name, assetId in pairs(map) do
			customAssets[string.lower(name)] = assetId
		end
	end

	local function makeBar(parent: Instance, size: UDim2, pos: UDim2, rot: number, color: Color3, zIndex: number, radius: UDim?): Frame
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Size = size
		bar.Position = pos
		bar.Rotation = rot
		bar.BackgroundColor3 = color
		bar.BorderSizePixel = 0
		bar.ZIndex = zIndex
		local corner = Instance.new("UICorner")
		corner.CornerRadius = radius or UDim.new(1, 0)
		corner.Parent = bar
		bar.Parent = parent
		return bar
	end

	local function makeRing(parent: Instance, size: UDim2, pos: UDim2, strokeThickness: number, color: Color3, zIndex: number, cornerRadius: UDim?): Frame
		local ring = Instance.new("Frame")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Size = size
		ring.Position = pos
		ring.BackgroundTransparency = 1
		ring.BorderSizePixel = 0
		ring.ZIndex = zIndex
		local c = Instance.new("UICorner")
		c.CornerRadius = cornerRadius or UDim.new(1, 0)
		c.Parent = ring
		local s = Instance.new("UIStroke")
		s.Color = color
		s.Thickness = strokeThickness
		s.Parent = ring
		ring.Parent = parent
		return ring
	end

	function Icons.Create(nameOrAsset: string?, size: number, color: Color3, zIndex: number?): GuiObject
		local z = zIndex or 5
		local container = Instance.new("Frame")
		container.Name = "Icon"
		container.Size = UDim2.fromOffset(size, size)
		container.BackgroundTransparency = 1
		container.BorderSizePixel = 0
		container.ZIndex = z

		if not nameOrAsset or nameOrAsset == "" then
			return container
		end

		-- 1. Direct Roblox asset URL / ID
		if string.find(nameOrAsset, "rbxassetid://", 1, true)
			or string.find(nameOrAsset, "rbxasset://", 1, true)
			or string.find(nameOrAsset, "http", 1, true)
		then
			local img = Instance.new("ImageLabel")
			img.Name = "Image"
			img.Size = UDim2.fromScale(1, 1)
			img.BackgroundTransparency = 1
			img.Image = nameOrAsset
			img.ImageColor3 = color
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = z
			img.Parent = container
			return container
		end

		local key = string.lower(nameOrAsset)

		-- 2. User-registered custom asset
		if customAssets[key] then
			local img = Instance.new("ImageLabel")
			img.Name = "Image"
			img.Size = UDim2.fromScale(1, 1)
			img.BackgroundTransparency = 1
			img.Image = customAssets[key]
			img.ImageColor3 = color
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = z
			img.Parent = container
			return container
		end

		-- 3. Crisp 100% pure-Roblox geometric vector primitives (guaranteed sharp on Windows/Mac/iOS/Android)
		local stroke = math.max(1.5, math.floor(size * 0.11 + 0.5))

		if key == "vesper" or key == "vesper-logo" then
			-- Official Vesper Concept B Logo: Two sleek intersecting V blades (left crisp white, right Accent sky-blue)
			-- cradling a sharp 4-point Evening Star spark!
			local accentColor = Color3.fromRGB(56, 189, 248)
			local whiteColor = Color3.fromRGB(248, 250, 252)
			-- If caller passed a custom accent color, use it on the right blade; if neutral/white, keep signature Arctic Sky Blue
			if color ~= whiteColor and color ~= Color3.fromRGB(241, 245, 249) and color ~= Color3.fromRGB(255, 255, 255) then
				accentColor = color
			end

			local bladeW = math.max(2.5, math.floor(size * 0.17 + 0.5))
			local bladeH = math.max(10, math.floor(size * 0.78 + 0.5))

			-- Left crisp white blade (angled down-right)
			local leftBlade = makeBar(
				container,
				UDim2.fromOffset(bladeW, bladeH),
				UDim2.fromScale(0.34, 0.50),
				-26,
				whiteColor,
				z + 1,
				UDim.new(0, math.max(1, math.floor(bladeW * 0.35)))
			)
			leftBlade.Name = "VesperLeftBlade"

			-- Right luminous Accent sky-blue blade (angled down-left, overlapping cleanly at bottom apex)
			local rightBlade = makeBar(
				container,
				UDim2.fromOffset(bladeW, bladeH),
				UDim2.fromScale(0.64, 0.52),
				26,
				accentColor,
				z + 2,
				UDim.new(0, math.max(1, math.floor(bladeW * 0.35)))
			)
			rightBlade.Name = "VesperAccentBlade"

			-- Crisp 4-point Evening Star spark hovering cleanly in the V's upper cradle
			local sparkMajor = math.max(5, math.floor(size * 0.32 + 0.5))
			local sparkMinor = math.max(1.5, math.floor(size * 0.09 + 0.5))
			local sparkCore = math.max(3, math.floor(size * 0.14 + 0.5))
			local s1 = makeBar(container, UDim2.fromOffset(sparkMinor, sparkMajor), UDim2.fromScale(0.50, 0.25), 0, whiteColor, z + 3)
			s1.Name = "VesperSparkV"
			local s2 = makeBar(container, UDim2.fromOffset(sparkMajor, sparkMinor), UDim2.fromScale(0.50, 0.25), 0, whiteColor, z + 3)
			s2.Name = "VesperSparkH"
			local s3 = makeBar(container, UDim2.fromOffset(sparkCore, sparkCore), UDim2.fromScale(0.50, 0.25), 45, whiteColor, z + 3, UDim.new(0, 1))
			s3.Name = "VesperSparkCore"
			return container

		elseif key == "spark" or key == "star" or key == "combat" then
			-- Razor-sharp 4-point starburst diamond (vertical + horizontal tapered needles + center diamond)
			local major = math.max(8, math.floor(size * 0.88))
			local minor = math.max(3, math.floor(size * 0.24))
			local core = math.max(5, math.floor(size * 0.36))
			makeBar(container, UDim2.fromOffset(minor, major), UDim2.fromScale(0.5, 0.5), 0, color, z)
			makeBar(container, UDim2.fromOffset(major, minor), UDim2.fromScale(0.5, 0.5), 0, color, z)
			makeBar(container, UDim2.fromOffset(core, core), UDim2.fromScale(0.5, 0.5), 45, color, z, UDim.new(0, 2))
			return container

		elseif key == "home" then
			-- Clean minimalist house (pitched roof + walls + doorway)
			local roofArm = math.max(5, math.floor(size * 0.52))
			makeBar(container, UDim2.fromOffset(roofArm, stroke), UDim2.fromScale(0.32, 0.32), -42, color, z)
			makeBar(container, UDim2.fromOffset(roofArm, stroke), UDim2.fromScale(0.68, 0.32), 42, color, z)
			local wallH = math.max(5, math.floor(size * 0.44))
			makeBar(container, UDim2.fromOffset(stroke, wallH), UDim2.fromScale(0.24, 0.64), 0, color, z)
			makeBar(container, UDim2.fromOffset(stroke, wallH), UDim2.fromScale(0.76, 0.64), 0, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.58), stroke), UDim2.fromScale(0.5, 0.84), 0, color, z)
			return container

		elseif key == "sliders" then
			-- Crisp 3-track equalizer with knobs
			local w = math.max(8, math.floor(size * 0.80))
			local s = math.max(1.3, math.floor(size * 0.09 + 0.5))
			local knob = math.max(3.5, math.floor(size * 0.22 + 0.5))
			makeBar(container, UDim2.fromOffset(w, s), UDim2.fromScale(0.5, 0.22), 0, color, z)
			makeBar(container, UDim2.fromOffset(knob, knob), UDim2.fromScale(0.34, 0.22), 0, color, z + 1)
			makeBar(container, UDim2.fromOffset(w, s), UDim2.fromScale(0.5, 0.50), 0, color, z)
			makeBar(container, UDim2.fromOffset(knob, knob), UDim2.fromScale(0.68, 0.50), 0, color, z + 1)
			makeBar(container, UDim2.fromOffset(w, s), UDim2.fromScale(0.5, 0.78), 0, color, z)
			makeBar(container, UDim2.fromOffset(knob, knob), UDim2.fromScale(0.42, 0.78), 0, color, z + 1)
			return container

		elseif key == "eye" or key == "visuals" then
			-- Clean eye contour + pupil
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.86), math.floor(size * 0.52)), UDim2.fromScale(0.5, 0.5), stroke, color, z)
			local pupil = math.max(4, math.floor(size * 0.28))
			makeBar(container, UDim2.fromOffset(pupil, pupil), UDim2.fromScale(0.5, 0.5), 0, color, z + 1)
			return container

		elseif key == "settings" or key == "gear" or key == "wrench" then
			-- Crisp mechanical gear (ring + 4 crossing spokes -> 8 teeth + center ring)
			local toothLen = math.max(9, math.floor(size * 0.84))
			local toothW = math.max(2, math.floor(size * 0.16))
			for _, angle in ipairs({ 0, 45, 90, 135 }) do
				makeBar(container, UDim2.fromOffset(toothW, toothLen), UDim2.fromScale(0.5, 0.5), angle, color, z, UDim.new(0, 1))
			end
			local bodySize = math.max(7, math.floor(size * 0.56))
			makeBar(container, UDim2.fromOffset(bodySize, bodySize), UDim2.fromScale(0.5, 0.5), 0, color, z + 1)
			local innerRing = math.max(4, math.floor(size * 0.30))
			makeRing(container, UDim2.fromOffset(innerRing, innerRing), UDim2.fromScale(0.5, 0.5), math.max(1.5, stroke), Color3.fromRGB(255, 255, 255), z + 2)
			-- Mark inner dot with special tag so Icons.SetColor preserves center contrast or uses ring cutout cleanly
			-- Even cleaner: build settings as pure hollow ring + 6 outer radial pips!
			for _, child in ipairs(container:GetChildren()) do
				child:Destroy()
			end
			local outer = math.max(7, math.floor(size * 0.54))
			makeRing(container, UDim2.fromOffset(outer, outer), UDim2.fromScale(0.5, 0.5), stroke, color, z + 1)
			local pip = math.max(2, math.floor(size * 0.16))
			local rad = 0.39
			for i = 0, 5 do
				local a = math.rad(i * 60)
				makeBar(
					container,
					UDim2.fromOffset(pip, pip),
					UDim2.fromScale(0.5 + math.cos(a) * rad, 0.5 + math.sin(a) * rad),
					0,
					color,
					z
				)
			end
			return container

		elseif key == "bolt" or key == "zap" or key == "flame" then
			-- Crisp geometric lightning bolt (zero OS emoji!)
			local barW = math.max(2, math.floor(size * 0.15))
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.44), barW), UDim2.fromScale(0.42, 0.30), -52, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.42), barW), UDim2.fromScale(0.50, 0.50), 0, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.44), barW), UDim2.fromScale(0.58, 0.70), -52, color, z)
			return container

		elseif key == "palette" or key == "theme" then
			-- Clean palette ring + 3 accent dots
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.80), math.floor(size * 0.80)), UDim2.fromScale(0.5, 0.5), stroke, color, z)
			local d = math.max(2.5, math.floor(size * 0.16))
			makeBar(container, UDim2.fromOffset(d, d), UDim2.fromScale(0.36, 0.40), 0, color, z + 1)
			makeBar(container, UDim2.fromOffset(d, d), UDim2.fromScale(0.62, 0.38), 0, color, z + 1)
			makeBar(container, UDim2.fromOffset(d, d), UDim2.fromScale(0.46, 0.64), 0, color, z + 1)
			return container

		elseif key == "key" then
			-- Clean key (circular bow + shaft + 2 teeth)
			local bow = math.max(5, math.floor(size * 0.40))
			makeRing(container, UDim2.fromOffset(bow, bow), UDim2.fromScale(0.30, 0.50), stroke, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.44), stroke), UDim2.fromScale(0.68, 0.50), 0, color, z)
			makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.22)), UDim2.fromScale(0.84, 0.60), 0, color, z)
			makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.18)), UDim2.fromScale(0.68, 0.58), 0, color, z)
			return container

		elseif key == "globe" or key == "target" or key == "compass" then
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.82), math.floor(size * 0.82)), UDim2.fromScale(0.5, 0.5), stroke, color, z)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.40), math.floor(size * 0.82)), UDim2.fromScale(0.5, 0.5), math.max(1.2, stroke * 0.85), color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.78), math.max(1.2, stroke * 0.85)), UDim2.fromScale(0.5, 0.5), 0, color, z)
			return container

		elseif key == "config" or key == "layers" or key == "folder" or key == "box" then
			local w = math.floor(size * 0.58)
			local h = math.floor(size * 0.58)
			local r = UDim.new(0, 3)
			makeRing(container, UDim2.fromOffset(w, h), UDim2.fromScale(0.40, 0.42), stroke, color, z, r)
			makeRing(container, UDim2.fromOffset(w, h), UDim2.fromScale(0.62, 0.60), stroke, color, z + 1, r)
			return container

		elseif key == "save" then
			makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.48)), UDim2.fromScale(0.5, 0.36), 0, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.30), stroke), UDim2.fromScale(0.40, 0.54), 45, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.30), stroke), UDim2.fromScale(0.60, 0.54), -45, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.72), stroke), UDim2.fromScale(0.5, 0.82), 0, color, z)
			return container

		elseif key == "lock" or key == "shield" then
			local r = UDim.new(0, 3)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.44), math.floor(size * 0.42)), UDim2.fromScale(0.5, 0.32), stroke, color, z)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.68), math.floor(size * 0.48)), UDim2.fromScale(0.5, 0.66), stroke, color, z + 1, r)
			return container

		elseif key == "user" or key == "player" then
			local head = math.max(4, math.floor(size * 0.34))
			makeRing(container, UDim2.fromOffset(head, head), UDim2.fromScale(0.5, 0.32), stroke, color, z)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.66), math.floor(size * 0.34)), UDim2.fromScale(0.5, 0.74), stroke, color, z)
			return container

		elseif key == "info" then
			local dot = math.max(2, math.floor(size * 0.17))
			makeBar(container, UDim2.fromOffset(dot, dot), UDim2.fromScale(0.5, 0.25), 0, color, z)
			makeBar(container, UDim2.fromOffset(dot, math.floor(size * 0.44)), UDim2.fromScale(0.5, 0.63), 0, color, z)
			return container

		elseif key == "warning" then
			local dot = math.max(2, math.floor(size * 0.17))
			makeBar(container, UDim2.fromOffset(dot, math.floor(size * 0.44)), UDim2.fromScale(0.5, 0.38), 0, color, z)
			makeBar(container, UDim2.fromOffset(dot, dot), UDim2.fromScale(0.5, 0.76), 0, color, z)
			return container

		elseif key == "close" or key == "x" or key == "error" then
			local len = math.floor(size * 0.66)
			makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.5), 45, color, z)
			makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.5), -45, color, z)
			return container

		elseif key == "minimize" or key == "minus" then
			local len = math.floor(size * 0.60)
			makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.52), 0, color, z)
			return container

		elseif key == "plus" or key == "add" then
			local len = math.floor(size * 0.62)
			makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.5), 0, color, z)
			makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.5), 90, color, z)
			return container

		elseif key == "chevron" or key == "chevron-down" then
			local arm = math.max(4, math.floor(size * 0.44))
			makeBar(container, UDim2.fromOffset(arm, stroke), UDim2.fromScale(0.37, 0.52), 45, color, z)
			makeBar(container, UDim2.fromOffset(arm, stroke), UDim2.fromScale(0.63, 0.52), -45, color, z)
			return container

		elseif key == "chevron-right" then
			local arm = math.max(4, math.floor(size * 0.44))
			makeBar(container, UDim2.fromOffset(arm, stroke), UDim2.fromScale(0.52, 0.37), 45, color, z)
			makeBar(container, UDim2.fromOffset(arm, stroke), UDim2.fromScale(0.52, 0.63), -45, color, z)
			return container

		elseif key == "check-vector" or key == "check" or key == "success" then
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.34), stroke), UDim2.fromScale(0.32, 0.58), 45, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.58), stroke), UDim2.fromScale(0.58, 0.48), -45, color, z)
			return container

		elseif key == "search-vector" or key == "search" then
			local ringSize = math.floor(size * 0.56)
			makeRing(container, UDim2.fromOffset(ringSize, ringSize), UDim2.fromScale(0.42, 0.42), stroke, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.34), stroke), UDim2.fromScale(0.74, 0.74), 45, color, z)
			return container

		elseif key == "grid" then
			local cell = math.floor(size * 0.34)
			local r = UDim.new(0, 2)
			makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.28, 0.28), stroke, color, z, r)
			makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.72, 0.28), stroke, color, z, r)
			makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.28, 0.72), stroke, color, z, r)
			makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.72, 0.72), stroke, color, z, r)
			return container

		elseif key == "menu" then
			local len = math.floor(size * 0.68)
			makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.28), 0, color, z)
			makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.50), 0, color, z)
			makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.72), 0, color, z)
			return container

		elseif key == "calendar" or key == "events" then
			-- Clean calendar box with header bar & two top rings
			local r = UDim.new(0, 2)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.78), math.floor(size * 0.72)), UDim2.fromScale(0.5, 0.56), stroke, color, z, r)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.74), stroke), UDim2.fromScale(0.5, 0.40), 0, color, z)
			makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.22)), UDim2.fromScale(0.32, 0.20), 0, color, z)
			makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.22)), UDim2.fromScale(0.68, 0.20), 0, color, z)
			return container

		elseif key == "gift" then
			-- Clean gift box with vertical ribbon & bow loops
			local r = UDim.new(0, 2)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.76), math.floor(size * 0.62)), UDim2.fromScale(0.5, 0.60), stroke, color, z, r)
			makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.62)), UDim2.fromScale(0.5, 0.60), 0, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.80), stroke), UDim2.fromScale(0.5, 0.46), 0, color, z)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.26), math.floor(size * 0.22)), UDim2.fromScale(0.38, 0.22), stroke, color, z)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.26), math.floor(size * 0.22)), UDim2.fromScale(0.62, 0.22), stroke, color, z)
			return container

		elseif key == "snowflake" or key == "snow" then
			-- Crisp 6-spoke snowflake star
			local len = math.max(9, math.floor(size * 0.84))
			local s = math.max(1.3, stroke * 0.9)
			makeBar(container, UDim2.fromOffset(len, s), UDim2.fromScale(0.5, 0.5), 0, color, z)
			makeBar(container, UDim2.fromOffset(len, s), UDim2.fromScale(0.5, 0.5), 60, color, z)
			makeBar(container, UDim2.fromOffset(len, s), UDim2.fromScale(0.5, 0.5), -60, color, z)
			return container

		elseif key == "collapse" then
			-- 4 inward corner chevrons (exact match to topbar collapse button in reference!)
			local arm = math.max(3.5, math.floor(size * 0.28))
			local s = math.max(1.3, stroke * 0.9)
			makeBar(container, UDim2.fromOffset(arm, s), UDim2.fromScale(0.30, 0.36), 0, color, z)
			makeBar(container, UDim2.fromOffset(s, arm), UDim2.fromScale(0.36, 0.30), 0, color, z)
			makeBar(container, UDim2.fromOffset(arm, s), UDim2.fromScale(0.70, 0.36), 0, color, z)
			makeBar(container, UDim2.fromOffset(s, arm), UDim2.fromScale(0.64, 0.30), 0, color, z)
			makeBar(container, UDim2.fromOffset(arm, s), UDim2.fromScale(0.30, 0.64), 0, color, z)
			makeBar(container, UDim2.fromOffset(s, arm), UDim2.fromScale(0.36, 0.70), 0, color, z)
			makeBar(container, UDim2.fromOffset(arm, s), UDim2.fromScale(0.70, 0.64), 0, color, z)
			makeBar(container, UDim2.fromOffset(s, arm), UDim2.fromScale(0.64, 0.70), 0, color, z)
			return container

		elseif key == "moon" or key == "crescent" then
			-- Clean crescent moon ring + inner accent
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.80), math.floor(size * 0.80)), UDim2.fromScale(0.5, 0.5), math.max(2, stroke * 1.2), color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.26), math.floor(size * 0.26)), UDim2.fromScale(0.68, 0.34), 45, color, z + 1)
			return container

		elseif key == "changelog" or key == "file" or key == "doc" then
			local r = UDim.new(0, 2)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.68), math.floor(size * 0.82)), UDim2.fromScale(0.5, 0.5), stroke, color, z, r)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.38), math.max(1.2, stroke * 0.8)), UDim2.fromScale(0.5, 0.36), 0, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.38), math.max(1.2, stroke * 0.8)), UDim2.fromScale(0.5, 0.52), 0, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.26), math.max(1.2, stroke * 0.8)), UDim2.fromScale(0.44, 0.68), 0, color, z)
			return container

		elseif key == "webhook" or key == "chat" or key == "message" then
			local r = UDim.new(0, 3)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.78), math.floor(size * 0.62)), UDim2.fromScale(0.5, 0.44), stroke, color, z, r)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.24), stroke), UDim2.fromScale(0.32, 0.80), -35, color, z)
			return container

		elseif key == "map" or key == "teleport" then
			local r = UDim.new(0, 2)
			makeRing(container, UDim2.fromOffset(math.floor(size * 0.80), math.floor(size * 0.66)), UDim2.fromScale(0.5, 0.5), stroke, color, z, r)
			makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.62)), UDim2.fromScale(0.38, 0.5), 0, color, z)
			makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.62)), UDim2.fromScale(0.62, 0.5), 0, color, z)
			return container

		elseif key == "resize" then
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.68), 1.5), UDim2.fromScale(0.52, 0.52), -45, color, z)
			makeBar(container, UDim2.fromOffset(math.floor(size * 0.38), 1.5), UDim2.fromScale(0.68, 0.68), -45, color, z)
			return container
		end

		-- Fallback for unknown icon name: clean 4-square grid vector (never renders a tofu box!)
		local cell = math.floor(size * 0.32)
		local r = UDim.new(0, 2)
		makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.29, 0.29), stroke, color, z, r)
		makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.71, 0.29), stroke, color, z, r)
		makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.29, 0.71), stroke, color, z, r)
		makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.71, 0.71), stroke, color, z, r)
		return container
	end

	function Icons.SetColor(iconContainer: Instance, color: Color3)
		for _, child in ipairs(iconContainer:GetDescendants()) do
			if child.Name == "VesperAccentBlade" and child:IsA("Frame") then
				child.BackgroundColor3 = color
			elseif child.Name == "VesperLeftBlade" or child.Name == "VesperSparkV" or child.Name == "VesperSparkH" or child.Name == "VesperSparkCore" then
				-- Keep Logo B's crisp white left blade & evening star spark bright
			elseif child:IsA("ImageLabel") then
				child.ImageColor3 = color
			elseif child:IsA("TextLabel") then
				child.TextColor3 = color
			elseif child:IsA("UIStroke") then
				child.Color = color
			elseif child:IsA("Frame") and child.BackgroundTransparency < 1 then
				child.BackgroundColor3 = color
			end
		end
	end

	return Icons
end

-- === Module: Core/Maid ===
__VESPER_MODULES["Core/Maid"] = function()
	-- VesperUI :: Core/Maid.lua
	-- Lifecycle manager for RBXScriptConnections, Signals, Instances, Tweens, and cleanup callbacks.

	local Maid = {}
	Maid.__index = Maid

	function Maid.new()
		return setmetatable({
			_tasks = {},
			_destroyed = false,
		}, Maid)
	end

	local function cleanupTask(taskItem: any)
		local t = typeof(taskItem)
		if t == "RBXScriptConnection" then
			if taskItem.Connected then
				taskItem:Disconnect()
			end
		elseif t == "Instance" then
			if taskItem.Parent ~= nil then
				pcall(function()
					taskItem:Destroy()
				end)
			end
		elseif t == "function" then
			pcall(taskItem)
		elseif t == "table" then
			if type(taskItem.Disconnect) == "function" then
				pcall(function()
					taskItem:Disconnect()
				end)
			elseif type(taskItem.Destroy) == "function" then
				pcall(function()
					taskItem:Destroy()
				end)
			elseif type(taskItem.Cancel) == "function" then
				pcall(function()
					taskItem:Cancel()
				end)
			end
		end
	end

	function Maid:GiveTask(taskItem: any)
		if taskItem == nil then
			return nil
		end
		if self._destroyed then
			cleanupTask(taskItem)
			return nil
		end
		table.insert(self._tasks, taskItem)
		return taskItem
	end

	function Maid:Add(key: string, taskItem: any)
		if self._tasks[key] ~= nil then
			cleanupTask(self._tasks[key])
		end
		if self._destroyed then
			if taskItem ~= nil then
				cleanupTask(taskItem)
			end
			return nil
		end
		self._tasks[key] = taskItem
		return taskItem
	end

	function Maid:DoCleaning()
		local tasks = self._tasks
		for key, item in pairs(tasks) do
			tasks[key] = nil
			cleanupTask(item)
		end
	end

	function Maid:Destroy()
		if self._destroyed then
			return
		end
		self._destroyed = true
		self:DoCleaning()
	end

	return Maid
end

-- === Module: Core/Normalize ===
__VESPER_MODULES["Core/Normalize"] = function()
	-- VesperUI :: Core/Normalize.lua
	-- Universal option normalizer supporting BOTH Luna/Rayfield syntax (Name, CurrentValue, Range, Options,
	-- CurrentOption, MultipleOptions, Color, CurrentBind) AND Fluent/WindUI syntax (Title, Default, Min/Max,
	-- Values, Multi), plus crash-proof pcall callback wrapping.

	local Normalize = {}

	function Normalize.SafeCallback(label: string, fn: ((...any) -> ...any)?): ((...any) -> ())?
		if type(fn) ~= "function" then
			return nil
		end
		return function(...)
			local ok, err = pcall(fn, ...)
			if not ok then
				warn(string.format("[VesperUI] Callback error in '%s': %s", tostring(label), tostring(err)))
			end
		end
	end

	function Normalize.Title(opts: { [string]: any }, fallback: string): string
		return opts.Title or opts.Name or fallback
	end

	function Normalize.Description(opts: { [string]: any }): string
		return opts.Description or opts.Subtitle or opts.SubTitle or ""
	end

	function Normalize.Button(opts: { [string]: any }?)
		local o = opts or {}
		local title = Normalize.Title(o, "Button")
		return {
			Title = title,
			Description = Normalize.Description(o),
			Variant = o.Variant or "Default",
			Icon = o.Icon,
			Tooltip = o.Tooltip,
			Locked = o.Locked,
			FullWidth = o.FullWidth,
			Column = o.Column,
			Callback = Normalize.SafeCallback(title, o.Callback),
		}
	end

	function Normalize.Toggle(opts: { [string]: any }?)
		local o = opts or {}
		local title = Normalize.Title(o, "Toggle")
		local defaultVal = if o.Default ~= nil then o.Default else o.CurrentValue
		return {
			Title = title,
			Description = Normalize.Description(o),
			Default = defaultVal == true,
			Flag = o.Flag,
			Tooltip = o.Tooltip,
			Locked = o.Locked,
			FullWidth = o.FullWidth,
			Column = o.Column,
			Callback = Normalize.SafeCallback(title, o.Callback),
		}
	end

	function Normalize.Slider(opts: { [string]: any }?)
		local o = opts or {}
		local title = Normalize.Title(o, "Slider")
		local minVal = o.Min
		local maxVal = o.Max
		if type(o.Range) == "table" then
			minVal = minVal or o.Range[1]
			maxVal = maxVal or o.Range[2]
		end
		minVal = minVal or 0
		maxVal = maxVal or 100
		local defaultVal = if o.Default ~= nil then o.Default else o.CurrentValue
		if defaultVal == nil then
			defaultVal = minVal
		end
		return {
			Title = title,
			Description = Normalize.Description(o),
			Min = minVal,
			Max = maxVal,
			Default = defaultVal,
			Increment = o.Increment or o.Step or 1,
			Suffix = o.Suffix or o.SuffixName or "",
			Flag = o.Flag,
			Tooltip = o.Tooltip,
			FullWidth = o.FullWidth,
			Column = o.Column,
			Callback = Normalize.SafeCallback(title, o.Callback),
		}
	end

	function Normalize.Dropdown(opts: { [string]: any }?)
		local o = opts or {}
		local title = Normalize.Title(o, "Dropdown")
		local values = o.Values or o.Options or {}
		local multi = if o.Multi ~= nil then o.Multi else (o.MultipleOptions == true)
		local defaultVal = if o.Default ~= nil then o.Default else o.CurrentOption
		-- Rayfield sometimes passes CurrentOption = {"Item"} even for single select
		if not multi and type(defaultVal) == "table" then
			defaultVal = defaultVal[1]
		end
		return {
			Title = title,
			Description = Normalize.Description(o),
			Values = values,
			Default = defaultVal,
			Multi = multi,
			AllowNull = o.AllowNull,
			Searchable = o.Searchable,
			MaxVisible = o.MaxVisible,
			Opened = o.Opened,
			Flag = o.Flag,
			Tooltip = o.Tooltip,
			FullWidth = o.FullWidth,
			Column = o.Column,
			Callback = Normalize.SafeCallback(title, o.Callback),
		}
	end

	function Normalize.Input(opts: { [string]: any }?)
		local o = opts or {}
		local title = Normalize.Title(o, "Input")
		local defaultVal = if o.Default ~= nil then o.Default else o.CurrentValue
		return {
			Title = title,
			Description = Normalize.Description(o),
			Default = defaultVal or "",
			Placeholder = o.Placeholder or o.PlaceholderText or "Type here...",
			Numeric = o.Numeric == true,
			Finished = if o.Finished ~= nil then o.Finished else (o.RemoveTextAfterFocusLost == true),
			Flag = o.Flag,
			Tooltip = o.Tooltip,
			FullWidth = o.FullWidth,
			Column = o.Column,
			Callback = Normalize.SafeCallback(title, o.Callback),
		}
	end

	function Normalize.Keybind(opts: { [string]: any }?)
		local o = opts or {}
		local title = Normalize.Title(o, "Keybind")
		local defaultKey = o.Default or o.CurrentKeybind or o.CurrentBind
		local mode = o.Mode
		if not mode then
			mode = if o.HoldToInteract then "Hold" else "Toggle"
		end
		return {
			Title = title,
			Description = Normalize.Description(o),
			Default = defaultKey,
			Mode = mode,
			Flag = o.Flag,
			Tooltip = o.Tooltip,
			FullWidth = o.FullWidth,
			Column = o.Column,
			Callback = Normalize.SafeCallback(title, o.Callback),
			ChangedCallback = Normalize.SafeCallback(title .. " (Changed)", o.ChangedCallback or o.OnChanged),
		}
	end

	function Normalize.ColorPicker(opts: { [string]: any }?)
		local o = opts or {}
		local title = Normalize.Title(o, "Color Picker")
		return {
			Title = title,
			Description = Normalize.Description(o),
			Default = o.Default or o.Color,
			Transparency = o.Transparency,
			AllowAlpha = o.AllowAlpha,
			Expanded = o.Expanded,
			Flag = o.Flag,
			Tooltip = o.Tooltip,
			FullWidth = o.FullWidth,
			Column = o.Column,
			Callback = Normalize.SafeCallback(title, o.Callback),
		}
	end

	function Normalize.Paragraph(opts: { [string]: any }?)
		local o = opts or {}
		return {
			Title = Normalize.Title(o, "Information"),
			Content = o.Content or o.Text or o.Description or "",
			Icon = o.Icon,
			Accent = o.Accent,
			Badge = o.Badge,
			FullWidth = o.FullWidth,
			Column = o.Column,
		}
	end

	function Normalize.Tab(opts: (string | { [string]: any })?)
		if type(opts) == "string" then
			return { Title = opts }
		end
		local o = opts or {}
		return {
			Title = Normalize.Title(o, "Tab"),
			Icon = o.Icon,
			Columns = o.Columns,
		}
	end

	function Normalize.Section(opts: (string | { [string]: any })?)
		if type(opts) == "string" then
			return { Title = opts }
		end
		local o = opts or {}
		return {
			Title = Normalize.Title(o, "Section"),
			Icon = o.Icon,
			Collapsible = o.Collapsible,
			Opened = o.Opened,
			Columns = o.Columns,
		}
	end

	function Normalize.Notify(opts: { [string]: any }?)
		local o = opts or {}
		return {
			Title = Normalize.Title(o, "Notification"),
			Content = o.Content or o.Text or o.Description or "",
			Duration = o.Duration or 4.0,
			Type = o.Type or "Info",
			Icon = o.Icon or o.Image,
		}
	end

	function Normalize.Window(opts: { [string]: any }?)
		local o = opts or {}
		local splash = o.Splash
		if splash == nil and o.LoadingEnabled then
			splash = {
				Title = o.LoadingTitle or o.Name or o.Title or "Vesper",
				SubTitle = o.LoadingSubtitle or "Preparing workspace...",
				Icon = o.Icon or "vesper",
			}
		end

		local keySys = o.KeySystem
		if type(keySys) == "boolean" and keySys and type(o.KeySettings) == "table" then
			local ks = o.KeySettings
			keySys = {
				Title = ks.Title or o.Name or o.Title or "Vesper Access",
				SubTitle = ks.Subtitle or ks.SubTitle or "Enter your access key",
				Note = ks.Note or "",
				Keys = ks.Key or ks.Keys,
				Verify = ks.Verify,
				KeyLink = ks.KeyLink or ks.Link,
				SaveKey = ks.SaveKey,
				FileName = ks.FileName,
			}
		elseif type(keySys) == "boolean" then
			keySys = nil
		end

		local toggleKey = o.ToggleKey or o.Bind
		if type(toggleKey) == "string" then
			local ok, kc = pcall(function()
				return (Enum.KeyCode :: any)[toggleKey]
			end)
			if ok and kc then
				toggleKey = kc
			else
				toggleKey = nil
			end
		end

		return {
			Title = Normalize.Title(o, "Vesper"),
			SubTitle = Normalize.Description(o),
			Invite = o.Invite or o.Link or "",
			Version = o.Version or "",
			UserTitle = o.UserTitle or o.Tier or "",
			UserSubtitle = o.UserSubtitle or o.Plan or "",
			Icon = o.Icon,
			Size = o.Size,
			MinSize = o.MinSize,
			SidebarWidth = o.SidebarWidth,
			Theme = o.Theme,
			ToggleKey = toggleKey,
			ShowSearch = o.ShowSearch,
			ShowMobileToggle = o.ShowMobileToggle,
			DefaultConfigsTab = o.DefaultConfigsTab,
			Transparency = o.Transparency,
			Resizable = o.Resizable,
			Splash = splash,
			KeySystem = keySys,
			ConfigurationSaving = o.ConfigurationSaving,
		}
	end

	return Normalize
end

-- === Module: Core/Services ===
__VESPER_MODULES["Core/Services"] = function()
	-- VesperUI :: Core/Services.lua
	-- Safe Roblox service resolver and cross-environment helpers (Studio + standalone).

	local Services = {}

	local cloneref = (type(cloneref) == "function" and cloneref) or function(obj)
		return obj
	end

	local function getService(name: string)
		return cloneref(game:GetService(name))
	end

	Services.Players = getService("Players")
	Services.RunService = getService("RunService")
	Services.TweenService = getService("TweenService")
	Services.UserInputService = getService("UserInputService")
	Services.HttpService = getService("HttpService")
	Services.CoreGui = getService("CoreGui")
	Services.TextService = getService("TextService")
	Services.GuiService = getService("GuiService")
	Services.Workspace = getService("Workspace")

	function Services.GetLocalPlayer()
		return Services.Players.LocalPlayer
	end

	function Services.GetGuiParent(): Instance
		if type(gethui) == "function" then
			local ok, hui = pcall(gethui)
			if ok and typeof(hui) == "Instance" then
				return hui
			end
		end

		local okCore, coreAccessible = pcall(function()
			local probe = Instance.new("Folder")
			probe.Name = "__VesperProbe"
			probe.Parent = Services.CoreGui
			probe:Destroy()
			return true
		end)
		if okCore and coreAccessible then
			return Services.CoreGui
		end

		local player = Services.Players.LocalPlayer
		if player then
			return player:WaitForChild("PlayerGui")
		end

		return Services.CoreGui
	end

	function Services.IsMobile(): boolean
		local uis = Services.UserInputService
		return uis.TouchEnabled and not uis.KeyboardEnabled
	end

	function Services.HasTouch(): boolean
		return Services.UserInputService.TouchEnabled
	end

	function Services.SetClipboard(text: string): boolean
		local fn = (type(setclipboard) == "function" and setclipboard)
			or (type(toclipboard) == "function" and toclipboard)
			or nil
		if fn then
			local ok = pcall(fn, tostring(text))
			return ok
		end
		return false
	end

	function Services.GetViewportSize(): Vector2
		local cam = Services.Workspace.CurrentCamera
		if cam then
			return cam.ViewportSize
		end
		return Vector2.new(1280, 720)
	end

	return Services
end

-- === Module: Core/Signal ===
__VESPER_MODULES["Core/Signal"] = function()
	-- VesperUI :: Core/Signal.lua
	-- Lightweight, zero-leak RBXScriptSignal-compatible event dispatcher.

	local Signal = {}
	Signal.__index = Signal

	local Connection = {}
	Connection.__index = Connection

	function Connection.new(signal, fn)
		return setmetatable({
			_signal = signal,
			_fn = fn,
			Connected = true,
		}, Connection)
	end

	function Connection:Disconnect()
		if not self.Connected then
			return
		end
		self.Connected = false
		local sig = self._signal
		if sig and sig._connections then
			for i = #sig._connections, 1, -1 do
				if sig._connections[i] == self then
					table.remove(sig._connections, i)
					break
				end
			end
		end
		self._signal = nil
		self._fn = nil
	end

	function Signal.new()
		return setmetatable({
			_connections = {},
		}, Signal)
	end

	function Signal:Connect(fn)
		local conn = Connection.new(self, fn)
		table.insert(self._connections, conn)
		return conn
	end

	function Signal:Once(fn)
		local conn
		conn = self:Connect(function(...)
			conn:Disconnect()
			fn(...)
		end)
		return conn
	end

	function Signal:Fire(...)
		local snapshot = table.clone(self._connections)
		for _, conn in ipairs(snapshot) do
			if conn.Connected and conn._fn then
				task.spawn(conn._fn, ...)
			end
		end
	end

	function Signal:Wait()
		local running = coroutine.running()
		local conn
		conn = self:Connect(function(...)
			conn:Disconnect()
			task.spawn(running, ...)
		end)
		return coroutine.yield()
	end

	function Signal:Destroy()
		for i = #self._connections, 1, -1 do
			self._connections[i].Connected = false
			self._connections[i]._signal = nil
			self._connections[i]._fn = nil
			self._connections[i] = nil
		end
	end

	return Signal
end

-- === Module: Systems/ConfigManager ===
__VESPER_MODULES["Systems/ConfigManager"] = function()
	-- VesperUI :: Systems/ConfigManager.lua
	-- JSON preset persistence with automatic Executor FS detection + graceful Roblox Studio in-memory fallback.

	local Services = __vesper_require("Core/Services")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local HttpService = Services.HttpService

	local ConfigManager = {}
	ConfigManager.__index = ConfigManager

	local function hasFileSystem(): boolean
		return type(writefile) == "function"
			and type(readfile) == "function"
			and type(isfile) == "function"
			and type(isfolder) == "function"
			and type(makefolder) == "function"
			and type(listfiles) == "function"
	end

	function ConfigManager.new(folderName: string?, window: any)
		local self = setmetatable({}, ConfigManager)
		self.Folder = folderName or "VesperUI_Configs"
		self.Window = window
		self.IgnoredFlags = {}
		self.UseFileSystem = hasFileSystem()
		self._memoryStore = {}
		self._memoryAutoLoad = nil

		if self.UseFileSystem then
			self:_ensureFolder(self.Folder)
		end

		return self
	end

	function ConfigManager:_ensureFolder(path: string)
		if not self.UseFileSystem then
			return
		end
		local parts = string.split(path, "/")
		local current = ""
		for _, part in ipairs(parts) do
			if part ~= "" then
				current = if current == "" then part else (current .. "/" .. part)
				if not isfolder(current) then
					pcall(makefolder, current)
				end
			end
		end
	end

	function ConfigManager:_configPath(name: string): string
		local safe = string.gsub(name, "[^%w%-%_ ]", "")
		if safe == "" then
			safe = "default"
		end
		return self.Folder .. "/" .. safe .. ".json"
	end

	function ConfigManager:_autoLoadPath(): string
		return self.Folder .. "/_autoload.txt"
	end

	function ConfigManager:IgnoreFlag(flag: string)
		self.IgnoredFlags[flag] = true
	end

	function ConfigManager:ExportJSON(): string
		local payload: { [string]: any } = {
			__meta = {
				theme = ThemeManager.CurrentName,
				version = 1,
			},
			flags = {},
		}

		if self.Window and self.Window.Flags then
			for flag, control in pairs(self.Window.Flags) do
				if not self.IgnoredFlags[flag] and type(control.Serialize) == "function" then
					local ok, val = pcall(function()
						return control:Serialize()
					end)
					if ok then
						payload.flags[flag] = val
					end
				end
			end
		end

		return HttpService:JSONEncode(payload)
	end

	function ConfigManager:ImportJSON(jsonStr: string): (boolean, string?)
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(jsonStr)
		end)
		if not ok or type(decoded) ~= "table" then
			return false, "Invalid JSON config data."
		end

		if type(decoded.__meta) == "table" and type(decoded.__meta.theme) == "string" then
			if ThemeManager.Themes[decoded.__meta.theme] then
				ThemeManager.SetTheme(decoded.__meta.theme, false)
			end
		end

		local flagsData = decoded.flags or decoded
		if type(flagsData) == "table" and self.Window and self.Window.Flags then
			for flag, rawVal in pairs(flagsData) do
				if not self.IgnoredFlags[flag] then
					local control = self.Window.Flags[flag]
					if control and type(control.Deserialize) == "function" then
						pcall(function()
							control:Deserialize(rawVal)
						end)
					end
				end
			end
		end

		return true, nil
	end

	function ConfigManager:Save(name: string): (boolean, string)
		local trimmed = string.gsub(name or "", "^%s*(.-)%s*$", "%1")
		if trimmed == "" then
			return false, "Config name cannot be empty."
		end

		local json = self:ExportJSON()
		if self.UseFileSystem then
			self:_ensureFolder(self.Folder)
			local ok, err = pcall(writefile, self:_configPath(trimmed), json)
			if not ok then
				return false, "Write failed: " .. tostring(err)
			end
			return true, "Saved config '" .. trimmed .. "'."
		else
			self._memoryStore[trimmed] = json
			return true, "Saved '" .. trimmed .. "' (Studio session memory)."
		end
	end

	function ConfigManager:Load(name: string): (boolean, string)
		local trimmed = string.gsub(name or "", "^%s*(.-)%s*$", "%1")
		if trimmed == "" then
			return false, "Select a config to load."
		end

		local raw: string? = nil
		if self.UseFileSystem then
			local path = self:_configPath(trimmed)
			if not isfile(path) then
				return false, "Config '" .. trimmed .. "' not found."
			end
			local ok, data = pcall(readfile, path)
			if not ok then
				return false, "Read failed: " .. tostring(data)
			end
			raw = data
		else
			raw = self._memoryStore[trimmed]
			if not raw then
				return false, "Config '" .. trimmed .. "' not found."
			end
		end

		local ok, err = self:ImportJSON(raw :: string)
		if not ok then
			return false, err or "Failed to parse config."
		end
		return true, "Loaded config '" .. trimmed .. "'."
	end

	function ConfigManager:Delete(name: string): (boolean, string)
		local trimmed = string.gsub(name or "", "^%s*(.-)%s*$", "%1")
		if trimmed == "" then
			return false, "Select a config to delete."
		end

		if self.UseFileSystem then
			local path = self:_configPath(trimmed)
			if isfile(path) and type(delfile) == "function" then
				pcall(delfile, path)
				return true, "Deleted config '" .. trimmed .. "'."
			end
			return false, "Config '" .. trimmed .. "' does not exist."
		else
			if self._memoryStore[trimmed] then
				self._memoryStore[trimmed] = nil
				return true, "Deleted '" .. trimmed .. "'."
			end
			return false, "Config '" .. trimmed .. "' does not exist."
		end
	end

	function ConfigManager:List(): { string }
		local names = {}
		if self.UseFileSystem then
			self:_ensureFolder(self.Folder)
			local ok, files = pcall(listfiles, self.Folder)
			if ok and type(files) == "table" then
				for _, filePath in ipairs(files) do
					local fileName = string.match(filePath, "([^/\\]+)%.json$")
					if fileName then
						table.insert(names, fileName)
					end
				end
			end
		else
			for k in pairs(self._memoryStore) do
				table.insert(names, k)
			end
		end
		table.sort(names)
		return names
	end

	function ConfigManager:SetAutoLoad(name: string?): (boolean, string)
		if self.UseFileSystem then
			self:_ensureFolder(self.Folder)
			local path = self:_autoLoadPath()
			if not name or name == "" then
				if isfile(path) and type(delfile) == "function" then
					pcall(delfile, path)
				end
				return true, "Cleared auto-load config."
			end
			pcall(writefile, path, name)
			return true, "Set '" .. name .. "' to auto-load."
		else
			self._memoryAutoLoad = name
			return true, if name then ("Auto-load set to '" .. name .. "'.") else "Cleared auto-load."
		end
	end

	function ConfigManager:GetAutoLoad(): string?
		if self.UseFileSystem then
			local path = self:_autoLoadPath()
			if isfile(path) then
				local ok, val = pcall(readfile, path)
				if ok and type(val) == "string" and val ~= "" then
					return val
				end
			end
			return nil
		end
		return self._memoryAutoLoad
	end

	function ConfigManager:LoadAutoLoad(): boolean
		local target = self:GetAutoLoad()
		if target then
			local ok = self:Load(target)
			return ok
		end
		return false
	end

	-- Convenience builder to attach a complete Config Manager UI section to any Tab
	function ConfigManager:BuildSection(tab: any, column: ("Left" | "Right")?)
		local section = tab:AddSection({
			Title = "Configuration Presets",
			Icon = "config",
			Column = column or "Right",
		})

		local configName = ""
		local selectedConfig: string? = nil

		local nameInput = section:AddInput({
			Title = "Config Name",
			Description = "Name for creating or overwriting a preset",
			Placeholder = "e.g. legit, ranked, default",
			Callback = function(val)
				configName = val
			end,
		})

		local listDropdown = section:AddDropdown({
			Title = "Saved Configs",
			Description = if self.UseFileSystem then ("Folder: " .. self.Folder) else "Studio in-memory mode",
			Values = self:List(),
			AllowNull = true,
			Callback = function(val)
				selectedConfig = val
			end,
		})

		local function refreshList()
			listDropdown:Refresh(self:List(), false)
		end

		section:AddButton({
			Title = "Create / Save Config",
			Description = "Save current flags & theme to preset",
			Variant = "Primary",
			Icon = "save",
			Callback = function()
				local target = if configName ~= "" then configName else (selectedConfig or "default")
				local ok, msg = self:Save(target)
				refreshList()
				listDropdown:SetValue(target, true)
				selectedConfig = target
				nameInput:SetValue("", true)
				configName = ""
				if self.Window then
					self.Window:Notify({
						Title = if ok then "Config Saved" else "Save Error",
						Content = msg,
						Type = if ok then "Success" else "Danger",
					})
				end
			end,
		})

		section:AddButton({
			Title = "Load Selected Config",
			Description = "Apply all saved values from the selected preset",
			Callback = function()
				local ok, msg = self:Load(selectedConfig or "")
				if self.Window then
					self.Window:Notify({
						Title = if ok then "Config Loaded" else "Load Error",
						Content = msg,
						Type = if ok then "Success" else "Warning",
					})
				end
			end,
		})

		section:AddButton({
			Title = "Set as Auto-Load",
			Description = "Automatically load this config on startup",
			Callback = function()
				if not selectedConfig or selectedConfig == "" then
					if self.Window then
						self.Window:Notify({
							Title = "Auto-Load",
							Content = "Select a saved config first.",
							Type = "Warning",
						})
					end
					return
				end
				local ok, msg = self:SetAutoLoad(selectedConfig)
				if self.Window then
					self.Window:Notify({
						Title = "Auto-Load Updated",
						Content = msg,
						Type = if ok then "Info" else "Danger",
					})
				end
			end,
		})

		section:AddButton({
			Title = "Delete Selected Config",
			Variant = "Danger",
			Callback = function()
				if not selectedConfig or selectedConfig == "" then
					return
				end
				local targetToDelete = selectedConfig
				local function doDelete()
					local ok, msg = self:Delete(targetToDelete)
					selectedConfig = nil
					refreshList()
					if self.Window then
						self.Window:Notify({
							Title = if ok then "Config Deleted" else "Delete Error",
							Content = msg,
							Type = if ok then "Info" else "Danger",
						})
					end
				end

				if self.Window then
					self.Window:Dialog({
						Title = "Delete Config",
						Content = "Are you sure you want to permanently remove '" .. targetToDelete .. "'?",
						Icon = "warning",
						Buttons = {
							{ Title = "Cancel", Variant = "Secondary" },
							{ Title = "Delete", Variant = "Danger", Callback = doDelete },
						},
					})
				else
					doDelete()
				end
			end,
		})

		return section
	end

	return ConfigManager
end

-- === Module: Systems/Dialog ===
__VESPER_MODULES["Systems/Dialog"] = function()
	-- VesperUI :: Systems/Dialog.lua
	-- Centered Midnight Slate modal dialog with dimmed backdrop, spring pop, and pill action buttons.

	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Icons = __vesper_require("Core/Icons")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Dialog = {}
	Dialog.__index = Dialog

	type DialogButton = {
		Title: string,
		Variant: ("Primary" | "Secondary" | "Danger")?,
		Callback: (() -> ())?,
	}

	type DialogOptions = {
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
end

-- === Module: Systems/KeySystem ===
__VESPER_MODULES["Systems/KeySystem"] = function()
	-- VesperUI :: Systems/KeySystem.lua
	-- Midnight Slate Brand Intro Splash (with Logo B) & Interactive Key Verification Gate.

	local Services = __vesper_require("Core/Services")
	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Icons = __vesper_require("Core/Icons")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local KeySystem = {}

	type KeySystemOptions = {
		Title: string?,
		SubTitle: string?,
		Note: string?,
		Icon: string?,
		Keys: { string }?,
		Verify: ((string) -> (boolean, string?))?,
		KeyLink: string?,
		SaveKey: boolean?,
		FileName: string?,
		Theme: string?,
	}

	type SplashOptions = {
		Title: string?,
		SubTitle: string?,
		Icon: string?,
		Duration: number?,
	}

	local function canUseFS(): boolean
		return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
	end

	function KeySystem.ShowSplash(options: SplashOptions)
		local titleText = options.Title or "Vesper"
		local subText = options.SubTitle or "Preparing workspace..."
		local duration = options.Duration or 1.25

		local gui = Creator.New("ScreenGui", {
			Name = "VesperSplash",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 200,
			Parent = Services.GetGuiParent(),
		})

		local card = Creator.New("Frame", {
			Name = "SplashGlass",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(316, 134),
			BackgroundTransparency = 0.02,
			ZIndex = 5,
			Theme = {
				BackgroundColor3 = "Canvas",
			},
			Parent = gui,
		}, {
			Creator.Corner(12),
			Creator.Stroke("StrokeStrong", 1, 0.1),
			Creator.Padding(20, 22, 18, 22),
		})
		Creator.AmbientShadow(card, 12)

		local scale = Creator.New("UIScale", {
			Scale = 0.88,
			Parent = card,
		})

		local badge = Creator.New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(44, 44),
			ZIndex = 6,
			Theme = { BackgroundColor3 = "Section" },
			Parent = card,
		}, {
			Creator.Corner(11),
			Creator.Stroke("StrokeStrong", 1, 0),
		})

		local ico = Icons.Create(options.Icon or "vesper", 28, ThemeManager.Get("Accent"), 7)
		ico.AnchorPoint = Vector2.new(0.5, 0.5)
		ico.Position = UDim2.fromScale(0.5, 0.5)
		ico.Parent = badge

		Creator.New("TextLabel", {
			Position = UDim2.fromOffset(0, 48),
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			Text = titleText,
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			ZIndex = 6,
			Theme = { TextColor3 = "Text" },
			Parent = card,
		})

		Creator.New("TextLabel", {
			Position = UDim2.fromOffset(0, 69),
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = subText,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			ZIndex = 6,
			Theme = { TextColor3 = "TextMuted" },
			Parent = card,
		})

		local barTrack = Creator.New("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 3.5),
			ZIndex = 6,
			Theme = { BackgroundColor3 = "Input" },
			Parent = card,
		}, {
			Creator.PillCorner(),
		})

		local barFill = Creator.New("Frame", {
			Size = UDim2.new(0, 0, 1, 0),
			ZIndex = 7,
			Theme = { BackgroundColor3 = "Accent" },
			Parent = barTrack,
		}, {
			Creator.PillCorner(),
		})

		Animator.Tween(scale, { Scale = 1 }, "Spring")
		Animator.Tween(barFill, { Size = UDim2.new(1, 0, 1, 0) }, TweenInfo.new(duration * 0.82, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))

		task.wait(duration)
		Animator.Tween(scale, { Scale = 0.92 }, "Exit")
		Animator.Tween(card, { BackgroundTransparency = 1 }, "Exit")
		task.wait(0.22)
		gui:Destroy()
	end

	function KeySystem.Prompt(options: KeySystemOptions): (boolean, string?)
		if options.Theme then
			ThemeManager.SetTheme(options.Theme, true)
		end

		local titleText = options.Title or "Vesper Access"
		local subTitleText = options.SubTitle or "Enter your access key to unlock the workspace"
		local noteText = options.Note or ""
		local saveKey = options.SaveKey == true
		local fileName = (options.FileName or "VesperUI_Key") .. ".txt"

		local function checkKey(candidate: string): (boolean, string?)
			local trimmed = string.gsub(candidate or "", "^%s*(.-)%s*$", "%1")
			if trimmed == "" then
				return false, "Please enter an access key."
			end
			if type(options.Verify) == "function" then
				local ok, valid, customMsg = pcall(options.Verify, trimmed)
				if not ok then
					return false, "Verification error."
				end
				return valid == true, customMsg
			end
			if type(options.Keys) == "table" then
				for _, allowed in ipairs(options.Keys) do
					if trimmed == allowed then
						return true, "Key verified!"
					end
				end
				return false, "Invalid key. Check and try again."
			end
			return true, "Verified!"
		end

		if saveKey and canUseFS() and isfile(fileName) then
			local ok, saved = pcall(readfile, fileName)
			if ok and type(saved) == "string" and saved ~= "" then
				local valid = checkKey(saved)
				if valid then
					return true, saved
				end
			end
		end

		local gui = Creator.New("ScreenGui", {
			Name = "VesperKeySystem",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 190,
			Parent = Services.GetGuiParent(),
		})

		local backdrop = Creator.New("Frame", {
			Name = "Backdrop",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 1,
			Theme = { BackgroundColor3 = "Backdrop" },
			Parent = gui,
		})

		local card = Creator.New("Frame", {
			Name = "KeyGlassCard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, 404, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 0.02,
			ZIndex = 5,
			Theme = {
				BackgroundColor3 = "Canvas",
			},
			Parent = backdrop,
		}, {
			Creator.Corner(12),
			Creator.Stroke("StrokeStrong", 1, 0.1),
			Creator.Padding(22, 24, 22, 24),
			Creator.List(14),
		})
		Creator.AmbientShadow(card, 12)

		local cardScale = Creator.New("UIScale", {
			Scale = 0.9,
			Parent = card,
		})

		local header = Creator.New("Frame", {
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = card,
		})

		local logoBadge = Creator.New("Frame", {
			Size = UDim2.fromOffset(40, 40),
			ZIndex = 7,
			Theme = { BackgroundColor3 = "Section" },
			Parent = header,
		}, {
			Creator.Corner(10),
			Creator.Stroke("StrokeStrong", 1, 0),
		})

		local ico = Icons.Create(options.Icon or "vesper", 24, ThemeManager.Get("Accent"), 8)
		ico.AnchorPoint = Vector2.new(0.5, 0.5)
		ico.Position = UDim2.fromScale(0.5, 0.5)
		ico.Parent = logoBadge

		Creator.New("TextLabel", {
			Position = UDim2.fromOffset(48, 2),
			Size = UDim2.new(1, -78, 0, 18),
			BackgroundTransparency = 1,
			Text = titleText,
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 7,
			Theme = { TextColor3 = "Text" },
			Parent = header,
		})

		Creator.New("TextLabel", {
			Position = UDim2.fromOffset(48, 22),
			Size = UDim2.new(1, -78, 0, 14),
			BackgroundTransparency = 1,
			Text = subTitleText,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 7,
			Theme = { TextColor3 = "TextMuted" },
			Parent = header,
		})

		local closeBtn = Creator.New("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 4),
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 8,
			Theme = { BackgroundColor3 = "Surface" },
			Parent = header,
		}, {
			Creator.PillCorner(),
		})
		local closeIco = Icons.Create("close", 11, ThemeManager.Get("TextMuted"), 9)
		closeIco.AnchorPoint = Vector2.new(0.5, 0.5)
		closeIco.Position = UDim2.fromScale(0.5, 0.5)
		closeIco.Parent = closeBtn

		if noteText ~= "" then
			Creator.New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = noteText,
				Font = Enum.Font.Gotham,
				TextSize = 12,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				LineHeight = 1.25,
				ZIndex = 6,
				Theme = { TextColor3 = "TextSecondary" },
				Parent = card,
			})
		end

		local inputWrap = Creator.New("Frame", {
			Size = UDim2.new(1, 0, 0, 42),
			ZIndex = 6,
			Theme = { BackgroundColor3 = "Surface" },
			Parent = card,
		}, {
			Creator.Corner(12),
			Creator.Padding(0, 14, 0, 14),
		})
		local inputStroke = Creator.Stroke("Stroke", 1, 0.15)
		inputStroke.Parent = inputWrap

		local keyBox = Creator.New("TextBox", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Paste access key...",
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 7,
			Theme = {
				TextColor3 = "Text",
				PlaceholderColor3 = "TextMuted",
			},
			Parent = inputWrap,
		})

		keyBox.Focused:Connect(function()
			Animator.Tween(inputStroke, { Color = ThemeManager.Get("Accent") }, "Snappy")
		end)
		keyBox.FocusLost:Connect(function()
			Animator.Tween(inputStroke, { Color = ThemeManager.Get("Stroke") }, "Snappy")
		end)

		local statusLabel = Creator.New("TextLabel", {
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = "",
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Visible = false,
			ZIndex = 6,
			Theme = { TextColor3 = "TextSecondary" },
			Parent = card,
		})

		local btnRow = Creator.New("Frame", {
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = card,
		}, {
			Creator.List(10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center),
		})

		local hasLink = options.KeyLink ~= nil and options.KeyLink ~= ""
		if hasLink then
			local getKeyBtn = Creator.New("TextButton", {
				Size = UDim2.new(0.42, -5, 1, 0),
				Text = "Get Key",
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				ZIndex = 7,
				Theme = {
					BackgroundColor3 = "Section",
					TextColor3 = "Text",
				},
				Parent = btnRow,
			}, {
				Creator.Corner(8),
				Creator.Stroke("Stroke", 1, 0.1),
			})
			getKeyBtn.MouseEnter:Connect(function()
				Animator.Tween(getKeyBtn, { BackgroundColor3 = ThemeManager.Get("SurfaceHover") }, "Snappy")
			end)
			getKeyBtn.MouseLeave:Connect(function()
				Animator.Tween(getKeyBtn, { BackgroundColor3 = ThemeManager.Get("Surface") }, "Snappy")
			end)
			getKeyBtn.MouseButton1Click:Connect(function()
				Animator.PressBounce(getKeyBtn, 0.96)
				local copied = Services.SetClipboard(options.KeyLink :: string)
				statusLabel.Visible = true
				statusLabel.TextColor3 = ThemeManager.Get("Info")
				statusLabel.Text = if copied
					then "Key link copied to clipboard!"
					else ("Key link: " .. (options.KeyLink :: string))
			end)
		end

		local verifyBtn = Creator.New("TextButton", {
			Size = UDim2.new(if hasLink then 0.58 else 1, if hasLink then -5 else 0, 1, 0),
			Text = "Unlock Workspace",
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			ClipsDescendants = true,
			ZIndex = 7,
			Theme = {
				BackgroundColor3 = "Accent",
				TextColor3 = "TextOnAccent",
			},
			Parent = btnRow,
		}, {
			Creator.Corner(8),
		})

		verifyBtn.MouseEnter:Connect(function()
			Animator.Tween(verifyBtn, { BackgroundColor3 = ThemeManager.Get("AccentHover") }, "Snappy")
		end)
		verifyBtn.MouseLeave:Connect(function()
			Animator.Tween(verifyBtn, { BackgroundColor3 = ThemeManager.Get("Accent") }, "Snappy")
		end)

		Animator.Tween(backdrop, { BackgroundTransparency = 0.52 }, "Smooth")
		Animator.Tween(cardScale, { Scale = 1 }, "Spring")

		local resolved = false
		local resultPassed = false
		local resultKey: string? = nil

		local function finish(passed: boolean, key: string?)
			if resolved then
				return
			end
			resolved = true
			resultPassed = passed
			resultKey = key
			Animator.Tween(backdrop, { BackgroundTransparency = 1 }, "Exit")
			Animator.Tween(cardScale, { Scale = 0.92 }, "Exit", function()
				if gui and gui.Parent then
					gui:Destroy()
				end
			end)
		end

		local function shakeCard()
			local orig = card.Position
			for _, dx in ipairs({ -8, 8, -5, 5, 0 }) do
				Animator.Tween(card, { Position = UDim2.new(orig.X.Scale, dx, orig.Y.Scale, 0) }, TweenInfo.new(0.045, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
				task.wait(0.045)
			end
		end

		local function attemptVerify()
			if resolved then
				return
			end
			Animator.PressBounce(verifyBtn, 0.96)
			local entered = keyBox.Text
			local valid, msg = checkKey(entered)
			statusLabel.Visible = true

			if valid then
				statusLabel.TextColor3 = ThemeManager.Get("Success")
				statusLabel.Text = msg or "Access granted!"
				Animator.Tween(inputStroke, { Color = ThemeManager.Get("Success") }, "Snappy")
				if saveKey and canUseFS() then
					pcall(writefile, fileName, entered)
				end
				task.delay(0.4, function()
					finish(true, entered)
				end)
			else
				statusLabel.TextColor3 = ThemeManager.Get("Danger")
				statusLabel.Text = msg or "Invalid access key."
				Animator.Tween(inputStroke, { Color = ThemeManager.Get("Danger") }, "Snappy")
				task.spawn(shakeCard)
			end
		end

		verifyBtn.MouseButton1Click:Connect(attemptVerify)
		keyBox.FocusLost:Connect(function(enterPressed)
			if enterPressed then
				attemptVerify()
			end
		end)

		closeBtn.MouseEnter:Connect(function()
			Animator.Tween(closeBtn, { BackgroundTransparency = 0 }, "Snappy")
			Icons.SetColor(closeIco, ThemeManager.Get("Danger"))
		end)
		closeBtn.MouseLeave:Connect(function()
			Animator.Tween(closeBtn, { BackgroundTransparency = 1 }, "Snappy")
			Icons.SetColor(closeIco, ThemeManager.Get("TextMuted"))
		end)
		closeBtn.MouseButton1Click:Connect(function()
			finish(false, nil)
		end)

		while not resolved do
			task.wait(0.05)
		end

		return resultPassed, resultKey
	end

	return KeySystem
end

-- === Module: Systems/MobileToggle ===
__VESPER_MODULES["Systems/MobileToggle"] = function()
	-- VesperUI :: Systems/MobileToggle.lua
	-- Draggable square Logo B button for mobile & touch quick-toggle.

	local Services = __vesper_require("Core/Services")
	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Icons = __vesper_require("Core/Icons")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local UserInputService = Services.UserInputService

	local MobileToggle = {}
	MobileToggle.__index = MobileToggle

	type MobileToggleOptions = {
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
end

-- === Module: Systems/Notification ===
__VESPER_MODULES["Systems/Notification"] = function()
	-- VesperUI :: Systems/Notification.lua
	-- Midnight Slate floating toast pills with circular status badge & hairline bottom progress bar.

	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")
	local Icons = __vesper_require("Core/Icons")
	local Normalize = __vesper_require("Core/Normalize")
	local ThemeManager = __vesper_require("Themes/ThemeManager")

	local Notification = {}
	Notification.__index = Notification

	type NotifyOptions = {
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
end

-- === Module: Systems/Tooltip ===
__VESPER_MODULES["Systems/Tooltip"] = function()
	-- VesperUI :: Systems/Tooltip.lua
	-- Floating Midnight Slate pill tooltip with smooth fade & viewport clamping.

	local Services = __vesper_require("Core/Services")
	local Creator = __vesper_require("Core/Creator")
	local Animator = __vesper_require("Core/Animator")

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
end

-- === Module: Themes/ThemeManager ===
__VESPER_MODULES["Themes/ThemeManager"] = function()
	-- VesperUI :: Themes/ThemeManager.lua
	-- Crisp, high-contrast Deep Midnight Slate palette (default, matching reference)
	-- plus 5 curated companion themes with live smooth tweening.

	local Animator = __vesper_require("Core/Animator")
	local Signal = __vesper_require("Core/Signal")

	local ThemeManager = {}

	type ThemePalette = {
		Canvas: Color3,           -- Main window & sidebar background (#0E141B)
		Topbar: Color3,           -- Topbar surface
		Sidebar: Color3,          -- Left sidebar surface
		Section: Color3,          -- Outer 2-col Bento Section card
		Surface: Color3,          -- Inner component row surface
		SurfaceHover: Color3,     -- Hovered row surface
		SurfaceElevated: Color3,  -- Popovers, dialogs, toasts, active tab pill
		Input: Color3,            -- Text inputs, slider tracks, toggle OFF track
		Stroke: Color3,           -- Hairline border for sections & rows
		StrokeStrong: Color3,     -- Outer window frame & focused borders
		Divider: Color3,          -- Topbar & sidebar 1px dividers

		Text: Color3,
		TextSecondary: Color3,
		TextMuted: Color3,
		TextOnAccent: Color3,

		Accent: Color3,
		AccentHover: Color3,
		AccentSoft: Color3,

		Success: Color3,
		Warning: Color3,
		Danger: Color3,
		Info: Color3,

		Shadow: Color3,
		Backdrop: Color3,
		WindowAlpha: number,
		IsLight: boolean,
	}

	ThemeManager.Themes = {
		-- Signature Default: Deep Midnight Slate + Arctic Sky Blue (matches reference screenshot)
		Midnight = {
			Canvas = Color3.fromRGB(14, 20, 27),
			Topbar = Color3.fromRGB(14, 20, 27),
			Sidebar = Color3.fromRGB(14, 20, 27),
			Section = Color3.fromRGB(17, 24, 33),
			Surface = Color3.fromRGB(15, 22, 30),
			SurfaceHover = Color3.fromRGB(21, 30, 41),
			SurfaceElevated = Color3.fromRGB(22, 32, 44),
			Input = Color3.fromRGB(11, 16, 22),
			Stroke = Color3.fromRGB(32, 44, 58),
			StrokeStrong = Color3.fromRGB(45, 61, 80),
			Divider = Color3.fromRGB(27, 37, 49),

			Text = Color3.fromRGB(241, 245, 249),
			TextSecondary = Color3.fromRGB(156, 171, 189),
			TextMuted = Color3.fromRGB(104, 121, 141),
			TextOnAccent = Color3.fromRGB(8, 15, 24),

			Accent = Color3.fromRGB(56, 189, 248),
			AccentHover = Color3.fromRGB(96, 207, 252),
			AccentSoft = Color3.fromRGB(23, 36, 51),

			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(251, 191, 36),
			Danger = Color3.fromRGB(248, 113, 113),
			Info = Color3.fromRGB(56, 189, 248),

			Shadow = Color3.fromRGB(0, 0, 0),
			Backdrop = Color3.fromRGB(4, 7, 11),
			WindowAlpha = 0.02,
			IsLight = false,
		},

		-- Deep Obsidian + Luminous Indigo
		Obsidian = {
			Canvas = Color3.fromRGB(13, 14, 20),
			Topbar = Color3.fromRGB(13, 14, 20),
			Sidebar = Color3.fromRGB(13, 14, 20),
			Section = Color3.fromRGB(18, 20, 28),
			Surface = Color3.fromRGB(16, 18, 26),
			SurfaceHover = Color3.fromRGB(24, 27, 38),
			SurfaceElevated = Color3.fromRGB(25, 28, 40),
			Input = Color3.fromRGB(11, 12, 18),
			Stroke = Color3.fromRGB(37, 41, 56),
			StrokeStrong = Color3.fromRGB(54, 60, 82),
			Divider = Color3.fromRGB(30, 34, 47),

			Text = Color3.fromRGB(244, 245, 250),
			TextSecondary = Color3.fromRGB(164, 170, 190),
			TextMuted = Color3.fromRGB(108, 115, 138),
			TextOnAccent = Color3.fromRGB(255, 255, 255),

			Accent = Color3.fromRGB(129, 140, 248),
			AccentHover = Color3.fromRGB(154, 163, 252),
			AccentSoft = Color3.fromRGB(29, 31, 56),

			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(251, 191, 36),
			Danger = Color3.fromRGB(248, 113, 113),
			Info = Color3.fromRGB(129, 140, 248),

			Shadow = Color3.fromRGB(0, 0, 0),
			Backdrop = Color3.fromRGB(4, 5, 8),
			WindowAlpha = 0.02,
			IsLight = false,
		},

		-- Carbon Pine + Silk Emerald
		Emerald = {
			Canvas = Color3.fromRGB(11, 17, 15),
			Topbar = Color3.fromRGB(11, 17, 15),
			Sidebar = Color3.fromRGB(11, 17, 15),
			Section = Color3.fromRGB(15, 23, 20),
			Surface = Color3.fromRGB(13, 20, 17),
			SurfaceHover = Color3.fromRGB(20, 31, 27),
			SurfaceElevated = Color3.fromRGB(21, 33, 28),
			Input = Color3.fromRGB(9, 14, 12),
			Stroke = Color3.fromRGB(30, 47, 40),
			StrokeStrong = Color3.fromRGB(44, 68, 58),
			Divider = Color3.fromRGB(24, 38, 32),

			Text = Color3.fromRGB(240, 249, 245),
			TextSecondary = Color3.fromRGB(154, 182, 169),
			TextMuted = Color3.fromRGB(98, 126, 113),
			TextOnAccent = Color3.fromRGB(6, 20, 14),

			Accent = Color3.fromRGB(16, 185, 129),
			AccentHover = Color3.fromRGB(52, 211, 153),
			AccentSoft = Color3.fromRGB(18, 44, 35),

			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(251, 191, 36),
			Danger = Color3.fromRGB(248, 113, 113),
			Info = Color3.fromRGB(56, 189, 248),

			Shadow = Color3.fromRGB(0, 0, 0),
			Backdrop = Color3.fromRGB(4, 8, 6),
			WindowAlpha = 0.02,
			IsLight = false,
		},

		-- Warm Noir + Soft Rose
		Rosewood = {
			Canvas = Color3.fromRGB(18, 13, 16),
			Topbar = Color3.fromRGB(18, 13, 16),
			Sidebar = Color3.fromRGB(18, 13, 16),
			Section = Color3.fromRGB(25, 18, 22),
			Surface = Color3.fromRGB(22, 16, 20),
			SurfaceHover = Color3.fromRGB(33, 24, 30),
			SurfaceElevated = Color3.fromRGB(34, 24, 30),
			Input = Color3.fromRGB(14, 10, 13),
			Stroke = Color3.fromRGB(52, 36, 46),
			StrokeStrong = Color3.fromRGB(74, 52, 66),
			Divider = Color3.fromRGB(41, 29, 36),

			Text = Color3.fromRGB(252, 243, 247),
			TextSecondary = Color3.fromRGB(194, 165, 178),
			TextMuted = Color3.fromRGB(134, 107, 120),
			TextOnAccent = Color3.fromRGB(255, 255, 255),

			Accent = Color3.fromRGB(244, 63, 94),
			AccentHover = Color3.fromRGB(251, 113, 133),
			AccentSoft = Color3.fromRGB(54, 22, 33),

			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(251, 191, 36),
			Danger = Color3.fromRGB(244, 63, 94),
			Info = Color3.fromRGB(147, 197, 253),

			Shadow = Color3.fromRGB(0, 0, 0),
			Backdrop = Color3.fromRGB(8, 4, 6),
			WindowAlpha = 0.02,
			IsLight = false,
		},

		-- Dark Graphite + Champagne Gold
		Amber = {
			Canvas = Color3.fromRGB(16, 15, 13),
			Topbar = Color3.fromRGB(16, 15, 13),
			Sidebar = Color3.fromRGB(16, 15, 13),
			Section = Color3.fromRGB(23, 21, 18),
			Surface = Color3.fromRGB(20, 18, 15),
			SurfaceHover = Color3.fromRGB(31, 28, 23),
			SurfaceElevated = Color3.fromRGB(32, 29, 24),
			Input = Color3.fromRGB(13, 12, 10),
			Stroke = Color3.fromRGB(49, 44, 36),
			StrokeStrong = Color3.fromRGB(72, 64, 52),
			Divider = Color3.fromRGB(39, 35, 29),

			Text = Color3.fromRGB(250, 247, 240),
			TextSecondary = Color3.fromRGB(189, 179, 162),
			TextMuted = Color3.fromRGB(130, 120, 104),
			TextOnAccent = Color3.fromRGB(20, 15, 6),

			Accent = Color3.fromRGB(245, 158, 11),
			AccentHover = Color3.fromRGB(251, 191, 36),
			AccentSoft = Color3.fromRGB(52, 39, 16),

			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(245, 158, 11),
			Danger = Color3.fromRGB(248, 113, 113),
			Info = Color3.fromRGB(96, 165, 250),

			Shadow = Color3.fromRGB(0, 0, 0),
			Backdrop = Color3.fromRGB(7, 6, 4),
			WindowAlpha = 0.02,
			IsLight = false,
		},

		-- Crisp Studio Light
		Alabaster = {
			Canvas = Color3.fromRGB(244, 247, 251),
			Topbar = Color3.fromRGB(244, 247, 251),
			Sidebar = Color3.fromRGB(244, 247, 251),
			Section = Color3.fromRGB(252, 253, 255),
			Surface = Color3.fromRGB(255, 255, 255),
			SurfaceHover = Color3.fromRGB(243, 247, 253),
			SurfaceElevated = Color3.fromRGB(235, 242, 252),
			Input = Color3.fromRGB(234, 240, 248),
			Stroke = Color3.fromRGB(214, 224, 236),
			StrokeStrong = Color3.fromRGB(186, 200, 218),
			Divider = Color3.fromRGB(220, 229, 240),

			Text = Color3.fromRGB(15, 23, 42),
			TextSecondary = Color3.fromRGB(71, 85, 105),
			TextMuted = Color3.fromRGB(115, 130, 150),
			TextOnAccent = Color3.fromRGB(255, 255, 255),

			Accent = Color3.fromRGB(14, 165, 233),
			AccentHover = Color3.fromRGB(2, 132, 199),
			AccentSoft = Color3.fromRGB(224, 242, 254),

			Success = Color3.fromRGB(16, 163, 115),
			Warning = Color3.fromRGB(217, 138, 10),
			Danger = Color3.fromRGB(220, 38, 38),
			Info = Color3.fromRGB(14, 165, 233),

			Shadow = Color3.fromRGB(15, 23, 42),
			Backdrop = Color3.fromRGB(15, 23, 42),
			WindowAlpha = 0.02,
			IsLight = true,
		},
	}

	ThemeManager.CurrentName = "Midnight"
	ThemeManager.Current = ThemeManager.Themes.Midnight
	ThemeManager.Changed = Signal.new()

	local bindings: { [Instance]: { [string]: { token: string, transform: ((any, ThemePalette) -> any)? } } } =
		setmetatable({}, { __mode = "k" }) :: any

	local customCallbacks: { [any]: (ThemePalette, string) -> () } = {}

	function ThemeManager.Get(token: string): any
		local val = (ThemeManager.Current :: any)[token]
		if val ~= nil then
			return val
		end
		return ThemeManager.Current.Accent
	end

	function ThemeManager.GetThemeNames(): { string }
		local names = {}
		for name in pairs(ThemeManager.Themes) do
			table.insert(names, name)
		end
		table.sort(names)
		return names
	end

	function ThemeManager.RegisterTheme(name: string, palette: { [string]: any })
		local base = table.clone(ThemeManager.Themes.Midnight)
		for k, v in pairs(palette) do
			(base :: any)[k] = v
		end
		ThemeManager.Themes[name] = base
	end

	function ThemeManager.Bind(instance: Instance, property: string, token: string, transform: ((any, ThemePalette) -> any)?)
		if not instance then
			return
		end
		local entry = bindings[instance]
		if not entry then
			entry = {}
			bindings[instance] = entry
			instance.Destroying:Connect(function()
				bindings[instance] = nil
			end)
		end
		entry[property] = {
			token = token,
			transform = transform,
		}

		local val = ThemeManager.Get(token)
		if transform then
			val = transform(val, ThemeManager.Current)
		end
		pcall(function()
			(instance :: any)[property] = val
		end)
	end

	function ThemeManager.Unbind(instance: Instance, property: string?)
		if not bindings[instance] then
			return
		end
		if property then
			bindings[instance][property] = nil
		else
			bindings[instance] = nil
		end
	end

	function ThemeManager.OnChange(fn: (ThemePalette, string) -> ())
		local token = {}
		customCallbacks[token] = fn
		return {
			Disconnect = function()
				customCallbacks[token] = nil
			end,
		}
	end

	function ThemeManager.SetTheme(name: string, instant: boolean?)
		local target = ThemeManager.Themes[name]
		if not target then
			warn("[VesperUI] Unknown theme:", name)
			return false
		end

		ThemeManager.CurrentName = name
		ThemeManager.Current = target

		for instance, props in pairs(bindings) do
			if instance and instance.Parent then
				local goal: { [string]: any } = {}
				local hasProps = false
				for prop, spec in pairs(props) do
					local val = (target :: any)[spec.token]
					if val ~= nil then
						if spec.transform then
							val = spec.transform(val, target)
						end
						goal[prop] = val
						hasProps = true
					end
				end
				if hasProps then
					if instant then
						for prop, v in pairs(goal) do
							pcall(function()
								(instance :: any)[prop] = v
							end)
						end
					else
						Animator.Tween(instance, goal, "Smooth")
					end
				end
			elseif not instance then
				bindings[instance] = nil
			end
		end

		for _, fn in pairs(customCallbacks) do
			task.spawn(fn, target, name)
		end

		ThemeManager.Changed:Fire(name, target)
		return true
	end

	function ThemeManager.SetAccent(color: Color3)
		local current = ThemeManager.Current
		current.Accent = color
		local h, s, v = color:ToHSV()
		if current.IsLight then
			current.AccentHover = Color3.fromHSV(h, math.clamp(s * 1.05, 0, 1), math.clamp(v * 0.86, 0, 1))
			current.AccentSoft = Color3.fromHSV(h, math.clamp(s * 0.16, 0, 1), 0.98)
			current.TextOnAccent = if v > 0.78 and s < 0.45 then Color3.fromRGB(15, 23, 42) else Color3.fromRGB(255, 255, 255)
		else
			current.AccentHover = Color3.fromHSV(h, math.clamp(s * 0.88, 0, 1), math.clamp(v * 1.08, 0, 1))
			current.AccentSoft = Color3.fromHSV(h, math.clamp(s * 0.55, 0, 1), 0.22)
			current.TextOnAccent = if v > 0.72 then Color3.fromRGB(10, 16, 24) else Color3.fromRGB(255, 255, 255)
		end
		ThemeManager.SetTheme(ThemeManager.CurrentName, false)
	end

	return ThemeManager
end

-- === Module: init ===
__VESPER_MODULES["init"] = function()
	-- VesperUI :: init.lua
	-- VesperUI v3.1 — Midnight Slate Bento Dashboard Roblox UI Library.
	-- Features Official Logo B (V Monogram + Evening Star), +20% spacious layout, square Logo B minimize box,
	-- built-in default Configs tab (Theme, Accent, Transparency, Scale, Presets), and Luna/Rayfield + Fluent/WindUI APIs.

	local Services = __vesper_require("Core/Services")
	local Icons = __vesper_require("Core/Icons")
	local Animator = __vesper_require("Core/Animator")
	local Normalize = __vesper_require("Core/Normalize")
	local ThemeManager = __vesper_require("Themes/ThemeManager")
	local ConfigManager = __vesper_require("Systems/ConfigManager")
	local KeySystem = __vesper_require("Systems/KeySystem")
	local Notification = __vesper_require("Systems/Notification")
	local Dialog = __vesper_require("Systems/Dialog")
	local Window = __vesper_require("Components/Window")

	local VesperUI = {
		Name = "VesperUI",
		Version = "3.1.0",
		Flags = {},
		ActiveWindow = nil,
		Themes = ThemeManager.Themes,
		ThemeManager = ThemeManager,
		Icons = Icons,
		Animator = Animator,
		Services = Services,
		KeySystem = KeySystem,
		ConfigManager = ConfigManager,
	}

	type CreateWindowOptions = Window.WindowOptions & {
		Name: string?,
		Subtitle: string?,
		Tier: string?,
		Plan: string?,
		LoadingEnabled: boolean?,
		LoadingTitle: string?,
		LoadingSubtitle: string?,
		Splash: (boolean | KeySystem.SplashOptions)?,
		KeySystem: (boolean | KeySystem.KeySystemOptions)?,
		KeySettings: { [string]: any }?,
		Bind: (Enum.KeyCode | string)?,
	}

	local fallbackNotifyGui: ScreenGui? = nil
	local fallbackNotifyHost: any = nil

	local function getFallbackNotifier()
		if fallbackNotifyHost and fallbackNotifyGui and fallbackNotifyGui.Parent then
			return fallbackNotifyHost
		end
		fallbackNotifyGui = Instance.new("ScreenGui")
		fallbackNotifyGui.Name = "VesperUI_GlobalNotify"
		fallbackNotifyGui.ResetOnSpawn = false
		fallbackNotifyGui.IgnoreGuiInset = true
		fallbackNotifyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		fallbackNotifyGui.DisplayOrder = 150
		fallbackNotifyGui.Parent = Services.GetGuiParent()
		fallbackNotifyHost = Notification.new(fallbackNotifyGui)
		return fallbackNotifyHost
	end

	function VesperUI:RegisterTheme(name: string, palette: { [string]: any })
		ThemeManager.RegisterTheme(name, palette)
	end

	function VesperUI:SetTheme(name: string)
		return ThemeManager.SetTheme(name, false)
	end

	function VesperUI:SetAccent(color: Color3)
		ThemeManager.SetAccent(color)
	end

	function VesperUI:RegisterIcons(iconMap: { [string]: string })
		Icons.Register(iconMap)
	end

	function VesperUI:Notify(options: Notification.NotifyOptions)
		local active = self.ActiveWindow
		if active and active.ScreenGui and active.ScreenGui.Parent then
			return active:Notify(options)
		end
		return getFallbackNotifier():Notify(options)
	end

	function VesperUI:Dialog(options: Dialog.DialogOptions)
		local active = self.ActiveWindow
		if active and active.ScreenGui and active.ScreenGui.Parent then
			return active:Dialog(options)
		end
		getFallbackNotifier()
		return Dialog.Show(fallbackNotifyGui :: ScreenGui, options)
	end

	function VesperUI:SaveConfiguration(fileName: string?)
		if self.ActiveWindow then
			return self.ActiveWindow:SaveConfiguration(fileName)
		end
		return false, "No active VesperUI window."
	end

	function VesperUI:LoadConfiguration(fileName: string?)
		if self.ActiveWindow then
			return self.ActiveWindow:LoadConfiguration(fileName)
		end
		return false, "No active VesperUI window."
	end

	function VesperUI:CreateWindow(rawOptions: CreateWindowOptions)
		local opts = Normalize.Window(rawOptions)

		if opts.Theme then
			ThemeManager.SetTheme(opts.Theme, true)
		end

		if opts.KeySystem then
			local passed = KeySystem.Prompt(opts.KeySystem)
			if not passed then
				return nil
			end
		end

		if opts.Splash then
			local splashOpts = if type(opts.Splash) == "table"
				then opts.Splash
				else {
					Title = opts.Title or "Vesper",
					SubTitle = opts.SubTitle ~= "" and opts.SubTitle or "Preparing workspace...",
					Icon = opts.Icon or "vesper",
				}
			KeySystem.ShowSplash(splashOpts)
		end

		local win = Window.Create(opts, VesperUI.Flags)
		VesperUI.ActiveWindow = win
		win.Destroyed:Once(function()
			if VesperUI.ActiveWindow == win then
				VesperUI.ActiveWindow = nil
			end
		end)

		return win
	end

	function VesperUI:CreateConfigManager(folderName: string?, window: any)
		return ConfigManager.new(folderName, window or self.ActiveWindow)
	end

	function VesperUI:AttachThemeSection(tab: any)
		local section = tab:AddSection({
			Title = "UI Appearance",
			Icon = "palette",
		})

		section:AddDropdown({
			Title = "Color Theme",
			Description = "Smoothly transitions surfaces, borders & accents",
			Values = ThemeManager.GetThemeNames(),
			Default = ThemeManager.CurrentName,
			Flag = "_VesperTheme",
			Callback = function(themeName)
				if themeName then
					ThemeManager.SetTheme(themeName, false)
				end
			end,
		})

		section:AddColorPicker({
			Title = "Accent Color",
			Default = ThemeManager.Get("Accent"),
			Expanded = false,
			Callback = function(color)
				ThemeManager.SetAccent(color)
			end,
		})

		return section
	end

	-- Backwards-compatible helper: returns the built-in default Configs tab if already mounted!
	function VesperUI:AttachSettingsTab(window: any, configFolder: string?)
		local targetWin = window or self.ActiveWindow
		if not targetWin then
			return nil, nil
		end
		if configFolder and targetWin.ConfigManager then
			targetWin.ConfigManager.Folder = configFolder
		end
		if targetWin.ConfigsTab then
			return targetWin.ConfigsTab, targetWin.ConfigManager
		end
		targetWin:_buildDefaultConfigsTab()
		return targetWin.ConfigsTab, targetWin.ConfigManager
	end

	function VesperUI:Destroy()
		if self.ActiveWindow then
			self.ActiveWindow:Destroy()
			self.ActiveWindow = nil
		end
		if fallbackNotifyGui and fallbackNotifyGui.Parent then
			fallbackNotifyGui:Destroy()
			fallbackNotifyGui = nil
			fallbackNotifyHost = nil
		end
	end

	return VesperUI
end

return __vesper_require("init")
