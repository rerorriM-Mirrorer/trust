---------------------------
-- Fork addition (Siphon1): A's SmartSiphon sequence as one Trust action.
--   1. Pick the best known spirit for the day and weather (cylibs/trust/smn/siphon_logic.lua).
--   2. If another pet is out, Release it and wait until it is gone.
--   3. Summon the spirit and wait until it is actually out as the pet.
--   4. Wait SettleSeconds more (the game refuses job abilities while the spirit is still
--      arriving; SmartSiphon's 0.8 s was refused almost every time in A's 2026-12-07/08 logs).
--   5. Elemental Siphon. No result and Siphon still ready after RetrySeconds -> send it once more.
--   6. Release the spirit (ReleaseSpirit). Trust's Auto Avatar Mode then summons the avatar as usual.
-- Each step waits for the game to show the previous step happened (pet gone, pet out, recast
-- started) instead of a fixed timer. Because this runs inside Trust's own queue, Trust does
-- nothing else meanwhile, and manual_input sees these commands as Trust's own (own_names).
-- @class module
-- @name ElementalSiphonAction

local siphon_logic = require('cylibs/trust/smn/siphon_logic')

local Action = require('cylibs/actions/action')
local ElementalSiphonAction = setmetatable({}, { __index = Action })
ElementalSiphonAction.__index = ElementalSiphonAction
ElementalSiphonAction.__type = "ElementalSiphonAction"
ElementalSiphonAction.__class = "ElementalSiphonAction"

