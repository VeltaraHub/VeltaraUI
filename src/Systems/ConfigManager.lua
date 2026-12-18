-- VesperUI :: Systems/ConfigManager.lua
-- JSON preset persistence with automatic Executor FS detection + graceful Roblox Studio in-memory fallback.

local Services = require(script.Parent.Parent.Core.Services)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local HttpService = Services.HttpService

local ConfigManager = {}
ConfigManager.__index = ConfigManager

local function hasFileSystem(): boolean
	return type(writefile) == "function"
		and type(readfile) == "function"
		and type(isfile) == "function"
		and type(isfolder) == "function"
		and type(makefolder) == "function"
		and type(listfiles) == "function"
end

function ConfigManager.new(folderName: string?, window: any)
	local self = setmetatable({}, ConfigManager)
	self.Folder = folderName or "VesperUI_Configs"
	self.Window = window
	self.IgnoredFlags = {}
	self.UseFileSystem = hasFileSystem()
	self._memoryStore = {}
	self._memoryAutoLoad = nil

	if self.UseFileSystem then
		self:_ensureFolder(self.Folder)
	end

	return self
end

function ConfigManager:_ensureFolder(path: string)
	if not self.UseFileSystem then
		return
	end
	local parts = string.split(path, "/")
	local current = ""
	for _, part in ipairs(parts) do
		if part ~= "" then
			current = if current == "" then part else (current .. "/" .. part)
			if not isfolder(current) then
				pcall(makefolder, current)
			end
		end
	end
end

function ConfigManager:_configPath(name: string): string
	local safe = string.gsub(name, "[^%w%-%_ ]", "")
	if safe == "" then
		safe = "default"
	end
	return self.Folder .. "/" .. safe .. ".json"
end

function ConfigManager:_autoLoadPath(): string
	return self.Folder .. "/_autoload.txt"
end

function ConfigManager:IgnoreFlag(flag: string)
	self.IgnoredFlags[flag] = true
end

function ConfigManager:ExportJSON(): string
	local payload: { [string]: any } = {
		__meta = {
			theme = ThemeManager.CurrentName,
			version = 1,
		},
		flags = {},
	}

	if self.Window and self.Window.Flags then
		for flag, control in pairs(self.Window.Flags) do
			if not self.IgnoredFlags[flag] and type(control.Serialize) == "function" then
				local ok, val = pcall(function()
					return control:Serialize()
				end)
				if ok then
					payload.flags[flag] = val
				end
			end
		end
	end

	return HttpService:JSONEncode(payload)
end

function ConfigManager:ImportJSON(jsonStr: string): (boolean, string?)
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(jsonStr)
	end)
	if not ok or type(decoded) ~= "table" then
		return false, "Invalid JSON config data."
	end

	if type(decoded.__meta) == "table" and type(decoded.__meta.theme) == "string" then
		if ThemeManager.Themes[decoded.__meta.theme] then
			ThemeManager.SetTheme(decoded.__meta.theme, false)
		end
	end

	local flagsData = decoded.flags or decoded
	if type(flagsData) == "table" and self.Window and self.Window.Flags then
		for flag, rawVal in pairs(flagsData) do
			if not self.IgnoredFlags[flag] then
				local control = self.Window.Flags[flag]
				if control and type(control.Deserialize) == "function" then
					pcall(function()
						control:Deserialize(rawVal)
					end)
				end
			end
		end
	end

	return true, nil
end

function ConfigManager:Save(name: string): (boolean, string)
	local trimmed = string.gsub(name or "", "^%s*(.-)%s*$", "%1")
	if trimmed == "" then
		return false, "Config name cannot be empty."
	end

	local json = self:ExportJSON()
	if self.UseFileSystem then
		self:_ensureFolder(self.Folder)
		local ok, err = pcall(writefile, self:_configPath(trimmed), json)
		if not ok then
			return false, "Write failed: " .. tostring(err)
		end
		return true, "Saved config '" .. trimmed .. "'."
	else
		self._memoryStore[trimmed] = json
		return true, "Saved '" .. trimmed .. "' (Studio session memory)."
	end
end

function ConfigManager:Load(name: string): (boolean, string)
	local trimmed = string.gsub(name or "", "^%s*(.-)%s*$", "%1")
	if trimmed == "" then
		return false, "Select a config to load."
	end

	local raw: string? = nil
	if self.UseFileSystem then
		local path = self:_configPath(trimmed)
		if not isfile(path) then
			return false, "Config '" .. trimmed .. "' not found."
		end
		local ok, data = pcall(readfile, path)
		if not ok then
			return false, "Read failed: " .. tostring(data)
		end
		raw = data
	else
		raw = self._memoryStore[trimmed]
		if not raw then
			return false, "Config '" .. trimmed .. "' not found."
		end
	end

	local ok, err = self:ImportJSON(raw :: string)
	if not ok then
		return false, err or "Failed to parse config."
	end
	return true, "Loaded config '" .. trimmed .. "'."
end

function ConfigManager:Delete(name: string): (boolean, string)
	local trimmed = string.gsub(name or "", "^%s*(.-)%s*$", "%1")
	if trimmed == "" then
		return false, "Select a config to delete."
	end

	if self.UseFileSystem then
		local path = self:_configPath(trimmed)
		if isfile(path) and type(delfile) == "function" then
			pcall(delfile, path)
			return true, "Deleted config '" .. trimmed .. "'."
		end
		return false, "Config '" .. trimmed .. "' does not exist."
	else
		if self._memoryStore[trimmed] then
			self._memoryStore[trimmed] = nil
			return true, "Deleted '" .. trimmed .. "'."
		end
		return false, "Config '" .. trimmed .. "' does not exist."
	end
