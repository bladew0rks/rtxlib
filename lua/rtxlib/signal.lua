local SIGNAL = rtxlib.signal

local Connection = {}
Connection.__index = Connection

function Connection:Disconnect()
    if not self.Connected then return end
    self.Connected = false

    local signal = self.signal
    if self.prev then self.prev.next = self.next else signal.head = self.next end
    if self.next then self.next.prev = self.prev else signal.tail = self.prev end
end

local Signal = {}
Signal.__index = Signal

function SIGNAL.New()
    return setmetatable({}, Signal)
end

function SIGNAL.Is(value)
    return getmetatable(value) == Signal
end

function Signal:Connect(fn)
    local conn = setmetatable({ Connected = true, signal = self, fn = fn, prev = self.tail }, Connection)
    if self.tail then self.tail.next = conn else self.head = conn end
    self.tail = conn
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

local function Report(err)
    ErrorNoHaltWithStack(err)
end

function Signal:Fire(...)
    local conn, last = self.head, self.tail
    while conn do
        local nextConn = conn.next
        if conn.Connected then xpcall(conn.fn, Report, ...) end
        if conn == last then break end
        conn = nextConn
    end
end

function Signal:Wait()
    local co = coroutine.running()
    if not co then error("rtxlib.signal: Wait must be called inside a coroutine", 2) end

    self:Once(function(...) coroutine.resume(co, ...) end)
    return coroutine.yield()
end

function Signal:DisconnectAll()
    local conn = self.head
    while conn do
        conn.Connected = false
        conn = conn.next
    end
    self.head, self.tail = nil, nil
end

Signal.Destroy = Signal.DisconnectAll