-- Tunables (//trust siphon settle|retry <seconds> changes the first two until reload)
ElementalSiphonAction.SettleSeconds = 1.5        -- s after the spirit appears before Siphon (default 1.5)
ElementalSiphonAction.RetrySeconds = 1.2         -- s without a Siphon result before sending it again (default 1.2)
ElementalSiphonAction.MaxSiphonSends = 2         -- Siphon commands per run, first one included (default 2)
ElementalSiphonAction.AfterSiphonSeconds = 1.5   -- s after Siphon before releasing the spirit (default 1.5)
ElementalSiphonAction.ReleaseSettleSeconds = 0.6 -- s after a pet is gone before summoning (default 0.6)
ElementalSiphonAction.ReleaseResendSeconds = 2.0 -- s before sending an unanswered Release once more (default 2.0)
ElementalSiphonAction.SummonRetries = 1          -- extra summon casts after an interruption (default 1)
ElementalSiphonAction.ReleaseSpirit = true       -- release the spirit afterwards (default on)

-- Longest each step may take before the run gives up (seconds).
local STAGE_TIMEOUT = { release_initial = 6, settle_before_summon = 4, summon = 15, before_siphon = 4,
                        siphon = 6, after_siphon = 4, release_final = 6 }

local CAST_INTERRUPTED = 28787
local SIPHON_MP_MESSAGES = { [451] = true, [25] = true, [276] = true, [358] = true }
local SIPHON_DONE_MESSAGES = { [283] = true, [100] = true, [119] = true }   -- no effect / used

-------
-- The game, as this action sees it. Tests replace these; the defaults talk to Windower.
local function default_env()
    local socket_ok, socket = pcall(require, 'socket')
    return {
        now = socket_ok and socket and socket.gettime or os.time,
        player = function() return windower.ffxi.get_player() end,
        pet = function() return windower.ffxi.get_mob_by_target('pet') end,
        recast = function()
            local r = windower.ffxi.get_ability_recasts()
            return r and r[siphon_logic.SIPHON_RECAST_ID]
        end,
        conditions = function()
            local res = require('resources')
            local info = windower.ffxi.get_info()
            if not info or not info.logged_in then return nil end
            local day, weather = res.days[info.day], res.weather[info.weather]
            if not day or not weather then return nil end
            return { zone = info.zone, day_name = day.en or tostring(info.day), day_id = day.element,
                     weather_name = weather.en or tostring(info.weather), weather_id = weather.element,
                     intensity = weather.intensity or 0 }
        end,
        known_spirits = function(player)
            -- Learned and level-appropriate spirit spells, as {[element id] = {spell_id, mp_cost}}.
            local res = require('resources')
            local learned = windower.ffxi.get_spells() or {}
            local owned = {}
            for id, entry in pairs(siphon_logic.elements) do
                local spell = res.spells:with('en', entry.spirit)
                if spell and learned[spell.id] then
                    local needed = spell.levels and spell.levels[15]
                    if needed == nil or (player.main_job_level or 0) >= needed then
                        owned[id] = { spell_id = spell.id, mp_cost = spell.mp_cost }
                    end
                end
            end
            return owned
        end,
        send = function(command) windower.chat.input(command) end,
        say = function(text, is_error)
            -- Fork (Quiet2): Siphon Messages Off hides progress lines, never problems.
            if not is_error and state and state.SiphonMessagesMode and state.SiphonMessagesMode.value == 'Off' then return end
            if is_error and addon_system_error then addon_system_error(text)
            elseif addon_system_message then addon_system_message(text)
            else windower.add_to_chat(122, text) end
        end,
    }
end
ElementalSiphonAction.default_env = default_env

-------
-- @tparam table opts { manual = true when started by //trust siphon, env = test override }
function ElementalSiphonAction.new(opts)
    opts = opts or {}
    local self = setmetatable(Action.new(0, 0, 0, nil, L{}), ElementalSiphonAction)
    self.env = opts.env or default_env()
    self.manual = false            -- not a ManualAction (manual_input uses that flag)
    self.started_by_command = opts.manual == true
    self.act_exempt = true         -- runs between fights too (Act gate)
    self.priority = ActionPriority.high
    self.identifier = 'elemental_siphon'
    self.own_names = { ['Release'] = true, ['Elemental Siphon'] = true }
    self.siphon_sends = 0
    self.summon_retries_left = ElementalSiphonAction.SummonRetries
    return self
end

function ElementalSiphonAction:get_max_duration()
    return 45
end

function ElementalSiphonAction:gettype()
    return "elementalsiphonaction"
end

function ElementalSiphonAction:getidentifier()
    return self.identifier
end

function ElementalSiphonAction:is_equal(action)
    return action ~= nil and action.__type == ElementalSiphonAction.__type
end

function ElementalSiphonAction:tostring()
    return 'Elemental Siphon'..(self.selected and (' ('..self.selected..')') or '')
end

function ElementalSiphonAction:stage_name()
    return self.stage or 'idle'
end

-------
-- Checks and the first step. Returns false (and reports why) when it can't start.
function ElementalSiphonAction:begin()
    local env = self.env
    local player = env.player()
    if not player or player.main_job ~= 'SMN' or (player.main_job_level or 0) < 50 then
        return self:finish(false, 'Elemental Siphon needs SMN 50 or higher as main job.')
    end
    if player.vitals and player.vitals.hp and player.vitals.hp <= 0 then
        return self:finish(false, 'Cannot siphon while knocked out.')
    end
    local recast = env.recast()
    if recast == nil then return self:finish(false, 'Elemental Siphon recast is not loaded yet.') end
    if recast > 0 then return self:finish(false, 'Elemental Siphon recast: '..math.ceil(recast)..' s.') end
    local c = env.conditions()
    if not c then return self:finish(false, 'Day and weather are not available.') end
    local pet = env.pet()
    if pet and not siphon_logic.spirit_element(pet.name) and not self:is_avatar(pet.name) then
        return self:finish(false, 'Unknown pet ('..tostring(pet.name)..'); not releasing it.')
    end
    local owned = env.known_spirits(player)
    local chosen, score = siphon_logic.select(owned, c, pet and pet.name)
    if not chosen then return self:finish(false, 'No learned elemental spirit found.') end

    self.actor_id = player.id
    self.zone = c.zone
    self.selected = siphon_logic.elements[chosen].spirit
    self.spirit_spell = owned[chosen].spell_id
    self.spirit_cost = owned[chosen].mp_cost
    self.own_names[self.selected] = true

    local already_out = pet and siphon_logic.normalized(pet.name) == siphon_logic.normalized(self.selected)
    local mp = player.vitals and player.vitals.mp
    if not already_out and self.spirit_cost and mp and mp < self.spirit_cost then
        return self:finish(false, self.selected..' needs '..self.spirit_cost..' MP; you have '..mp..'.')
    end
    env.say('Siphon: '..c.day_name..' / '..c.weather_name..' - '..self.selected
        ..' ('..(score >= 100 and '+' or '')..(score - 100)..'%)')

    if already_out then
        self.spirit_id = pet.id
        self:enter('before_siphon')
    elseif pet then
        self:release(pet, 'release_initial')
    else
        self:summon()
    end
    return true
end

local AVATARS = { carbuncle = true, fenrir = true, diabolos = true, ifrit = true, titan = true,
                  leviathan = true, garuda = true, shiva = true, ramuh = true, caitsith = true,
                  siren = true, atomos = true, alexander = true, odin = true }
function ElementalSiphonAction:is_avatar(name)
    return AVATARS[siphon_logic.normalized(name)] == true
end

function ElementalSiphonAction:enter(stage)
    self.stage = stage
    self.entered = self.env.now()
end

function ElementalSiphonAction:release(pet, stage)
    self.release_pet_id = pet.id
    self.release_pet_name = pet.name
    self.release_sends = 1
    self:enter(stage)
    self.env.send('/pet "Release" <me>')
end

function ElementalSiphonAction:summon()
    self:enter('summon')
    self.cast_started = false
    self.env.send('/ma "'..self.selected..'" <me>')
end

function ElementalSiphonAction:send_siphon()
    self.siphon_sends = self.siphon_sends + 1
    self.siphon_sent_at = self.env.now()
    self.env.send('/ja "Elemental Siphon" <me>')
end

function ElementalSiphonAction:result_text()
    if self.siphon_mp then return 'restored '..self.siphon_mp..' MP' end
    if self.siphon_no_effect then return 'had no effect' end
    if self.siphon_done then return 'used (MP return not seen)' end
    return nil
end

-------
-- One step of the state machine; called every frame while running (and by tests).
function ElementalSiphonAction:step()
    if self.completed or not self.stage then return end
    local env = self.env
    local now = env.now()
    local player = env.player()
    if not player or player.main_job ~= 'SMN' then return self:finish(false, 'Stopped: job changed.') end
    if player.vitals and player.vitals.hp and player.vitals.hp <= 0 then
        return self:finish(false, 'Stopped: knocked out.')
    end
    local limit = STAGE_TIMEOUT[self.stage]
    if limit and now - self.entered > limit then return self:finish(false, self:timeout_reason()) end

    local pet = env.pet()
    local pet_name = pet and siphon_logic.normalized(pet.name)
    local elapsed = now - self.entered

    if self.stage == 'release_initial' or self.stage == 'release_final' then
        if not pet then
            if self.stage == 'release_initial' then
                self:enter('settle_before_summon')
            else
                return self:finish(true)
            end
        elseif pet.id ~= self.release_pet_id then
            return self:finish(false, 'A different pet appeared while releasing.')
        elseif self.release_sends < 2 and elapsed >= ElementalSiphonAction.ReleaseResendSeconds then
            self.release_sends = 2
            env.send('/pet "Release" <me>')
        end
    elseif self.stage == 'settle_before_summon' then
        if pet then return self:finish(false, 'Another pet appeared; not replacing it.') end
        if elapsed >= ElementalSiphonAction.ReleaseSettleSeconds then self:summon() end
    elseif self.stage == 'summon' then
        if pet and pet_name ~= siphon_logic.normalized(self.selected) then
            return self:finish(false, 'Unexpected pet appeared ('..pet.name..').')
        end
        if pet and pet.id then
            self.spirit_id = pet.id
            self:enter('before_siphon')
        end
    elseif self.stage == 'retry_summon' then
        if pet then return self:finish(false, 'A pet appeared before the summon retry.') end
        if elapsed >= 1.0 then self:summon() end
    elseif self.stage == 'before_siphon' then
        if not pet or pet.id ~= self.spirit_id then return self:finish(false, self.selected..' is gone.') end
        if elapsed >= ElementalSiphonAction.SettleSeconds then
            if env.recast() ~= 0 then return self:finish(false, 'Elemental Siphon is no longer ready.') end
            self:enter('siphon')
            self:send_siphon()
        end
    elseif self.stage == 'siphon' then
        local recast = env.recast()
        if self.siphon_done or (recast and recast > 0) then
            self:enter('after_siphon')
        elseif not pet or pet.id ~= self.spirit_id then
            return self:finish(false, self.selected..' left before Elemental Siphon.')
        elseif now - self.siphon_sent_at >= ElementalSiphonAction.RetrySeconds
                and self.siphon_sends < ElementalSiphonAction.MaxSiphonSends then
            -- Usually the game said "Unable to use job ability" because the spirit was still arriving.
            self:send_siphon()
        end
    elseif self.stage == 'after_siphon' then
        if elapsed >= ElementalSiphonAction.AfterSiphonSeconds then
            if not ElementalSiphonAction.ReleaseSpirit then return self:finish(true) end
            if not pet then return self:finish(true) end
            if pet.id ~= self.spirit_id then return self:finish(true) end
            self:release(pet, 'release_final')
        end
    end
end

function ElementalSiphonAction:timeout_reason()
    local s = self.stage
    if s == 'release_initial' or s == 'release_final' then
        return 'Release of '..tostring(self.release_pet_name)..' not seen.'
    elseif s == 'summon' then
        return self.selected..(self.cast_started and ' cast started but never appeared.' or ' was never cast.')
    elseif s == 'siphon' then
        return 'Elemental Siphon sent '..self.siphon_sends..'x; no result or recast seen.'
    end
    return 'Timed out at '..tostring(s)..'.'
end

-------
-- Own action packets: summon cast start/interruption and the Siphon result.
-- @tparam table act windower.packets.parse_action result
function ElementalSiphonAction:on_action(act)
    if self.completed or not act or act.actor_id ~= self.actor_id then return end
    local target = act.targets and act.targets[1]
    local result = target and target.actions and target.actions[1]
    if act.category == 8 and self.stage == 'summon' then
        if act.param == CAST_INTERRUPTED then
            if self.summon_retries_left > 0 then
                self.summon_retries_left = self.summon_retries_left - 1
                self.env.say('Siphon: '..self.selected..' interrupted; trying once more.')
                self:enter('retry_summon')
            else
                self:finish(false, self.selected..' cast interrupted.')
            end
        elseif result and result.param == self.spirit_spell then
            self.cast_started = true
        end
    elseif act.category == 6 and act.param == siphon_logic.SIPHON_ABILITY_ID and result then
        if SIPHON_MP_MESSAGES[result.message] then
            self.siphon_done, self.siphon_mp = true, result.param
        elseif result.message == 283 then
            self.siphon_done, self.siphon_no_effect = true, true
        elseif SIPHON_DONE_MESSAGES[result.message] then
            self.siphon_done = true
        end
    end
end

-------
-- Ends the run once: stops listening, reports, completes the queue action.
function ElementalSiphonAction:finish(success, reason)
    if self.completed then return false end
    self:detach()
    local result = self:result_text()
    if success then
        self.env.say('Siphon: Elemental Siphon '..(result or 'done')..'.'
            ..(ElementalSiphonAction.ReleaseSpirit and ' Spirit released.' or ''))
    else
        self.env.say('Siphon: '..(result and ('Elemental Siphon '..result..'. ') or '')..(reason or 'stopped.'), not result)
    end
    self.success = success
    self:complete(success)
    return false
end

function ElementalSiphonAction:attach()
    if self.events or not windower or not windower.register_event then return end
    self.events = {
        windower.register_event('prerender', function() self:step() end),
        windower.register_event('incoming chunk', function(id, original, _, injected)
            if id == 0x028 and not injected then self:on_action(windower.packets.parse_action(original)) end
        end),
        windower.register_event('zone change', function() self:finish(false, 'Stopped: zoned.') end),
    }
end

function ElementalSiphonAction:detach()
    if not self.events then return end
    for _, id in ipairs(self.events) do windower.unregister_event(id) end
    self.events = nil
end

function ElementalSiphonAction:perform()
    if self:begin() then self:attach() end
end

function ElementalSiphonAction:cancel()
    if not self.completed then self:detach() end
    Action.cancel(self)
end

function ElementalSiphonAction:destroy()
    self:detach()
    Action.destroy(self)
end

return ElementalSiphonAction
