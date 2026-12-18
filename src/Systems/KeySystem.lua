-- VesperUI :: Systems/KeySystem.lua
-- Midnight Slate Brand Intro Splash (with Logo B) & Interactive Key Verification Gate.

local Services = require(script.Parent.Parent.Core.Services)
local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local KeySystem = {}

export type KeySystemOptions = {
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

export type SplashOptions = {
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
