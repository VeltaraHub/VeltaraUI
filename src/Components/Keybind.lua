-- VesperUI :: Components/Keybind.lua
-- Midnight Slate Bento Keybind card with interactive frosted keycap pill & Toggle / Hold / Always modes.

local Services = require(script.Parent.Parent.Core.Services)
local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Signal = require(script.Parent.Parent.Core.Signal)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local UserInputService = Services.UserInputService

local Keybind = {}

export type KeybindOptions = {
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
