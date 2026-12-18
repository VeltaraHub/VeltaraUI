-- VesperUI :: Core/Maid.lua
-- Lifecycle manager for RBXScriptConnections, Signals, Instances, Tweens, and cleanup callbacks.

local Maid = {}
Maid.__index = Maid

function Maid.new()
	return setmetatable({
		_tasks = {},
		_destroyed = false,
	}, Maid)
end

local function cleanupTask(taskItem: any)
	local t = typeof(taskItem)
	if t == "RBXScriptConnection" then
		if taskItem.Connected then
			taskItem:Disconnect()
		end
	elseif t == "Instance" then
		if taskItem.Parent ~= nil then
			pcall(function()
				taskItem:Destroy()
			end)
		end
	elseif t == "function" then
		pcall(taskItem)
	elseif t == "table" then
		if type(taskItem.Disconnect) == "function" then
			pcall(function()
				taskItem:Disconnect()
			end)
		elseif type(taskItem.Destroy) == "function" then
			pcall(function()
				taskItem:Destroy()
			end)
		elseif type(taskItem.Cancel) == "function" then
			pcall(function()
				taskItem:Cancel()
			end)
		end
	end
end

function Maid:GiveTask(taskItem: any)
	if taskItem == nil then
		return nil
	end
	if self._destroyed then
		cleanupTask(taskItem)
		return nil
	end
	table.insert(self._tasks, taskItem)
	return taskItem
end

function Maid:Add(key: string, taskItem: any)
	if self._tasks[key] ~= nil then
		cleanupTask(self._tasks[key])
	end
	if self._destroyed then
		if taskItem ~= nil then
			cleanupTask(taskItem)
		end
		return nil
	end
	self._tasks[key] = taskItem
	return taskItem
end

function Maid:DoCleaning()
	local tasks = self._tasks
	for key, item in pairs(tasks) do
		tasks[key] = nil
		cleanupTask(item)
	end
end

function Maid:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self:DoCleaning()
end

return Maid
