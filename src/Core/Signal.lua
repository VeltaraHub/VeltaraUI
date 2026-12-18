-- VesperUI :: Core/Signal.lua
-- Lightweight, zero-leak RBXScriptSignal-compatible event dispatcher.

local Signal = {}
Signal.__index = Signal

local Connection = {}
Connection.__index = Connection

function Connection.new(signal, fn)
	return setmetatable({
		_signal = signal,
		_fn = fn,
		Connected = true,
	}, Connection)
end

function Connection:Disconnect()
	if not self.Connected then
		return
	end
	self.Connected = false
	local sig = self._signal
	if sig and sig._connections then
		for i = #sig._connections, 1, -1 do
			if sig._connections[i] == self then
				table.remove(sig._connections, i)
				break
			end
		end
	end
	self._signal = nil
	self._fn = nil
end

function Signal.new()
	return setmetatable({
		_connections = {},
	}, Signal)
end

function Signal:Connect(fn)
	local conn = Connection.new(self, fn)
	table.insert(self._connections, conn)
	return conn
end

function Signal:Once(fn)
	local conn
	conn = self:Connect(function(...)
		conn:Disconnect()
		fn(...)
	end)
	return conn
end

function Signal:Fire(...)
	local snapshot = table.clone(self._connections)
	for _, conn in ipairs(snapshot) do
		if conn.Connected and conn._fn then
			task.spawn(conn._fn, ...)
		end
	end
end

function Signal:Wait()
	local running = coroutine.running()
	local conn
	conn = self:Connect(function(...)
		conn:Disconnect()
		task.spawn(running, ...)
	end)
	return coroutine.yield()
end

function Signal:Destroy()
	for i = #self._connections, 1, -1 do
		self._connections[i].Connected = false
		self._connections[i]._signal = nil
		self._connections[i]._fn = nil
		self._connections[i] = nil
	end
end

return Signal
