---------------------------
-- Fork (Chain1): party skillchains inside Trust. Wires the coordinator (ported from
-- Boom) to Windower: settings in data/chain_settings.xml, IPC between the clients on
-- this PC, action packets, a 0.25 s tick, and Failsafe's refusal line.
--   attach(trust, queue, enabled) -> called from load_trust_commands (job change safe)
--   current()                     -> the live instance (commands, queue gate, menus)
-- Trust's own Skillchains (//trust sc, AutoSkillchainMode) stay separate and should be
-- Off; Boom's skillchain coordinator should be off too (//boom sc off). Boom keeps bursting.
-- @class module
-- @name PartyChain

local coordinator = require('cylibs/trust/chain/coordinator')

local PartyChain = {}
PartyChain.__index = PartyChain

local current = nil

-- Tunables
PartyChain.HoldSlice = 0.35 -- s each frame's queue hold lasts while a step is coming up (default 0.35)

local function colored(text, color)
    text = tostring(text)
    if text.color then return text:color(color) end
    return text
end

local function message(text)
    if addon_system_message then addon_system_message(text) else windower.add_to_chat(122, text) end
end

function PartyChain.attach(trust, queue, enabled)
    if current then
        -- Keep the coordinator (plans survive a job change); just point at the new trust/queue.
        current.trust, current.queue, current.enabled = trust, queue, enabled
        return current
    end
    current = PartyChain.new(trust, queue, enabled)
    return current
end

function PartyChain.current() return current end

function PartyChain.detach()
    if current then current:destroy(); current = nil end
end

-- Queue gate hook (Trust.lua): false while this character's skillchain step is coming up.
function PartyChain.holding()
    return current ~= nil and current.sc ~= nil and current.sc:holding()
end

function PartyChain.new(trust, queue, enabled)
    local self = setmetatable({ trust = trust, queue = queue, enabled = enabled, events = {} }, PartyChain)

    local config = require('config')
    self.settings = config.load('data/chain_settings.xml', coordinator.default_settings)
    -- Fork (Chain3, A 2026-12-11): fire when the window opens (grace 1.0 -> 0), once.
    if (tonumber(self.settings.timing_version) or 0) < 1 then
        self.settings.grace = 0
        self.settings.timing_version = 1
        self.settings:save('all')
    end

    local data, err = require('cylibs/trust/chain/chain_data').load()
    if not data then message('Party skillchains unavailable: ' .. tostring(err)) end

    local manual_input = require('cylibs/trust/manual_input')
    self.sc = coordinator.new({
        windower = windower,
        res = require('resources'),
        data = data,
        settings = self.settings,
        save = function() self.settings:save('all') end,
        now = os.clock,
        schedule = function(fn, delay) coroutine.schedule(fn, delay) end,
        trust_running = function()
            return self.queue ~= nil and self.queue.is_enabled ~= false
                and (self.enabled == nil or self.enabled:getValue() ~= false)
        end,
        expect = function(name) manual_input.expect(name, 4) end,
        chat = {
            message = message,
            notice = function(heading, text) message(heading .. ' ' .. tostring(text)) end,
            debug = function(text) if self.settings.debug then message(text) end end,
            colored = colored,
        },
    })

    self.events[#self.events + 1] = windower.register_event('ipc message', function(msg)
        self.sc:on_ipc(msg)
    end)
    self.events[#self.events + 1] = windower.register_event('incoming chunk', function(id, data_bytes)
        if id ~= 0x028 then return end
        local ok, packet = pcall(windower.packets.parse_action, data_bytes)
        if ok then self.sc:on_action(packet) end
    end)
    self.events[#self.events + 1] = windower.register_event('incoming text', function(original)
        if type(original) == 'string' and original:find('was refused. Waiting for readiness.', 1, true) then
            self.sc.failsafe_at = os.clock()
        end
    end)
    self.events[#self.events + 1] = windower.register_event('prerender', function()
        self.sc:tick()
        -- Window hold: while this character's step is coming up, Trust's queue starts
        -- nothing new (queued actions wait, they are not dropped; your own presses still go).
        if self.queue and self.queue.hold then
            local holding, step = self.sc:holding()
            if holding then
                self.queue:hold(PartyChain.HoldSlice, 'for Skillchain: '..tostring(step and step.name or 'next step'))
            end
        end
    end)
    self.events[#self.events + 1] = windower.register_event('zone change', function()
        self.sc:reset('Zoned')
    end)
    return self
end

function PartyChain:destroy()
    for _, id in ipairs(self.events) do windower.unregister_event(id) end
    self.events = {}
    if self.sc then self.sc:reset('Unloaded') end
end

-------
-- Closer list helpers (commands now, menu in batch 2).

function PartyChain:closers()
    return coordinator.parse_closers(self.settings.closers)
end

function PartyChain:set_closers(list)
    return self.sc:set_everywhere('closers', coordinator.format_closers(list))
end

return PartyChain
