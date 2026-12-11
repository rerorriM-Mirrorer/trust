---------------------------
-- Fork (Chain1): //trust chain, the party skillchain commands (menu comes in batch 2).
--   //trust chain                       -> status
--   //trust chain on|off                -> party skillchains on every client
--   //trust chain closer add <Member:Ability|Ability> [position]
--   //trust chain closer remove|toggle|up|down <number>
--   //trust chain closer list
--   //trust chain fallback closers|any  -> hold for a listed closer, or make any chain meanwhile
--   //trust chain hold3 on|off          -> save TP for a 3-step chain when the party can make one
--   //trust chain aoe on|off|list|add <name>|remove <name>|reset
--   //trust chain hold on|off           -> pause Trust's other actions while your step is coming up
--   //trust chain debug on|off
local TrustCommands = require('cylibs/trust/commands/trust_commands')
local PartyChain = require('cylibs/trust/chain/party_chain')
local coordinator = require('cylibs/trust/chain/coordinator')

local ChainCommands = setmetatable({}, {__index = TrustCommands })
ChainCommands.__index = ChainCommands
ChainCommands.__class = "ChainCommands"

function ChainCommands.new()
    local self = setmetatable(TrustCommands.new(), ChainCommands)
    self:add_command('default', self.handle_status, 'Party skillchain status and closers')
    self:add_command('status', self.handle_status, 'Party skillchain status and closers')
    self:add_command('on', self.handle_on, 'Party skillchains on (every client)')
    self:add_command('off', self.handle_off, 'Party skillchains off (every client)')
    self:add_command('closer', self.handle_closer, 'Closers: add|remove|toggle|up|down|list', L{ 'add|remove|toggle|up|down|list', '<value>' })
    self:add_command('fallback', self.handle_fallback, 'closers = hold for a listed closer; any = make any chain meanwhile', L{ 'closers|any' })
    self:add_command('hold3', self.handle_hold3, 'Save TP for a 3-step chain', L{ 'on|off' })
    self:add_command('aoe', self.handle_aoe, 'AoE weapon skills: on|off|list|add|remove|reset', L{ 'on|off|list|add|remove|reset', '<name>' })
    self:add_command('hold', self.handle_hold, 'Pause other Trust actions while your step is coming up', L{ 'on|off' })
    self:add_command('grace', self.handle_grace, 'Seconds after the window opens before a step fires (default 0)', L{ '<seconds>' })
    self:add_command('debug', self.handle_debug, 'Planner messages in chat', L{ 'on|off' })
    return self
end

function ChainCommands:get_command_name()
    return 'chain'
end

function ChainCommands:get_localized_command_name()
    return 'Party Skillchains'
end

local function chain()
    local c = PartyChain.current()
    if not c or not c.sc then return nil, 'Party skillchains are not loaded.' end
    return c
end

local function onoff(value)
    if value == 'on' or value == 'true' then return true end
    if value == 'off' or value == 'false' then return false end
    return nil
end

local function set(key, value)
    local c, err = chain()
    if not c then return false, err end
    if not c.sc:set_everywhere(key, value) then return false, 'Could not set ' .. key .. '.' end
    return true, nil
end

-- "Cioara:Predator Claws" -> { member, ability } with the game's spelling, or nil + reason.
local function resolve_closer(c, text)
    local member, name = text:match('^([^:]+):(.+)$')
    if not member then name = text end
    name = name:gsub('^%s+', ''):gsub('%s+$', '')
    local res = require('resources')
    local lower = name:lower()
    local kind, found
    for _, r in pairs(res.weapon_skills) do
        if type(r) == 'table' and r.en and r.en:lower() == lower then kind, found = 'ws', r; break end
    end
    if not found then
        for _, r in pairs(res.job_abilities) do
            if type(r) == 'table' and r.en and r.en:lower() == lower and r.type == 'BloodPactRage' then kind, found = 'bp', r; break end
        end
    end
    if not found then return nil, 'No weapon skill or Blood Pact: Rage named "' .. name .. '".' end
    if c.sc.data and #c.sc.data.props(kind, found.id) == 0 then
        return nil, found.en .. ' has no skillchain properties.'
    end
    if member then
        member = member:gsub('^%s+', ''):gsub('%s+$', '')
        member = member:sub(1, 1):upper() .. member:sub(2):lower()
    end
    return { enabled = true, member = member, ability = found.en }
end

