-- VesperUI :: Themes/ThemeManager.lua
-- Liquid Glass palette system headed by Liquid Alabaster (Translucent Pearl White + Royal Cobalt)
-- plus 5 curated frosted light & dark glass themes with live smooth tweening.

local Animator = require(script.Parent.Parent.Core.Animator)
local Signal = require(script.Parent.Parent.Core.Signal)

local ThemeManager = {}

export type ThemePalette = {
	Glass: Color3,            -- Translucent outer frameless sheet
	Rail: Color3,             -- Detached left floating icon rail
	Surface: Color3,          -- Elevated Bento card surface
	SurfaceHover: Color3,     -- Hovered Bento card surface
	SurfaceElevated: Color3,  -- Popovers, dialogs, toast pills
	Input: Color3,            -- Input fields, slider tracks, pills
	Stroke: Color3,           -- Subtle card hairline border
	StrokeStrong: Color3,     -- Specular outer glass rim / active borders
	Divider: Color3,          -- Soft interior hairline separator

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
	GlassAlpha: number,
	RailAlpha: number,
	CardAlpha: number,
	IsLight: boolean,
}

ThemeManager.Themes = {
	-- Signature Default: Concept 4 Liquid Alabaster (Bright luminous pearl frost + Royal Cobalt)
	Alabaster = {
		Glass = Color3.fromRGB(241, 245, 251),
		Rail = Color3.fromRGB(248, 250, 254),
		Surface = Color3.fromRGB(255, 255, 255),
		SurfaceHover = Color3.fromRGB(249, 251, 255),
		SurfaceElevated = Color3.fromRGB(255, 255, 255),
		Input = Color3.fromRGB(241, 245, 251),
		Stroke = Color3.fromRGB(216, 225, 238),
		StrokeStrong = Color3.fromRGB(255, 255, 255),
		Divider = Color3.fromRGB(205, 215, 230),

		Text = Color3.fromRGB(15, 23, 42),
		TextSecondary = Color3.fromRGB(71, 85, 105),
		TextMuted = Color3.fromRGB(100, 116, 139),
		TextOnAccent = Color3.fromRGB(255, 255, 255),

		Accent = Color3.fromRGB(37, 99, 235),
		AccentHover = Color3.fromRGB(29, 78, 216),
		AccentSoft = Color3.fromRGB(238, 244, 255),

		Success = Color3.fromRGB(22, 163, 74),
		Warning = Color3.fromRGB(217, 119, 6),
		Danger = Color3.fromRGB(220, 38, 38),
		Info = Color3.fromRGB(37, 99, 235),

		Shadow = Color3.fromRGB(15, 23, 42),
		Backdrop = Color3.fromRGB(15, 23, 42),
		GlassAlpha = 0.06,
		RailAlpha = 0.04,
		CardAlpha = 0.0,
		IsLight = true,
	},

	-- Cool Arctic Ice-Glass
	Glacier = {
		Glass = Color3.fromRGB(234, 244, 252),
		Rail = Color3.fromRGB(242, 249, 255),
		Surface = Color3.fromRGB(252, 254, 255),
		SurfaceHover = Color3.fromRGB(244, 250, 255),
		SurfaceElevated = Color3.fromRGB(255, 255, 255),
		Input = Color3.fromRGB(232, 244, 252),
		Stroke = Color3.fromRGB(203, 224, 240),
		StrokeStrong = Color3.fromRGB(255, 255, 255),
		Divider = Color3.fromRGB(214, 232, 245),

		Text = Color3.fromRGB(12, 27, 42),
		TextSecondary = Color3.fromRGB(64, 92, 118),
		TextMuted = Color3.fromRGB(110, 138, 162),
		TextOnAccent = Color3.fromRGB(255, 255, 255),

		Accent = Color3.fromRGB(2, 132, 199),
		AccentHover = Color3.fromRGB(3, 105, 161),
		AccentSoft = Color3.fromRGB(224, 242, 254),

		Success = Color3.fromRGB(13, 148, 136),
		Warning = Color3.fromRGB(217, 119, 6),
		Danger = Color3.fromRGB(225, 29, 72),
		Info = Color3.fromRGB(2, 132, 199),

		Shadow = Color3.fromRGB(12, 34, 56),
		Backdrop = Color3.fromRGB(12, 24, 38),
		GlassAlpha = 0.06,
		RailAlpha = 0.04,
		CardAlpha = 0.0,
		IsLight = true,
	},

	-- Warm Sunlit Porcelain + Signal Terracotta
	Porcelain = {
		Glass = Color3.fromRGB(248, 244, 239),
		Rail = Color3.fromRGB(253, 250, 246),
		Surface = Color3.fromRGB(255, 254, 252),
		SurfaceHover = Color3.fromRGB(252, 247, 242),
		SurfaceElevated = Color3.fromRGB(255, 255, 255),
		Input = Color3.fromRGB(244, 239, 232),
		Stroke = Color3.fromRGB(232, 223, 212),
		StrokeStrong = Color3.fromRGB(255, 253, 250),
		Divider = Color3.fromRGB(236, 228, 218),

		Text = Color3.fromRGB(28, 25, 23),
		TextSecondary = Color3.fromRGB(87, 83, 78),
		TextMuted = Color3.fromRGB(140, 132, 124),
		TextOnAccent = Color3.fromRGB(255, 255, 255),

		Accent = Color3.fromRGB(234, 88, 12),
		AccentHover = Color3.fromRGB(194, 65, 12),
		AccentSoft = Color3.fromRGB(255, 237, 213),

		Success = Color3.fromRGB(22, 163, 74),
		Warning = Color3.fromRGB(217, 119, 6),
		Danger = Color3.fromRGB(220, 38, 38),
		Info = Color3.fromRGB(37, 99, 235),

		Shadow = Color3.fromRGB(41, 31, 22),
		Backdrop = Color3.fromRGB(28, 22, 18),
		GlassAlpha = 0.06,
		RailAlpha = 0.04,
		CardAlpha = 0.0,
		IsLight = true,
	},

	-- Frosted Dark Graphite + Ice Platinum (VisionOS Dark Glass)
	Graphite = {
		Glass = Color3.fromRGB(18, 22, 30),
		Rail = Color3.fromRGB(22, 27, 37),
		Surface = Color3.fromRGB(27, 33, 45),
		SurfaceHover = Color3.fromRGB(34, 41, 56),
		SurfaceElevated = Color3.fromRGB(31, 38, 52),
		Input = Color3.fromRGB(16, 20, 28),
		Stroke = Color3.fromRGB(52, 62, 82),
		StrokeStrong = Color3.fromRGB(86, 100, 126),
		Divider = Color3.fromRGB(42, 50, 66),

		Text = Color3.fromRGB(244, 247, 252),
		TextSecondary = Color3.fromRGB(172, 184, 204),
		TextMuted = Color3.fromRGB(116, 128, 150),
		TextOnAccent = Color3.fromRGB(9, 17, 28),

		Accent = Color3.fromRGB(125, 211, 252),
		AccentHover = Color3.fromRGB(162, 224, 254),
		AccentSoft = Color3.fromRGB(24, 48, 66),

		Success = Color3.fromRGB(52, 211, 153),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(248, 113, 113),
		Info = Color3.fromRGB(125, 211, 252),

		Shadow = Color3.fromRGB(0, 0, 0),
		Backdrop = Color3.fromRGB(4, 6, 10),
		GlassAlpha = 0.07,
		RailAlpha = 0.05,
		CardAlpha = 0.0,
		IsLight = false,
	},

	-- Quiet Luxury Obsidian Silk + Champagne Gold
	Obsidian = {
		Glass = Color3.fromRGB(14, 14, 17),
		Rail = Color3.fromRGB(18, 18, 22),
		Surface = Color3.fromRGB(24, 23, 27),
		SurfaceHover = Color3.fromRGB(32, 30, 35),
		SurfaceElevated = Color3.fromRGB(28, 27, 31),
		Input = Color3.fromRGB(14, 14, 16),
		Stroke = Color3.fromRGB(54, 49, 44),
		StrokeStrong = Color3.fromRGB(110, 96, 70),
		Divider = Color3.fromRGB(40, 37, 34),

		Text = Color3.fromRGB(248, 245, 238),
		TextSecondary = Color3.fromRGB(186, 178, 165),
		TextMuted = Color3.fromRGB(126, 119, 109),
		TextOnAccent = Color3.fromRGB(20, 16, 10),

		Accent = Color3.fromRGB(217, 184, 114),
		AccentHover = Color3.fromRGB(232, 204, 142),
		AccentSoft = Color3.fromRGB(48, 40, 26),

		Success = Color3.fromRGB(74, 222, 128),
		Warning = Color3.fromRGB(234, 179, 8),
		Danger = Color3.fromRGB(248, 113, 113),
		Info = Color3.fromRGB(217, 184, 114),

		Shadow = Color3.fromRGB(0, 0, 0),
		Backdrop = Color3.fromRGB(4, 4, 6),
		GlassAlpha = 0.06,
		RailAlpha = 0.04,
		CardAlpha = 0.0,
		IsLight = false,
	},

	-- Swiss Noir + Signal Vermilion
	Noir = {
		Glass = Color3.fromRGB(18, 18, 20),
		Rail = Color3.fromRGB(22, 22, 25),
		Surface = Color3.fromRGB(26, 26, 30),
		SurfaceHover = Color3.fromRGB(34, 34, 39),
		SurfaceElevated = Color3.fromRGB(30, 30, 35),
		Input = Color3.fromRGB(15, 15, 17),
		Stroke = Color3.fromRGB(50, 50, 56),
		StrokeStrong = Color3.fromRGB(82, 82, 92),
		Divider = Color3.fromRGB(40, 40, 45),

		Text = Color3.fromRGB(244, 243, 238),
		TextSecondary = Color3.fromRGB(172, 170, 166),
		TextMuted = Color3.fromRGB(115, 114, 112),
		TextOnAccent = Color3.fromRGB(255, 255, 255),

		Accent = Color3.fromRGB(255, 77, 45),
		AccentHover = Color3.fromRGB(255, 104, 76),
		AccentSoft = Color3.fromRGB(62, 24, 18),

		Success = Color3.fromRGB(52, 211, 153),
		Warning = Color3.fromRGB(251, 191, 36),
		Danger = Color3.fromRGB(255, 77, 45),
		Info = Color3.fromRGB(147, 197, 253),

		Shadow = Color3.fromRGB(0, 0, 0),
		Backdrop = Color3.fromRGB(5, 5, 6),
		GlassAlpha = 0.06,
		RailAlpha = 0.04,
		CardAlpha = 0.0,
		IsLight = false,
	},
}

ThemeManager.CurrentName = "Alabaster"
ThemeManager.Current = ThemeManager.Themes.Alabaster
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
	local base = table.clone(ThemeManager.Themes.Alabaster)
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
		current.AccentSoft = Color3.fromHSV(h, math.clamp(s * 0.14, 0, 1), 0.99)
		current.TextOnAccent = if v > 0.78 and s < 0.45 then Color3.fromRGB(15, 23, 42) else Color3.fromRGB(255, 255, 255)
	else
		current.AccentHover = Color3.fromHSV(h, math.clamp(s * 0.90, 0, 1), math.clamp(v * 1.08, 0, 1))
		current.AccentSoft = Color3.fromHSV(h, math.clamp(s * 0.55, 0, 1), 0.24)
		current.TextOnAccent = if v > 0.72 then Color3.fromRGB(12, 16, 24) else Color3.fromRGB(255, 255, 255)
	end
	ThemeManager.SetTheme(ThemeManager.CurrentName, false)
end

return ThemeManager
