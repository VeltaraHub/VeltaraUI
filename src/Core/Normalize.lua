-- VesperUI :: Core/Normalize.lua
-- Universal option normalizer supporting BOTH Luna/Rayfield syntax (Name, CurrentValue, Range, Options,
-- CurrentOption, MultipleOptions, Color, CurrentBind) AND Fluent/WindUI syntax (Title, Default, Min/Max,
-- Values, Multi), plus crash-proof pcall callback wrapping.

local Normalize = {}

function Normalize.SafeCallback(label: string, fn: ((...any) -> ...any)?): ((...any) -> ())?
	if type(fn) ~= "function" then
		return nil
	end
	return function(...)
		local ok, err = pcall(fn, ...)
		if not ok then
			warn(string.format("[VesperUI] Callback error in '%s': %s", tostring(label), tostring(err)))
		end
	end
end

function Normalize.Title(opts: { [string]: any }, fallback: string): string
	return opts.Title or opts.Name or fallback
end

function Normalize.Description(opts: { [string]: any }): string
	return opts.Description or opts.Subtitle or opts.SubTitle or ""
end

function Normalize.Button(opts: { [string]: any }?)
	local o = opts or {}
	local title = Normalize.Title(o, "Button")
	return {
		Title = title,
		Description = Normalize.Description(o),
		Variant = o.Variant or "Default",
		Icon = o.Icon,
		Tooltip = o.Tooltip,
		Locked = o.Locked,
		FullWidth = o.FullWidth,
		Column = o.Column,
		Callback = Normalize.SafeCallback(title, o.Callback),
	}
end

function Normalize.Toggle(opts: { [string]: any }?)
	local o = opts or {}
	local title = Normalize.Title(o, "Toggle")
	local defaultVal = if o.Default ~= nil then o.Default else o.CurrentValue
	return {
		Title = title,
		Description = Normalize.Description(o),
		Default = defaultVal == true,
		Flag = o.Flag,
		Tooltip = o.Tooltip,
		Locked = o.Locked,
		FullWidth = o.FullWidth,
		Column = o.Column,
		Callback = Normalize.SafeCallback(title, o.Callback),
	}
end

function Normalize.Slider(opts: { [string]: any }?)
	local o = opts or {}
	local title = Normalize.Title(o, "Slider")
	local minVal = o.Min
	local maxVal = o.Max
	if type(o.Range) == "table" then
		minVal = minVal or o.Range[1]
		maxVal = maxVal or o.Range[2]
	end
	minVal = minVal or 0
	maxVal = maxVal or 100
	local defaultVal = if o.Default ~= nil then o.Default else o.CurrentValue
	if defaultVal == nil then
		defaultVal = minVal
	end
	return {
		Title = title,
		Description = Normalize.Description(o),
		Min = minVal,
		Max = maxVal,
		Default = defaultVal,
		Increment = o.Increment or o.Step or 1,
		Suffix = o.Suffix or o.SuffixName or "",
		Flag = o.Flag,
		Tooltip = o.Tooltip,
		FullWidth = o.FullWidth,
		Column = o.Column,
		Callback = Normalize.SafeCallback(title, o.Callback),
	}
end

function Normalize.Dropdown(opts: { [string]: any }?)
	local o = opts or {}
	local title = Normalize.Title(o, "Dropdown")
	local values = o.Values or o.Options or {}
	local multi = if o.Multi ~= nil then o.Multi else (o.MultipleOptions == true)
	local defaultVal = if o.Default ~= nil then o.Default else o.CurrentOption
	-- Rayfield sometimes passes CurrentOption = {"Item"} even for single select
	if not multi and type(defaultVal) == "table" then
		defaultVal = defaultVal[1]
	end
	return {
		Title = title,
		Description = Normalize.Description(o),
		Values = values,
		Default = defaultVal,
		Multi = multi,
		AllowNull = o.AllowNull,
		Searchable = o.Searchable,
		MaxVisible = o.MaxVisible,
		Opened = o.Opened,
		Flag = o.Flag,
		Tooltip = o.Tooltip,
		FullWidth = o.FullWidth,
		Column = o.Column,
		Callback = Normalize.SafeCallback(title, o.Callback),
	}
end

function Normalize.Input(opts: { [string]: any }?)
	local o = opts or {}
	local title = Normalize.Title(o, "Input")
	local defaultVal = if o.Default ~= nil then o.Default else o.CurrentValue
	return {
		Title = title,
		Description = Normalize.Description(o),
		Default = defaultVal or "",
		Placeholder = o.Placeholder or o.PlaceholderText or "Type here...",
		Numeric = o.Numeric == true,
		Finished = if o.Finished ~= nil then o.Finished else (o.RemoveTextAfterFocusLost == true),
		Flag = o.Flag,
		Tooltip = o.Tooltip,
		FullWidth = o.FullWidth,
		Column = o.Column,
		Callback = Normalize.SafeCallback(title, o.Callback),
	}
end