function ChainCommands:handle_status()
    local c, err = chain()
    if not c then return false, err end
    local s = c.settings
    local lines = {
        string.format('Party skillchains %s | fallback %s | hold3 %s | AoE WS %s | window hold %s',
            s.enabled and 'ON' or 'OFF', s.closers_only ~= false and 'closers' or 'any',
            s.hold_for_three and 'on' or 'off', s.allow_aoe and 'on' or 'off', s.hold_queue ~= false and 'on' or 'off'),
    }
    local closers = c:closers()
    if #closers == 0 then
        lines[#lines + 1] = 'Closers: none (Skillchains menu, or //trust chain closer add Cioara:Predator Claws)'
    end
    for i, entry in ipairs(closers) do
        lines[#lines + 1] = string.format('%d. [%s] %s%s - %s', i, entry.enabled and 'on' or 'off',
            entry.member and (entry.member .. ' ') or 'Anyone: ', entry.ability, c.sc:closer_state(entry))
    end
    lines[#lines + 1] = 'Last plan: ' .. tostring(c.sc.last_plan) .. ' | Last result: ' .. tostring(c.sc.last_result)
    for _, line in ipairs(lines) do
        if addon_system_message then addon_system_message(line) else windower.add_to_chat(122, line) end
    end
    return true, nil
end

function ChainCommands:handle_on() return set('enabled', 'true') end
function ChainCommands:handle_off() return set('enabled', 'false') end

function ChainCommands:handle_closer(_, verb, ...)
    local c, err = chain()
    if not c then return false, err end
    local rest = table.concat({ ... }, ' ')
    local list = c:closers()
    if verb == nil or verb == 'list' then return self:handle_status() end
    if verb == 'add' then
        local position = tonumber(rest:match('%s(%d+)$'))
        if position then rest = rest:gsub('%s%d+$', '') end
        if rest == '' then return false, 'Usage: //trust chain closer add <Member:Ability|Ability> [position]' end
        local entry, why = resolve_closer(c, rest)
        if not entry then return false, why end
        for _, e in ipairs(list) do
            if e.ability == entry.ability and (e.member or '') == (entry.member or '') then
                return false, entry.ability .. ' is already on the list.'
            end
        end
        position = math.max(1, math.min(position or (#list + 1), #list + 1))
        table.insert(list, position, entry)
        c:set_closers(list)
        return true, string.format('Closer %d: %s%s', position, entry.member and (entry.member .. ' ') or '', entry.ability)
    end
    local n = tonumber(rest)
    if not n or not list[n] then return false, 'Usage: //trust chain closer ' .. tostring(verb) .. ' <number> (see //trust chain)' end
    if verb == 'remove' then
        local removed = table.remove(list, n)
        c:set_closers(list)
        return true, 'Removed ' .. removed.ability .. '.'
    elseif verb == 'toggle' then
        list[n].enabled = not list[n].enabled
        c:set_closers(list)
        return true, list[n].ability .. (list[n].enabled and ' on.' or ' off.')
    elseif verb == 'up' or verb == 'down' then
        local m = verb == 'up' and n - 1 or n + 1
        if not list[m] then return true, 'Already at the ' .. (verb == 'up' and 'top.' or 'bottom.') end
        list[n], list[m] = list[m], list[n]
        c:set_closers(list)
        return true, list[m].ability .. ' is now ' .. m .. '.'
    end
    return false, 'Usage: //trust chain closer add|remove|toggle|up|down|list'
end

function ChainCommands:handle_fallback(_, value)
    if value == 'closers' then return set('closers_only', 'true') end
    if value == 'any' then return set('closers_only', 'false') end
    return false, 'Usage: //trust chain fallback closers|any'
end

function ChainCommands:handle_hold3(_, value)
    local v = onoff(value)
    if v == nil then return false, 'Usage: //trust chain hold3 on|off' end
    return set('hold_for_three', tostring(v))
end

function ChainCommands:handle_hold(_, value)
    local v = onoff(value)
    if v == nil then return false, 'Usage: //trust chain hold on|off' end
    return set('hold_queue', tostring(v))
end

-- Fork (Chain3): live timing tune, shared with every client like the other chain settings.
function ChainCommands:handle_grace(_, value)
    local n = tonumber(value)
    if n == nil or n < 0 or n > 3 then return false, 'Usage: //trust chain grace <seconds 0-3>' end
    return set('grace', tostring(n))
end

function ChainCommands:handle_debug(_, value)
    local v = onoff(value)
    if v == nil then return false, 'Usage: //trust chain debug on|off' end
    return set('debug', tostring(v))
end

function ChainCommands:handle_aoe(_, verb, ...)
    local c, err = chain()
    if not c then return false, err end
    local v = onoff(verb)
    if v ~= nil then return set('allow_aoe', tostring(v)) end
    local names = coordinator.split_list(c.settings.aoe_ws)
    local name = table.concat({ ... }, ' ')
    if verb == nil or verb == 'list' then
        return true, 'AoE weapon skills (' .. (c.settings.allow_aoe and 'allowed' or 'never used') .. '): ' .. table.concat(names, ', ')
    elseif verb == 'reset' then
        return set('aoe_ws', coordinator.DEFAULT_AOE_WS)
    elseif verb == 'add' or verb == 'remove' then
        local canonical = c.sc:canonical_ws(name)
        if not canonical then return false, 'No weapon skill named "' .. name .. '".' end
        local out, present = {}, false
        for _, n in ipairs(names) do
            if n:lower() == canonical:lower() then present = true
                if verb == 'add' then out[#out + 1] = n end
            else out[#out + 1] = n end
        end
        if verb == 'add' and not present then out[#out + 1] = canonical end
        return set('aoe_ws', table.concat(out, ','))
    end
    return false, 'Usage: //trust chain aoe on|off|list|add <name>|remove <name>|reset'
end

return ChainCommands
