-- VesperUI :: Themes/ThemeManager.lua
-- Crisp, high-contrast Deep Midnight Slate palette (default, matching reference)
-- plus 5 curated companion themes with live smooth tweening.

local Animator = require(script.Parent.Parent.Core.Animator)
local Signal = require(script.Parent.Parent.Core.Signal)

local ThemeManager = {}

export type ThemePalette = {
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
