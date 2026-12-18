--[[
    VesperUI v3.0 :: Midnight Slate Bento Dashboard Showcase
    Matches the sleek dark slate 2-column Bento Section Card layout with:
      - 44px pipe-separated topbar (Logo + Title | Invite | Version + Search, Collapse, Close)
      - Collapsible sidebar with Tier/Plan header, gliding sky-blue indicator, & dotted grip pill
      - 2-Column Bento Section Cards with live status Labels, Toggles, Sliders, Dropdowns, ColorPickers
      - Full Luna/Rayfield + Fluent/WindUI syntax compatibility & zero-code ConfigurationSaving
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VesperUI = require(ReplicatedStorage:WaitForChild("VesperUI"))

local Window = VesperUI:CreateWindow({
	Name = "Vesper",
	Invite = "discord.gg/vesper",
	Version = "v3.1.0",
	Tier = "Premium",
	Plan = "Lifetime",
	Theme = "Midnight", -- Midnight | Obsidian | Emerald | Rosewood | Amber | Alabaster
	Bind = Enum.KeyCode.RightControl,
	ShowSearch = true,
	ShowMobileToggle = true,
	ConfigurationSaving = {
		Enabled = true,
		FolderName = "VesperDemo_Configs",
		FileName = "Default",
	},
})

if not Window then
	return
end

-- Tab 1: Home / Changelog Dashboard (1-line builder)
Window:CreateHomeTab({
	Title = "Changelog",
	Icon = "changelog",
	DiscordInvite = "discord.gg/vesper",
	Changelog = {
		"• Redesigned Deep Midnight Slate aesthetic",
		"• 2-Column Bento Section Cards + live Label status",
		"• Dotted sidebar collapse grip + inline topbar search",
	},
})

-- Tab 2: Events (Exact 2-Column Bento Section Card Layout!)
local Events = Window:CreateTab({
	Name = "Events",
	Icon = "calendar",
})

-- Left Card 1
local AdventSec = Events:CreateSection({
	Title = "Advent Calendar",
	Icon = "calendar",
	Column = "Left",
})

local adventStatus = AdventSec:CreateLabel("Auto claim is off")
AdventSec:CreateToggle({
	Name = "Auto Claim Advent Calendar",
	Description = "Missed days and paid skips stay manual.",
	CurrentValue = false,
	Flag = "AutoClaimAdvent",
	Callback = function(on)
		adventStatus:SetText(if on then "Auto claim is active" else "Auto claim is off")
		adventStatus:SetColor(if on then "Accent" else "TextMuted")
	end,
})

-- Right Card 1
local GiftSec = Events:CreateSection({
	Title = "Gift Rod",
	Icon = "gift",
	Column = "Right",
})

local giftStatus = GiftSec:CreateLabel("Waiting for a nearby gift")
GiftSec:CreateToggle({
	Name = "Collect Nearby Gifts",
	Description = "Only your own gifts, between minigames.",
	CurrentValue = false,
	Flag = "CollectGifts",
	Callback = function(on)
		giftStatus:SetText(if on then "Scanning nearby gifts..." else "Waiting for a nearby gift")
	end,
})

-- Left Card 2
local WinterSec = Events:CreateSection({
	Title = "Winter Event",
	Icon = "snowflake",
	Column = "Left",
})

WinterSec:CreateLabel("Peppermints: 350")

local presentStatus
WinterSec:CreateToggle({
	Name = "Open Bottomless Present",
	CurrentValue = false,
	Flag = "OpenPresent",
	Callback = function(on)
		if presentStatus then
			presentStatus:SetText(if on then "Active" else "Off")
		end
	end,
})
presentStatus = WinterSec:CreateLabel("Off")

local buffStatus
WinterSec:CreateToggle({
	Name = "Collect Free North Pole Buffs",
	Description = "Auto-collects seasonal buffs when available.",
	CurrentValue = false,
	Flag = "NorthPoleBuffs",
	Callback = function(on)
		if buffStatus then
			buffStatus:SetText(if on then "Active" else "Off")
		end
	end,
})
buffStatus = WinterSec:CreateLabel("Off")

-- Right Card 2 (Sliders, Dropdowns, Buttons)
local TuningSec = Events:CreateSection({
	Title = "Automation Tuning",
	Icon = "sliders",
	Column = "Right",
})

TuningSec:CreateSlider({
	Name = "Scan Radius",
	Range = { 10, 200 },
	Increment = 5,
	Suffix = " studs",
	CurrentValue = 75,
	Flag = "ScanRadius",
})

TuningSec:CreateDropdown({
	Name = "Priority Mode",
	Options = { "Nearest", "Highest Rarity", "Fastest Cooldown" },
	CurrentOption = "Nearest",
	Flag = "PriorityMode",
})

TuningSec:CreateButton({
	Name = "Run Check Now",
	Description = "Trigger an immediate scan cycle",
	Variant = "Primary",
	Icon = "bolt",
	Callback = function()
		VesperUI:Notify({
			Title = "Scan Complete",
			Content = "All active event routines synced.",
			Type = "Success",
		})
	end,
})

-- Tab 3: Visuals
local Visuals = Window:CreateTab({
	Name = "Visuals",
	Icon = "eye",
})

local EspSec = Visuals:CreateSection({
	Title = "Overlay Studio",
	Icon = "palette",
	Column = "Left",
})

EspSec:CreateColorPicker({
	Name = "Highlight Accent",
	Color = Color3.fromRGB(56, 189, 248),
	Expanded = true,
	Flag = "HighlightColor",
	Callback = function(c)
		VesperUI:SetAccent(c)
	end,
})

local BindSec = Visuals:CreateSection({
	Title = "Controls & Input",
	Icon = "key",
	Column = "Right",
})

BindSec:CreateInput({
	Name = "Webhook URL",
	PlaceholderText = "https://discord.com/api/webhooks/...",
	Flag = "WebhookURL",
})

BindSec:CreateBind({
	Name = "Quick Pause",
	Description = "Toggle active routines with a key",
	CurrentBind = "F",
	Flag = "QuickPauseBind",
})

-- Note: The default `Configs` tab (Theme, Accent Color, UI Transparency, UI Scale,
-- Keybind, Compact Sidebar, Minimize to Logo, Presets & Unload) is automatically built-in!

-- Focus Events tab on startup
Window:SelectTab(Events)
