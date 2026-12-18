-- VesperUI :: Core/Services.lua
-- Safe Roblox service resolver and cross-environment helpers (Studio + standalone).

local Services = {}

local cloneref = (type(cloneref) == "function" and cloneref) or function(obj)
	return obj
end

local function getService(name: string)
	return cloneref(game:GetService(name))
end

Services.Players = getService("Players")
Services.RunService = getService("RunService")
Services.TweenService = getService("TweenService")
Services.UserInputService = getService("UserInputService")
Services.HttpService = getService("HttpService")
Services.CoreGui = getService("CoreGui")
Services.TextService = getService("TextService")
Services.GuiService = getService("GuiService")
Services.Workspace = getService("Workspace")

function Services.GetLocalPlayer()
	return Services.Players.LocalPlayer
end

function Services.GetGuiParent(): Instance
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then
			return hui
		end
	end

	local okCore, coreAccessible = pcall(function()
		local probe = Instance.new("Folder")
		probe.Name = "__VesperProbe"
		probe.Parent = Services.CoreGui
		probe:Destroy()
		return true
	end)
	if okCore and coreAccessible then
		return Services.CoreGui
	end

	local player = Services.Players.LocalPlayer
	if player then
		return player:WaitForChild("PlayerGui")
	end

	return Services.CoreGui
end

function Services.IsMobile(): boolean
	local uis = Services.UserInputService
	return uis.TouchEnabled and not uis.KeyboardEnabled
end

function Services.HasTouch(): boolean
	return Services.UserInputService.TouchEnabled
end

function Services.SetClipboard(text: string): boolean
	local fn = (type(setclipboard) == "function" and setclipboard)
		or (type(toclipboard) == "function" and toclipboard)
		or nil
	if fn then
		local ok = pcall(fn, tostring(text))
		return ok
	end
	return false
end

function Services.GetViewportSize(): Vector2
	local cam = Services.Workspace.CurrentCamera
	if cam then
		return cam.ViewportSize
	end
	return Vector2.new(1280, 720)
end

return Services
