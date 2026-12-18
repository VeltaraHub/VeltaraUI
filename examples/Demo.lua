--[[
    VesperUI v2.1 :: Quick-Start Showcase Demo
    Demonstrates the effortless Luna-style API + Liquid Alabaster Bento Glass architecture:
      - 1-line CreateHomeTab (live FPS/Ping, Discord invite copy, changelog, quick theme)
      - Zero-code debounced auto-save ConfigurationSaving
      - Forgiving syntax (both Create*/Add*, Name/Title, CurrentValue/Default, Range, Options)
      - Detached Floating Icon Rail + Collapse-to-Rail mode + 2-column Bento Cards
      - Crash-proof callbacks & global VesperUI:Notify()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VesperUI = require(ReplicatedStorage:WaitForChild("VesperUI"))

local Window = VesperUI:CreateWindow({
	Name = "Workspace",
	Icon = "spark",
	Theme = "Alabaster", -- Alabaster | Glacier | Porcelain | Graphite | Obsidian | Noir
	Bind = Enum.KeyCode.RightControl,
	ShowSearch = true,
	ShowMobileToggle = true,

	-- Animated Liquid Glass intro splash
	LoadingEnabled = true,
	LoadingTitle = "Vesper",
	LoadingSubtitle = "Preparing liquid workspace...",

	-- Zero-code auto-save & auto-load for all Flag controls!
	ConfigurationSaving = {
		Enabled = true,
		FolderName = "VesperDemo_Configs",
		FileName = "Default",
	},

	-- Uncomment to enable the built-in Liquid Glass Key System:
	--[[
	KeySystem = true,
	KeySettings = {
		Title = "Vesper Access",
		Subtitle = "Verification required",
		Note = "Demo key: VESPER-2026",
		Key = { "VESPER-2026" },
		KeyLink = "https://example.com/get-key",
		SaveKey = true,
		FileName = "VesperDemoKey",
	},
	]]
})

if not Window then
	return
end

-- =========================================================================
-- 1-Line Built-in Home Dashboard (Welcome + Live FPS/Ping + Discord + Theme)
-- =========================================================================
Window:CreateHomeTab({
	Badge = "v2.1",
	DiscordInvite = "discord.gg/vesper",
	Changelog = {
		"• Detached Floating Icon Rail + Collapse-to-Rail",
		"• Adaptive 2-column Liquid Alabaster Bento cards",
		"• Zero-code debounced auto-saving configs",
	},
	Credits = "Powered by VesperUI — Liquid Glass Interface Suite",
})

-- =========================================================================
-- Controls Tab (Exact 2x2 Liquid Alabaster Bento Grid)
-- =========================================================================
local Controls = Window:CreateTab({
	Name = "Controls",
	Icon = "sliders",
})

Controls:CreateToggle({
	Name = "Smooth Camera",
	Description = "Fluid frame-interpolated camera damping",
	CurrentValue = true,
	Flag = "SmoothCamera",
	Column = "Left",
	Callback = function(value)
		print("[Vesper] Smooth Camera:", value)
	end,
})

Controls:CreateSlider({
	Name = "Field of View",
	Range = { 50, 120 },
	Increment = 1,
	Suffix = "°",
	CurrentValue = 75,
	Flag = "CameraFOV",
	Column = "Right",
	Callback = function(value)
		print("[Vesper] FOV:", value)
	end,
})

Controls:CreateDropdown({
	Name = "Render Profile",
	Options = { "Balanced", "Ultra Quality", "Low Latency", "Cinematic" },
	CurrentOption = "Balanced",
	Opened = true,
	Flag = "RenderProfile",
	Column = "Left",
	Callback = function(option)
		print("[Vesper] Render Profile:", option)
	end,
})

Controls:CreateColorPicker({
	Name = "Accent Color",
	Color = Color3.fromRGB(37, 99, 235),
	Expanded = true,
	Flag = "AccentColor",
	Column = "Right",
	Callback = function(color)
		VesperUI:SetAccent(color)
	end,
})

Controls:CreateDivider("Quick Input & Binds")

Controls:CreateInput({
	Name = "Session Tag",
	PlaceholderText = "Enter label...",
	CurrentValue = "Vesper",
	Flag = "SessionTag",
	Callback = function(text)
		VesperUI:Notify({
			Title = "Tag Saved",
			Content = "Active session tag: " .. text,
			Type = "Info",
		})
	end,
})

Controls:CreateBind({
	Name = "Quick Sprint",
	Description = "Hold key to boost speed",
	CurrentBind = "LeftShift",
	HoldToInteract = true,
	Flag = "SprintBind",
	Callback = function(active)
		print("[Vesper] Sprint:", active)
	end,
})

-- =========================================================================
-- Visuals Tab
-- =========================================================================
local Visuals = Window:CreateTab({
	Name = "Visuals",
	Icon = "eye",
})

Visuals:CreateDropdown({
	Name = "Active Overlays",
	Description = "Multi-select overlay widgets",
	Options = { "FPS Counter", "Ping Graph", "Memory Readout", "Minimap", "Compass" },
	CurrentOption = { "FPS Counter", "Ping Graph" },
	MultipleOptions = true,
	Flag = "ActiveOverlays",
})

Visuals:CreateColorPicker({
	Name = "Glow Overlay (Alpha)",
	Color = Color3.fromRGB(37, 99, 235),
	Transparency = 0.2,
	AllowAlpha = true,
	Expanded = true,
	Flag = "GlowOverlay",
})

Visuals:CreateButton({
	Name = "Test Modal Dialog",
	Description = "Preview centered Liquid Glass confirmation dialog",
	Variant = "Primary",
	Icon = "spark",
	Callback = function()
		VesperUI:Dialog({
			Title = "Confirm Reset",
			Content = "Reset your visual overrides back to Liquid Alabaster defaults?",
			Icon = "warning",
			Buttons = {
				{ Title = "Cancel", Variant = "Secondary" },
				{
					Title = "Confirm",
					Variant = "Primary",
					Callback = function()
						VesperUI:Notify({
							Title = "Reset Complete",
							Content = "Visual defaults restored.",
							Type = "Success",
						})
					end,
				},
			},
		})
	end,
})

-- =========================================================================
-- Built-in Settings Tab (Theme Manager + Config Manager + Toggle Key + Unload)
-- =========================================================================
VesperUI:AttachSettingsTab(Window, "VesperDemo_Configs")

-- Select the signature Controls tab on launch
Window:SelectTab(Controls)

VesperUI:Notify({
	Title = "Config Loaded",
	Content = "Click the top Spark icon on the rail to collapse to floating rail mode!",
	Type = "Info",
	Duration = 4.5,
})
