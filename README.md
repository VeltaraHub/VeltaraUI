# VesperUI

> **Liquid Glass + Floating Icon Rail + Bento Grid UI Library for Roblox**  
> Built for effortless 10-second setup (full Luna/Rayfield & Fluent/WindUI syntax support) with an original Apple visionOS / macOS Sequoia translucent glass aesthetic.

![VesperUI Preview](assets/vesper_preview.jpg)

---

## Highlights

- **Detached Floating Icon Rail** — No bulky opaque left sidebar. A frosted glass capsule floats beside your workspace with a gliding circular accent orb, hover tooltips, online status dot, and **Collapse-to-Rail** mode.
- **Frameless Liquid Glass + 2-Column Bento Grid** — Elevated frosted cards flow cleanly into an adaptive 2-column Bento layout (`Column = "Left" | "Right"` or `FullWidth = true`). Expanding a Dropdown or ColorPicker never distorts the opposite column.
- **Effortless, Forgiving API** — Works with **both** Luna/Rayfield (`CreateToggle`, `Name`, `CurrentValue`, `Range`, `Options`, `CurrentBind`) **and** Fluent/WindUI (`AddToggle`, `Title`, `Default`, `Min`/`Max`, `Values`) conventions. Every user callback is safely `pcall`-wrapped so script bugs never freeze the UI.
- **Zero-Code Auto-Saving** — Enable `ConfigurationSaving = { Enabled = true }` inside `CreateWindow` and every `Flag` auto-saves (debounced) and auto-loads on launch.
- **1-Line `CreateHomeTab`** — Instant Bento dashboard with player greeting, live FPS & Ping telemetry, 1-click Discord invite copy, changelog, and quick theme switcher.
- **6 Live-Tweening Glass Themes** — `Alabaster` *(default)*, `Glacier`, `Porcelain`, `Graphite` *(dark glass)*, `Obsidian` *(champagne gold)*, and `Noir` *(signal vermilion)*.
- **Mobile & Touch Ready** — Touch drag everywhere (window, rail, sliders, HSV color picker, resize handle), responsive viewport `UIScale`, and a draggable floating glass toggle orb.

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
	Name = "Workspace",
	Theme = "Alabaster", -- Alabaster | Glacier | Porcelain | Graphite | Obsidian | Noir
	Bind = Enum.KeyCode.RightControl,
	LoadingEnabled = true,
	ConfigurationSaving = {
		Enabled = true,
		FolderName = "MyHub_Configs",
		FileName = "Default",
	},
})

-- 1-line Dashboard (Welcome + Live FPS/Ping + Discord + Quick Theme)
Window:CreateHomeTab({
	Badge = "v2.1",
	DiscordInvite = "discord.gg/yourserver",
	Changelog = { "• Launched with VesperUI Liquid Glass" },
})

local Controls = Window:CreateTab({
	Name = "Controls",
	Icon = "sliders",
})

Controls:CreateToggle({
	Name = "Smooth Camera",
	Description = "Fluid frame-interpolated camera damping",
	CurrentValue = true,
	Flag = "SmoothCamera",
	Callback = function(value)
		print("Smooth Camera:", value)
	end,
})

Controls:CreateSlider({
	Name = "Field of View",
	Range = { 50, 120 },
	Increment = 1,
	Suffix = "°",
	CurrentValue = 75,
	Flag = "FOV",
	Callback = function(value)
		print("FOV:", value)
	end,
})

Controls:CreateDropdown({
	Name = "Render Profile",
	Options = { "Balanced", "Ultra Quality", "Low Latency" },
	CurrentOption = "Balanced",
	Flag = "RenderProfile",
	Callback = function(option)
		print("Selected:", option)
	end,
})

Controls:CreateColorPicker({
	Name = "Accent Color",
	Color = Color3.fromRGB(37, 99, 235),
	Flag = "AccentColor",
	Callback = function(color)
		VesperUI:SetAccent(color)
	end,
})

