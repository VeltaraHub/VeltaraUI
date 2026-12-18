# VesperUI v3.1

> **Midnight Slate Bento Dashboard UI Library for Roblox**  
> Razor-sharp real-time rendering, official geometric **Vesper Logo**, +20% spacious 2-column Bento Section Cards, compact square Logo minimize box, automatic built-in `Configs` tab, and full Luna/Rayfield + Fluent/WindUI syntax compatibility.

![VesperUI Preview](assets/vesper_preview.jpg)

---

## Highlights

- **Official Vesper Logo (V Monogram + Evening Star)** — Pure-Roblox geometric vector emblem rendered razor-sharp in the topbar, splash screen, mobile toggle, and the **56×56 square Minimize Box**.
- **Minimize to Square Logo Box** — Clicking Minimize smoothly collapses the window into a sleek, draggable rounded square containing **only the Vesper Logo**; tap once to spring the workspace right back open.
- **Spacious +20% Pro Layout (`912×588`)** — Crisp Deep Midnight Slate (`#0E141B`) with hairline borders (`#202C3A`) and Arctic Sky Blue (`#38BDF8`) highlights, with automatic viewport `UIScale` responsiveness on smaller screens and mobile.
- **Built-In Default `Configs` Tab (Zero Extra Code)** — Automatically pinned at the bottom of the sidebar in every window:
  - **UI Appearance**: Live `Color Theme` switcher, `Accent Color` picker, `UI Transparency` slider (`0%–45%`), and `UI Scale` slider (`80%–120%`)
  - **Interface**: `Toggle Window Key` rebind, `Compact Sidebar` toggle, `Minimize to Logo`, and `Unload Vesper`
  - **Configuration Presets**: Save, Load, Auto-Load, and Delete JSON presets
- **2-Column Bento Section Cards + Collapsible Dotted-Grip Sidebar** — Click the 6-dot grip pill on the sidebar divider to collapse into an icon-only rail.
- **Effortless Forgiving API** — Supports **both** Luna/Rayfield (`CreateToggle`, `Name`, `CurrentValue`, `Range`, `Options`, `CurrentBind`) **and** Fluent/WindUI (`AddToggle`, `Title`, `Default`, `Min`/`Max`, `Values`), plus crash-proof `pcall`-wrapped callbacks, zero-code auto-save `ConfigurationSaving`, `CreateHomeTab`, and live `CreateLabel` status lines.

---

## Quick Install

### Single-File Loader (Recommended — GitHub Releases)

```lua
local VesperUI = loadstring(game:HttpGet("https://github.com/VesperUI/VesperUI/releases/latest/download/VesperUI.lua"))()
```

### Single-File Loader (GitHub Raw / Latest Main)

```lua
local VesperUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/VesperUI/VesperUI/main/dist/VesperUI.lua"))()
```

### Roblox Studio / Rojo
- **Studio:** Copy [`dist/VesperUI.lua`](dist/VesperUI.lua) into a `ModuleScript` named `VesperUI` inside `ReplicatedStorage`, then `local VesperUI = require(game.ReplicatedStorage.VesperUI)`.
- **Rojo:** Sync directly with [`default.project.json`](default.project.json).

---

## 30-Second Quick Start

```lua
local VesperUI = loadstring(game:HttpGet("https://github.com/VesperUI/VesperUI/releases/latest/download/VesperUI.lua"))()

local Window = VesperUI:CreateWindow({
	Name = "Vesper",
	Invite = "discord.gg/vesper",
	Version = "v3.1.0",
	Tier = "Premium",
	Plan = "Lifetime",
	Theme = "Midnight", -- Midnight | Obsidian | Emerald | Rosewood | Amber | Alabaster
	Bind = Enum.KeyCode.RightControl,
	ConfigurationSaving = {
		Enabled = true,
		FolderName = "MyHub_Configs",
		FileName = "Default",
	},
})

-- Default `Configs` tab (Theme, Accent, Transparency, Scale, Presets, Unload) is included automatically!

local Events = Window:CreateTab({
	Name = "Events",
	Icon = "calendar",
})

local Advent = Events:CreateSection({
	Title = "Advent Calendar",
	Icon = "calendar",
	Column = "Left",
})

local status = Advent:CreateLabel("Auto claim is off")
Advent:CreateToggle({
	Name = "Auto Claim Advent Calendar",
	Description = "Missed days and paid skips stay manual.",
	CurrentValue = false,
	Flag = "AutoClaim",
	Callback = function(on)
		status:SetText(on and "Auto claim is active" or "Auto claim is off")
	end,
})
```

---

## Built-In Themes

| Theme | Style | Accent |
|---|---|---|
| `Midnight` *(Default)* | Deep Midnight Slate `#0E141B` | Arctic Sky Blue `#38BDF8` |
| `Obsidian` | Deep Obsidian `#0D0E14` | Luminous Indigo `#818CF8` |
| `Emerald` | Carbon Pine `#0B110F` | Silk Emerald `#10B981` |
| `Rosewood` | Warm Noir `#120D10` | Soft Rose `#F43F5E` |
| `Amber` | Dark Graphite `#100F0D` | Warm Gold `#F59E0B` |
| `Alabaster` | Crisp Studio Light `#F4F7FB` | Sky Blue `#0EA5E9` |

---

## Building from Source

```bash
python scripts/build.py
```

## License

MIT — see [`LICENSE`](LICENSE).
