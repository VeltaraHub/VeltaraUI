-- VesperUI :: init.lua
-- VesperUI v3.1 — Midnight Slate Bento Dashboard Roblox UI Library.
-- Features Official Logo B (V Monogram + Evening Star), +20% spacious layout, square Logo B minimize box,
-- built-in default Configs tab (Theme, Accent, Transparency, Scale, Presets), and Luna/Rayfield + Fluent/WindUI APIs.

local Services = require(script.Core.Services)
local Icons = require(script.Core.Icons)
local Animator = require(script.Core.Animator)
local Normalize = require(script.Core.Normalize)
local ThemeManager = require(script.Themes.ThemeManager)
local ConfigManager = require(script.Systems.ConfigManager)
local KeySystem = require(script.Systems.KeySystem)
local Notification = require(script.Systems.Notification)
local Dialog = require(script.Systems.Dialog)
local Window = require(script.Components.Window)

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

export type CreateWindowOptions = Window.WindowOptions & {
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