end

function ConfigManager:List(): { string }
	local names = {}
	if self.UseFileSystem then
		self:_ensureFolder(self.Folder)
		local ok, files = pcall(listfiles, self.Folder)
		if ok and type(files) == "table" then
			for _, filePath in ipairs(files) do
				local fileName = string.match(filePath, "([^/\\]+)%.json$")
				if fileName then
					table.insert(names, fileName)
				end
			end
		end
	else
		for k in pairs(self._memoryStore) do
			table.insert(names, k)
		end
	end
	table.sort(names)
	return names
end

function ConfigManager:SetAutoLoad(name: string?): (boolean, string)
	if self.UseFileSystem then
		self:_ensureFolder(self.Folder)
		local path = self:_autoLoadPath()
		if not name or name == "" then
			if isfile(path) and type(delfile) == "function" then
				pcall(delfile, path)
			end
			return true, "Cleared auto-load config."
		end
		pcall(writefile, path, name)
		return true, "Set '" .. name .. "' to auto-load."
	else
		self._memoryAutoLoad = name
		return true, if name then ("Auto-load set to '" .. name .. "'.") else "Cleared auto-load."
	end
end

function ConfigManager:GetAutoLoad(): string?
	if self.UseFileSystem then
		local path = self:_autoLoadPath()
		if isfile(path) then
			local ok, val = pcall(readfile, path)
			if ok and type(val) == "string" and val ~= "" then
				return val
			end
		end
		return nil
	end
	return self._memoryAutoLoad
end

function ConfigManager:LoadAutoLoad(): boolean
	local target = self:GetAutoLoad()
	if target then
		local ok = self:Load(target)
		return ok
	end
	return false
end

-- Convenience builder to attach a complete Config Manager UI section to any Tab
function ConfigManager:BuildSection(tab: any, column: ("Left" | "Right")?)
	local section = tab:AddSection({
		Title = "Configuration Presets",
		Icon = "config",
		Column = column or "Right",
	})

	local configName = ""
	local selectedConfig: string? = nil

	local nameInput = section:AddInput({
		Title = "Config Name",
		Description = "Name for creating or overwriting a preset",
		Placeholder = "e.g. legit, ranked, default",
		Callback = function(val)
			configName = val
		end,
	})

	local listDropdown = section:AddDropdown({
		Title = "Saved Configs",
		Description = if self.UseFileSystem then ("Folder: " .. self.Folder) else "Studio in-memory mode",
		Values = self:List(),
		AllowNull = true,
		Callback = function(val)
			selectedConfig = val
		end,
	})

	local function refreshList()
		listDropdown:Refresh(self:List(), false)
	end

	section:AddButton({
		Title = "Create / Save Config",
		Description = "Save current flags & theme to preset",
		Variant = "Primary",
		Icon = "save",
		Callback = function()
			local target = if configName ~= "" then configName else (selectedConfig or "default")
			local ok, msg = self:Save(target)
			refreshList()
			listDropdown:SetValue(target, true)
			selectedConfig = target
			nameInput:SetValue("", true)
			configName = ""
			if self.Window then
				self.Window:Notify({
					Title = if ok then "Config Saved" else "Save Error",
					Content = msg,
					Type = if ok then "Success" else "Danger",
				})
			end
		end,
	})

	section:AddButton({
		Title = "Load Selected Config",
		Description = "Apply all saved values from the selected preset",
		Callback = function()
			local ok, msg = self:Load(selectedConfig or "")
			if self.Window then
				self.Window:Notify({
					Title = if ok then "Config Loaded" else "Load Error",
					Content = msg,
					Type = if ok then "Success" else "Warning",
				})
			end
		end,
	})

	section:AddButton({
		Title = "Set as Auto-Load",
		Description = "Automatically load this config on startup",
		Callback = function()
			if not selectedConfig or selectedConfig == "" then
				if self.Window then
					self.Window:Notify({
						Title = "Auto-Load",
						Content = "Select a saved config first.",
						Type = "Warning",
					})
				end
				return
			end
			local ok, msg = self:SetAutoLoad(selectedConfig)
			if self.Window then
				self.Window:Notify({
					Title = "Auto-Load Updated",
					Content = msg,
					Type = if ok then "Info" else "Danger",
				})
			end
		end,
	})

	section:AddButton({
		Title = "Delete Selected Config",
		Variant = "Danger",
		Callback = function()
			if not selectedConfig or selectedConfig == "" then
				return
			end
			local targetToDelete = selectedConfig
			local function doDelete()
				local ok, msg = self:Delete(targetToDelete)
				selectedConfig = nil
				refreshList()
				if self.Window then
					self.Window:Notify({
						Title = if ok then "Config Deleted" else "Delete Error",
						Content = msg,
						Type = if ok then "Info" else "Danger",
					})
				end
			end

			if self.Window then
				self.Window:Dialog({
					Title = "Delete Config",
					Content = "Are you sure you want to permanently remove '" .. targetToDelete .. "'?",
					Icon = "warning",
					Buttons = {
						{ Title = "Cancel", Variant = "Secondary" },
						{ Title = "Delete", Variant = "Danger", Callback = doDelete },
					},
				})
			else
				doDelete()
			end
		end,
	})

	return section
end

return ConfigManager