-- 1-line Settings tab (Theme Manager + Config Manager + Toggle Key + Unload)
VesperUI:AttachSettingsTab(Window, "MyHub_Configs")
```

---

## Component Snippets

All `Create*` methods also work as `Add*` (e.g. `CreateToggle` / `AddToggle`), and all cards accept optional `Column = "Left" | "Right"` or `FullWidth = true`.

<details>
<summary><b>Button</b></summary>

```lua
Tab:CreateButton({
	Name = "Execute Action",
	Description = "Supports Default, Primary, Danger, and Ghost variants",
	Variant = "Primary",
	Icon = "bolt",
	Callback = function()
		VesperUI:Notify({ Title = "Done", Content = "Action triggered!", Type = "Success" })
	end,
})
```
</details>

<details>
<summary><b>Toggle</b></summary>

```lua
local toggle = Tab:CreateToggle({
	Name = "Auto Sprint",
	Description = "Automatically sprint when moving",
	CurrentValue = false,
	Flag = "AutoSprint",
	Callback = function(state)
		print(state)
	end,
})
-- toggle:SetValue(true) | toggle:GetValue() | toggle:SetLocked(true)
```
</details>

<details>
<summary><b>Slider</b></summary>

```lua
local slider = Tab:CreateSlider({
	Name = "Walk Speed",
	Range = { 16, 100 }, -- or Min = 16, Max = 100
	Increment = 1,
	Suffix = " st/s",
	CurrentValue = 16,
	Flag = "WalkSpeed",
	Callback = function(val)
		print(val)
	end,
})
```
</details>

<details>
<summary><b>Dropdown (Single & Multi-Select)</b></summary>

```lua
local dd = Tab:CreateDropdown({
	Name = "Target Filters",
	Options = { "Players", "NPCs", "Items", "Chests" },
	CurrentOption = { "Players" },
	MultipleOptions = true, -- or Multi = true
	Searchable = true,
	Flag = "TargetFilters",
	Callback = function(selected)
		print(selected)
	end,
})
-- dd:Refresh({ "New A", "New B" }, true)
```
</details>

<details>
<summary><b>Input</b></summary>

```lua
Tab:CreateInput({
	Name = "Webhook URL",
	PlaceholderText = "https://...",
	Numeric = false,
	Finished = true,
	Flag = "Webhook",
	Callback = function(text)
		print("Entered:", text)
	end,
})
```
</details>

<details>
<summary><b>Keybind</b></summary>

```lua
Tab:CreateBind({
	Name = "Quick Dash",
	CurrentBind = "Q", -- or Enum.KeyCode.Q
	HoldToInteract = false, -- true = Hold mode, false = Toggle mode
	Flag = "DashBind",
	Callback = function(active)
		print("Dash active:", active)
	end,
})
```
</details>

<details>
<summary><b>Color Picker (2D HSV + Hex + Optional Alpha)</b></summary>

```lua
Tab:CreateColorPicker({
	Name = "Highlight Color",
	Color = Color3.fromRGB(37, 99, 235),
	AllowAlpha = true,
	Transparency = 0.15,
	Expanded = true,
	Flag = "HighlightColor",
	Callback = function(color, alpha)
		print(color, alpha)
	end,
})
```
</details>

<details>
<summary><b>Notifications & Dialogs (Global)</b></summary>

```lua
VesperUI:Notify({
	Title = "Config Loaded",
	Content = "Your settings were restored automatically.",
	Type = "Info", -- Info | Success | Warning | Danger | Accent
	Duration = 4,
})

VesperUI:Dialog({
	Title = "Confirm Action",
	Content = "Are you sure you want to continue?",
	Icon = "warning",
	Buttons = {
		{ Title = "Cancel", Variant = "Secondary" },
		{ Title = "Continue", Variant = "Primary", Callback = function() end },
	},
})
```
</details>

<details>
<summary><b>Key System</b></summary>

```lua
local Window = VesperUI:CreateWindow({
	Name = "Workspace",
	KeySystem = true,
	KeySettings = {
		Title = "Vesper Access",
		Subtitle = "Enter your key to unlock",
		Note = "Get your key from our Discord",
		Key = { "VESPER-2026" }, -- or Verify = function(k) return k == "secret" end
		KeyLink = "https://discord.gg/yourserver",
		SaveKey = true,
		FileName = "MyHubKey",
	},
})
```
</details>

---

## Built-In Glass Themes

| Theme | Style | Signature Accent |
|---|---|---|
| `Alabaster` *(Default)* | Frosted Pearl White Light Glass | Royal Cobalt `#2563EB` |
| `Glacier` | Arctic Ice Light Glass | Sky Cyan `#0284C7` |
| `Porcelain` | Warm Ivory Pearl Glass | Terracotta `#EA580C` |
| `Graphite` | VisionOS Dark Translucent Glass | Ice Platinum `#7DD3FC` |
| `Obsidian` | Quiet Luxury Silk Noir | Champagne Gold `#D9B872` |
| `Noir` | Swiss Industrial Charcoal | Signal Vermilion `#FF4D2D` |

Switch themes live anytime with `VesperUI:SetTheme("Graphite")` or register your own with `VesperUI:RegisterTheme("Custom", { ... })`.

---

## Building from Source

After modifying files inside `src/`, re-bundle [`dist/VesperUI.lua`](dist/VesperUI.lua) (requires only Python 3):

```bash
python scripts/build.py
```

---

## License

MIT — see [`LICENSE`](LICENSE).