function Normalize.Keybind(opts: { [string]: any }?)
	local o = opts or {}
	local title = Normalize.Title(o, "Keybind")
	local defaultKey = o.Default or o.CurrentKeybind or o.CurrentBind
	local mode = o.Mode
	if not mode then
		mode = if o.HoldToInteract then "Hold" else "Toggle"
	end
	return {
		Title = title,
		Description = Normalize.Description(o),
		Default = defaultKey,
		Mode = mode,
		Flag = o.Flag,
		Tooltip = o.Tooltip,
		FullWidth = o.FullWidth,
		Column = o.Column,
		Callback = Normalize.SafeCallback(title, o.Callback),
		ChangedCallback = Normalize.SafeCallback(title .. " (Changed)", o.ChangedCallback or o.OnChanged),
	}
end

function Normalize.ColorPicker(opts: { [string]: any }?)
	local o = opts or {}
	local title = Normalize.Title(o, "Color Picker")
	return {
		Title = title,
		Description = Normalize.Description(o),
		Default = o.Default or o.Color,
		Transparency = o.Transparency,
		AllowAlpha = o.AllowAlpha,
		Expanded = o.Expanded,
		Flag = o.Flag,
		Tooltip = o.Tooltip,
		FullWidth = o.FullWidth,
		Column = o.Column,
		Callback = Normalize.SafeCallback(title, o.Callback),
	}
end

function Normalize.Paragraph(opts: { [string]: any }?)
	local o = opts or {}
	return {
		Title = Normalize.Title(o, "Information"),
		Content = o.Content or o.Text or o.Description or "",
		Icon = o.Icon,
		Accent = o.Accent,
		Badge = o.Badge,
		FullWidth = o.FullWidth,
		Column = o.Column,
	}
end

function Normalize.Tab(opts: (string | { [string]: any })?)
	if type(opts) == "string" then
		return { Title = opts }
	end
	local o = opts or {}
	return {
		Title = Normalize.Title(o, "Tab"),
		Icon = o.Icon,
		Columns = o.Columns,
	}
end

function Normalize.Section(opts: (string | { [string]: any })?)
	if type(opts) == "string" then
		return { Title = opts }
	end
	local o = opts or {}
	return {
		Title = Normalize.Title(o, "Section"),
		Icon = o.Icon,
		Collapsible = o.Collapsible,
		Opened = o.Opened,
		Columns = o.Columns,
	}
end

function Normalize.Notify(opts: { [string]: any }?)
	local o = opts or {}
	return {
		Title = Normalize.Title(o, "Notification"),
		Content = o.Content or o.Text or o.Description or "",
		Duration = o.Duration or 4.0,
		Type = o.Type or "Info",
		Icon = o.Icon or o.Image,
	}
end

function Normalize.Window(opts: { [string]: any }?)
	local o = opts or {}
	local splash = o.Splash
	if splash == nil and o.LoadingEnabled then
		splash = {
			Title = o.LoadingTitle or o.Name or o.Title or "Vesper",
			SubTitle = o.LoadingSubtitle or "Preparing workspace...",
			Icon = o.Icon or "vesper",
		}
	end

	local keySys = o.KeySystem
	if type(keySys) == "boolean" and keySys and type(o.KeySettings) == "table" then
		local ks = o.KeySettings
		keySys = {
			Title = ks.Title or o.Name or o.Title or "Vesper Access",
			SubTitle = ks.Subtitle or ks.SubTitle or "Enter your access key",
			Note = ks.Note or "",
			Keys = ks.Key or ks.Keys,
			Verify = ks.Verify,
			KeyLink = ks.KeyLink or ks.Link,
			SaveKey = ks.SaveKey,
			FileName = ks.FileName,
		}
	elseif type(keySys) == "boolean" then
		keySys = nil
	end

	local toggleKey = o.ToggleKey or o.Bind
	if type(toggleKey) == "string" then
		local ok, kc = pcall(function()
			return (Enum.KeyCode :: any)[toggleKey]
		end)
		if ok and kc then
			toggleKey = kc
		else
			toggleKey = nil
		end
	end

	return {
		Title = Normalize.Title(o, "Vesper"),
		SubTitle = Normalize.Description(o),
		Invite = o.Invite or o.Link or "",
		Version = o.Version or "",
		UserTitle = o.UserTitle or o.Tier or "",
		UserSubtitle = o.UserSubtitle or o.Plan or "",
		Icon = o.Icon,
		Size = o.Size,
		MinSize = o.MinSize,
		SidebarWidth = o.SidebarWidth,
		Theme = o.Theme,
		ToggleKey = toggleKey,
		ShowSearch = o.ShowSearch,
		ShowMobileToggle = o.ShowMobileToggle,
		DefaultConfigsTab = o.DefaultConfigsTab,
		Transparency = o.Transparency,
		Resizable = o.Resizable,
		Splash = splash,
		KeySystem = keySys,
		ConfigurationSaving = o.ConfigurationSaving,
	}
end

return Normalize
