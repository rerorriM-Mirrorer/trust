---------------------------
-- Fork (Queue3, A 2026-12-12): shares each character's Queue lines with the other
-- Trust clients over Windower IPC, so the character the others assist (the party's
-- de facto leader) can show everyone's queue in its Queue window.
--
-- Sent by every character, whether or not its own Queue window is on:
--   "<Name> trustq1\n<assist target name>\n<line>\n<line>..."   on change + heartbeat
--   "<Name> trustq1bye"                                        on unload
-- Trust's IpcRelay reads "<Name> <type> ..." and ignores types it doesn't know, so
-- these pass through it harmlessly. The "(2s)" timer on Now is left out of what is sent,
-- so a running action doesn't send every second.
--
-- Automatic party view: this character shows the others' queues when at least one
-- other character (heard from recently) assists it.
--
-- options: send(text), name(), assist() -> name, lines() -> own queue lines,
--          clock() seconds, can_send() / can_receive() (IpcMode)
-- @class module
-- @name QueueShare

local QueueShare = {}
QueueShare.__index = QueueShare

-- Tunables (E6)
QueueShare.SendCheck = 0.5   -- s between checks for changed lines
QueueShare.Heartbeat = 3     -- s: resend unchanged lines so others know we're alive
QueueShare.Stale = 7         -- s without a message: that character shows "(no update)"
QueueShare.Forget = 30       -- s without a message: that character is dropped
QueueShare.Tag = 'trustq1'

local function yes() return true end

function QueueShare.new(options)
    local self = setmetatable({}, QueueShare)
    self.options = options
    self.can_send = options.can_send or yes
    self.can_receive = options.can_receive or yes
    self.peers = {}
    self.next_check = 0
    self.next_heartbeat = 0
    self.sent = nil
    return self
end

-- What gets sent: own lines without the running seconds on Now.
function QueueShare.outgoing(lines)
    local out = {}
    for i, line in ipairs(lines or {}) do
        out[i] = (i == 1) and line:gsub(' %(%d+s%)$', '') or line
    end
    return out
end

function QueueShare.encode(name, assist, lines)
    return name..' '..QueueShare.Tag..'\n'..(assist or '')..'\n'..table.concat(lines, '\n')
end

---
-- Called every frame; sends when the lines (or assist target) changed, or on heartbeat.
--
function QueueShare:tick()
    local now = self.options.clock()
    if now < self.next_check then return end
    self.next_check = now + QueueShare.SendCheck
    local name = self.options.name()
    if not name or not self.can_send() then return end
    local ok, lines = pcall(self.options.lines)
    if not ok or type(lines) ~= 'table' then return end
    local ok2, assist = pcall(self.options.assist)
    local text = QueueShare.encode(name, ok2 and assist or '', QueueShare.outgoing(lines))
    if text ~= self.sent or now >= self.next_heartbeat then
        self.options.send(text)
        self.sent = text
        self.next_heartbeat = now + QueueShare.Heartbeat
    end
end

---
-- Handles any IPC message; returns true if it was a queue message.
--
function QueueShare:receive(message)
    if type(message) ~= 'string' or not self.can_receive() then return false end
    local name = message:match('^(%S+) '..QueueShare.Tag..'bye$')
    if name then
        self.peers[name] = nil
        return true
    end
    local sender, body = message:match('^(%S+) '..QueueShare.Tag..'\n(.*)$')
    if not sender then return false end
    if sender == self.options.name() then return true end
    local parts = {}
    for part in (body..'\n'):gmatch('([^\n]*)\n') do parts[#parts + 1] = part end
    local assist = table.remove(parts, 1)
    self.peers[sender] = { assist = assist ~= '' and assist or nil, lines = parts, at = self.options.clock() }
    return true
end

function QueueShare:close()
    local name = self.options.name()
    if name and self.can_send() then
        self.options.send(name..' '..QueueShare.Tag..'bye')
    end
end

local function forget_old(self, now)
    for name, peer in pairs(self.peers) do
        if now - peer.at > QueueShare.Forget then self.peers[name] = nil end
    end
end

---
-- Names of characters (heard from within Stale) that assist this character.
--
function QueueShare:followers()
    local now, me = self.options.clock(), self.options.name()
    forget_old(self, now)
    local names = {}
    for name, peer in pairs(self.peers) do
        if peer.assist == me and now - peer.at <= QueueShare.Stale then names[#names + 1] = name end
    end
    table.sort(names)
    return names
end

function QueueShare:is_leader()
    return #self:followers() > 0
end

---
-- The others' queues for the party view, by name: Now and Holding only.
-- { { name = 'Myrr', stale = false, lines = { 'Now: ...', 'Holding: ...' } }, ... }
--
function QueueShare:blocks(full)
    local now = self.options.clock()
    forget_old(self, now)
    local names = {}
    for name in pairs(self.peers) do names[#names + 1] = name end
    table.sort(names)
    local blocks = {}
    for _, name in ipairs(names) do
        local peer = self.peers[name]
        local block = { name = name, stale = now - peer.at > QueueShare.Stale, lines = {} }
        if not block.stale then
            for _, line in ipairs(peer.lines) do
                -- Queue5: full view keeps every row; compact keeps Now and Holding.
                if full or line:find('^Now:') or line:find('^Holding') then block.lines[#block.lines + 1] = line end
            end
        end
        blocks[#blocks + 1] = block
    end
    return blocks
end

---
-- Rows for the Queue window: own lines, then (as leader) a header and the condensed
-- lines for each other character.
--
function QueueShare:rows(own_lines, full)
    if not self:is_leader() then return own_lines end
    local rows = { self.options.name() }
    for _, line in ipairs(own_lines) do rows[#rows + 1] = line end
    for _, block in ipairs(self:blocks(full)) do
        rows[#rows + 1] = block.stale and (block.name..' (no update)') or block.name
        for _, line in ipairs(block.lines) do rows[#rows + 1] = line end
    end
    return rows
end

return QueueShare
