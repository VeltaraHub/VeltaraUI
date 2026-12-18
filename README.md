# VesperUI v3.0

> **Midnight Slate Bento Dashboard UI Library for Roblox**  
> Razor-sharp real-time Roblox rendering, 2-column Bento Section Cards, collapsible dotted-grip sidebar, pipe-separated topbar, and effortless Luna/Rayfield + Fluent/WindUI syntax compatibility.

![VesperUI v3.0 Preview](assets/vesper_preview.jpg)

---

## Highlights

- **Crisp Deep Midnight Slate Design (`#0E141B`)** — Almost solid high-contrast slate surfaces with whisper-thin hairline borders (`#202C3A`) and Arctic Sky Blue (`#38BDF8`) highlights — stays razor-sharp over any busy 3D Roblox map.
- **2-Column Bento Section Cards** — Every `Section` renders as a clean bordered card inside a 2-column adaptive Bento grid (`Column = "Left" | "Right"` or `FullWidth = true`).
- **Collapsible Sidebar with Dotted Grip** — Click the signature 6-dot grip pill on the sidebar border to smoothly collapse the sidebar into a slim icon-only rail.
- **Pipe-Separated Topbar** — Clean 44px single-row header (`Logo + Title | Invite | Version`) with expandable inline search, minimize, and close controls.
- **100% Pure-Roblox Vector Icons** — Zero Unicode tofu boxes (`▯`), zero OS emojis, zero broken asset IDs (plus custom `rbxassetid://` support via `VesperUI:RegisterIcons()`).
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
	Version = "v3.0.0",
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

-- 1-line Dashboard (Welcome + Live FPS/Ping + Discord + Changelog + Quick Theme)
Window:CreateHomeTab({
	Title = "Changelog",
	Icon = "changelog",
	DiscordInvite = "discord.gg/vesper",
})

local Events = Window:CreateTab({
	Name = "Events",
	Icon = "calendar",
})

-- Left Bento Section Card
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

-- Right Bento Section Card
local Gift = Events:CreateSection({
	Title = "Gift Rod",
	Icon = "gift",
	Column = "Right",
})

Gift:CreateToggle({
	Name = "Collect Nearby Gifts",
	Description = "Only your own gifts, between minigames.",
	CurrentValue = false,
	Flag = "CollectGifts",
})
Gift:CreateLabel("Waiting for a nearby gift")

-- 1-line Settings Tab (Theme Manager + Config Manager + Toggle Key + Unload)
VesperUI:AttachSettingsTab(Window, "MyHub_Configs")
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

After modifying files inside `src/`, re-bundle [`dist/VesperUI.lua`](dist/VesperUI.lua) (requires only Python 3):

```bash
python scripts/build.py
```

---

## License

MIT — see [`LICENSE`](LICENSE).
