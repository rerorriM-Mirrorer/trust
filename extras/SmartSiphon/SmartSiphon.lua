-- SmartSiphon: elemental selection and observed Siphon sequencing for Windower 4.
-- Independent of GearSwap and XIVCrossbar.  GearSwap may still handle Siphon gear.
_addon.name = 'SmartSiphon'
_addon.author = 'A'
_addon.version = '0.1.0-test4'
_addon.commands = {'siphon', 'smartsiphon', 'ssiphon'}

require('chat')
local res = require('resources')
local config = require('config')
local packets = require('packets')
local defaults = {restore = false, verbose = false, retry = false}
local settings = config.load(defaults)

-- os.clock() measures CPU time on some Windower hosts, which can make a
-- stopped sequence appear to remain active indefinitely. Prefer wall time.
local socket_ok, socket = pcall(require, 'socket')
local clock = socket_ok and socket and socket.gettime or os.time

-- Windower resource element IDs: Fire, Ice, Wind, Earth, Lightning, Water, Light, Dark.
local elements = {
    [0] = {name='Fire', spirit='Fire Spirit', weak_to=5},
    [1] = {name='Ice', spirit='Ice Spirit', weak_to=0},
    [2] = {name='Wind', spirit='Air Spirit', weak_to=1},
    [3] = {name='Earth', spirit='Earth Spirit', weak_to=2},
    [4] = {name='Lightning', spirit='Thunder Spirit', weak_to=3},
    [5] = {name='Water', spirit='Water Spirit', weak_to=4},
    [6] = {name='Light', spirit='Light Spirit', weak_to=7},
    [7] = {name='Dark', spirit='Dark Spirit', weak_to=6},
}
-- Ties: use an already-summoned spirit first, then Earth as a neutral fallback.
local tie_order = {3, 2, 5, 1, 6, 0, 4, 7}
local siphon_recast_id = 175 -- Recast group, not the job ability's resource ID.
local siphon_ability_id = 232
local cast_start, cast_interrupted = 24931, 28787
local session
local last_tick = 0
local last_release_sent
local last_release_pet
local last_result
local debug_enabled = false
local SPIRIT_BY_NAME = {}
local function normalized(s)
    return type(s) == 'string' and s:lower():gsub('[^%a]', '') or ''
end
for id, entry in pairs(elements) do
    SPIRIT_BY_NAME[normalized(entry.spirit)] = id
end
local avatar_names = {
    carbuncle=true, fenrir=true, diabolos=true, ifrit=true, titan=true,
    leviathan=true, garuda=true, shiva=true, ramuh=true, ['cait sith']=true,
    siren=true,
}

local function display(text, level)
    local heading = string.color('SmartSiphon', 167)
    local arrow = string.color(' -> ', 200)
    local message_color = level == 'error' and 123 or (level == 'debug' and 140 or 0)
    windower.add_to_chat(0, heading .. arrow .. string.color(text, message_color))
end
local function trace(s)
    if debug_enabled then display(s, 'debug') end
end
local function verbose(s)
    if settings.verbose then display(s, 'debug') end
end
local function help()
    local cmds = {
        {'//siphon', 'Replace any running sequence and start from current pet/recast'},
        {'//siphon status', 'Show selection, known spirits and active sequence'},
        {'//siphon restore on|off', 'Remember and resummon previous pet (default: off)'},
        {'//siphon verbose on|off', 'Explain progress and waits in chat (default: off)'},
        {'//siphon retry on|off', 'Retry an interrupted spirit summon once (default: off)'},
        {'//siphon cancel', 'Cancel sequence; do not alter current pet'},
        {'//siphon debug [on|off]', 'Toggle detailed sequence messages'},
        {'//siphon restart', 'Reload the addon'},
        {'//siphon unload', 'Unload the addon'},
        {'//siphon help', 'Show these commands'},
    }
    windower.add_to_chat(0, string.color('SmartSiphon', 167) .. string.color('  Commands', 140))
    for _, cmd in ipairs(cmds) do
        windower.add_to_chat(0, string.color('//siphon', 200) .. string.color(cmd[1]:sub(9), 207) .. string.color(' -> ', 200) .. string.color(cmd[2], 0))
    end
end
local function current_pet()
    return windower.ffxi.get_mob_by_target('pet')
end
local function find_spell(name)
    for id, entry in pairs(res.spells) do
        if entry.en == name or entry.english == name then return id, entry end
    end
end
local function known_elements(player)
    local learned = windower.ffxi.get_spells() or {}
    local owned = {}
    for id = 0, 7 do
        local spell_id, entry = find_spell(elements[id].spirit)
        if entry and learned[spell_id] == true then
            local needed = entry.levels and (entry.levels[15] or entry.levels.SMN)
            if needed == nil or (player.main_job_level or 0) >= needed then owned[id] = true end
        end
    end
    return owned
end
local function conditions()
    local info = windower.ffxi.get_info()
    if not info or not info.logged_in then return nil, 'Not logged in.' end
    local day = res.days[info.day]
    local weather = res.weather[info.weather]
    if not day or not weather then return nil, 'Day/weather information is not available.' end
    return {
        zone = info.zone,
        day_name = day.english or day.en or tostring(info.day),
        day_id = day.element,
        weather_name = weather.english or weather.en or tostring(info.weather),
        weather_id = weather.element,
        intensity = weather.intensity or 0,
    }
end
local function score_element(id, c)
    local spirit = elements[id]
    local score = 100
    if c.day_id == id then score = score + 10
    elseif c.day_id == spirit.weak_to then score = score - 10 end
    if c.intensity > 0 then
        local amount = c.intensity >= 2 and 25 or 10
        if c.weather_id == id then score = score + amount
        elseif c.weather_id == spirit.weak_to then score = score - amount end
    end
    return score
end
local function select_spirit(owned, c, pet)
    local pet_id = pet and SPIRIT_BY_NAME[normalized(pet.name)]
    local best_id, best_score
    for _, id in ipairs(tie_order) do
        if owned[id] then
            local n = score_element(id, c)
            if not best_score or n > best_score or (n == best_score and id == pet_id) then
                best_id, best_score = id, n
            end
        end
    end
    return best_id, best_score
end
local function cooldown()
    local recasts = windower.ffxi.get_ability_recasts()
    return recasts and recasts[siphon_recast_id]
end
local function input(command)
    trace('Sending ' .. command)
    windower.send_command('input ' .. command)
end
local function stage(name, timeout)
    session.stage = name
    session.action = nil
    session.entered = clock()
    session.deadline = session.entered + timeout
    trace('Stage: ' .. name)
end
local function siphon_result(c)
    if c.siphon_mp ~= nil then return 'Elemental Siphon restored ' .. c.siphon_mp .. ' MP.' end
    if c.siphon_no_effect then return 'Elemental Siphon had no effect.' end
    if c.siphon_confirmed then return 'Elemental Siphon confirmed. MP return unconfirmed.' end
    if c.siphon_recast then return 'Elemental Siphon went on cooldown. MP return unconfirmed.' end
end
local function abort(reason)
    local current = session
    session = nil
    local result = current and siphon_result(current)
    if current then
        local pet = current_pet()
        reason = reason .. (pet and (' Current pet is ' .. pet.name .. '.') or ' No pet is currently out.')
    end
    last_result = (result and result .. ' ' or '') .. reason
    display(last_result, 'error')
end
local function complete()
    local c = session
    session = nil
    last_result = siphon_result(c) .. ' ' ..
        (c.restore and c.original and ('Restored ' .. c.original .. '.') or 'No pet retained.')
    display(last_result)
end
local function mp_failure(name, cost, player)
    local mp = player.vitals and player.vitals.mp
    if cost and mp and mp < cost then
        return ('%s requires %d MP. You have %d MP.'):format(name, cost, mp)
    end
end
local function request(name, timeout, command, expected, spell_id)
    stage(name, timeout)
    session.action = {name=expected, spell_id=spell_id}
    verbose(expected .. ' requested.')
    input(command)
end
local function summon(name, spell_id, cost, player, restoring)
    local failure = mp_failure(name, cost, player)
    if failure then abort(failure); return end
    request(restoring and 'restore' or 'summon', 20, '/ma "' .. name .. '" <me>', name, spell_id)
end
local function release(pet, initial)
    session.release_pet_id = pet.id
    session.release_pet_name = pet.name
    if last_release_pet == pet.id and last_release_sent and clock() - last_release_sent < .7 then
        stage(initial and 'release_initial' or 'release_final', 18)
        session.action = {name='Release'}
        verbose('Waiting for the Release already requested for ' .. pet.name .. '.')
        return
    end
    last_release_sent = clock()
    last_release_pet = pet.id
    request(initial and 'release_initial' or 'release_final', 18, '/pet "Release" <me>', 'Release')
end
local function same_pet(pet, id)
    return pet and id ~= nil and pet.id == id
end
local function run()
    -- A new button press always supersedes the previous attempt. Never hold
    -- the button hostage to a stale stage or an unexpired timeout.
    if session then display('Previous attempt cancelled (' .. session.stage .. '); starting fresh.') end
    session = nil
    last_tick = 0
    local player = windower.ffxi.get_player()
    local c, err = conditions()
    if not c then display(err, 'error'); return end
    if not player or player.main_job ~= 'SMN' or (player.main_job_level or 0) < 50 then
        display('Elemental Siphon requires SMN level 50 or higher.', 'error'); return
    end
    if player.vitals and player.vitals.hp and player.vitals.hp <= 0 then
        display('Cannot siphon while incapacitated.', 'error'); return
    end
    local recast = cooldown()
    if recast == nil then
        display('Elemental Siphon recast is unavailable; try again once ability data loads.', 'error'); return
    elseif recast > 0 then
        display('Elemental Siphon recast: ' .. tostring(math.ceil(recast)) .. 's.', 'error'); return
    end
    local pet = current_pet()
    if pet and not SPIRIT_BY_NAME[normalized(pet.name)] and not avatar_names[pet.name:lower()] then
        display('Unknown active pet (' .. pet.name .. '); refusing to release it.', 'error'); return
    end
    local owned = known_elements(player)
    local chosen, score = select_spirit(owned, c, pet)
    if not chosen then
        display('No learned, level-appropriate elemental spirit spells found.', 'error'); return
    end
    local selected = elements[chosen].spirit
    local spell_id, spell = find_spell(selected)
    local already_out = pet and normalized(pet.name) == normalized(selected)
    local failure = not already_out and mp_failure(selected, spell.mp_cost, player)
    if failure then abort(failure .. (pet and (' ' .. pet.name .. ' is still out.') or '')); return end
    if pet and not pet.id then abort('Current pet could not be identified. Try again.'); return end
    session = {selected=selected, original=(settings.restore and pet and pet.name or nil),
        restore=settings.restore == true, zone=c.zone, actor_id=player.id,
        spirit_spell=spell_id, spirit_cost=spell.mp_cost}
    display(c.day_name .. ' / ' .. c.weather_name .. ' · ' .. selected ..
        ' (' .. (score >= 100 and '+' or '') .. tostring(score - 100) .. '%)')
    if already_out then
        session.spirit_id = pet.id
        verbose(pet.name .. ' is already out.')
        stage('before_siphon', 3)
    elseif pet then
        release(pet, true)
    else
        -- A just-sent Release from an earlier attempt may still be settling.
        -- The new attempt is fresh, but avoid immediately racing that command.
        if last_release_sent and clock() - last_release_sent < .7 then
            stage('settle_before_summon', 4)
        else
            summon(selected, spell_id, spell.mp_cost, player)
        end
    end
end
local function interrupted()
    local c = session
    local action = c and c.action
    if not action or not action.casting then return end
    local reason = action.name .. ' cast interrupted.'
    if c.stage == 'summon' and settings.retry and not c.retry_used and not action.competing then
        verbose(reason .. ' Waiting for a clear moment to retry.')
        stage('retry_summon', 4)
        c.retry_quiet_since = clock()
    else
        abort(c.retry_used and (action.name .. ' cast interrupted again.') or reason)
    end
end
local function retry_summon(c, player, now)
    if not settings.retry then abort('Interrupted summon retry turned off.'); return end
    local me = windower.ffxi.get_mob_by_target('me')
    if me and me.x and me.y then
        if not c.retry_x or math.abs(me.x - c.retry_x) + math.abs(me.y - c.retry_y) > .01 then
            c.retry_x, c.retry_y = me.x, me.y
            c.retry_quiet_since = now
        end
    end
    local recasts = windower.ffxi.get_spell_recasts()
    if now - c.retry_quiet_since < .6 or not recasts or recasts[c.spirit_spell] ~= 0 then return end
    local failure = mp_failure(c.selected, c.spirit_cost, player)
    if failure then abort(failure); return end
    if cooldown() ~= 0 then abort('Siphon is no longer ready. Summon retry cancelled.'); return end
    c.retry_used = true
    verbose('Retrying ' .. c.selected .. ' (1/1).')
    summon(c.selected, c.spirit_spell, c.spirit_cost, player)
end
local function timeout_reason(c)
    if c.stage == 'retry_summon' then return c.selected .. ' cast interrupted. No clear opening to retry.' end
    if c.stage == 'siphon' then return 'Elemental Siphon requested. No result or recast change observed.' end
    if c.stage == 'release_initial' or c.stage == 'release_final' then
        return 'Release of ' .. c.release_pet_name .. ' unconfirmed.'
    end
    if c.stage == 'summon' or c.stage == 'restore' then
        local action = c.action
        if action.finished then return action.name .. ' cast ended. Pet appearance unconfirmed.' end
        if action.casting then return action.name .. ' cast started. No result observed.' end
        return action.name .. ' requested. No cast or pet appearance observed.'
    end
    return 'Timed out at ' .. c.stage .. '.'
end
local function tick()
    if not session then return end
    local now = clock()
    if now - last_tick < .10 then return end
    last_tick = now
    local c = session
    local player = windower.ffxi.get_player()
    local info = windower.ffxi.get_info()
    if not player or not info or not info.logged_in or player.main_job ~= 'SMN' or info.zone ~= c.zone then
        abort('Session cancelled: job or zone changed.'); return
    end
    if player.vitals and player.vitals.hp and player.vitals.hp <= 0 then
        abort('Session cancelled: character incapacitated.'); return
    end
    if now > c.deadline then
        abort(timeout_reason(c)); return
    end
    local pet = current_pet()
    local pet_name = pet and normalized(pet.name) or nil
    if c.stage == 'release_initial' or c.stage == 'release_final' then
        if not pet then
            verbose(c.release_pet_name .. ' is gone.')
            stage(c.stage == 'release_initial' and 'settle_before_summon' or 'settle_before_restore', 4)
        elseif not same_pet(pet, c.release_pet_id) then
            abort('Pet changed while waiting for Release.')
        end
    elseif c.stage == 'settle_before_summon' and now - c.entered >= .6 then
        if last_release_sent and now - last_release_sent < .7 then return end
        if pet then abort('Another pet appeared; refusing to replace it.'); return end
        summon(c.selected, c.spirit_spell, c.spirit_cost, player)
    elseif c.stage == 'summon' or c.stage == 'retry_summon' then
        if pet and pet_name ~= normalized(c.selected) then
            abort('Unexpected pet appeared (' .. pet.name .. ').'); return
        end
        if pet and pet.id then
            c.spirit_id = pet.id
            verbose(pet.name .. ' is out.')
            stage('before_siphon', 3)
        elseif not pet and c.stage == 'retry_summon' then
            retry_summon(c, player, now)
        end
    elseif c.stage == 'before_siphon' and now - c.entered >= .8 then
        if not same_pet(pet, c.spirit_id) then abort('Selected spirit no longer present.'); return end
        if cooldown() ~= 0 then abort('Siphon no longer ready; not activating.'); return end
        request('siphon', 18, '/ja "Elemental Siphon" <me>', 'Elemental Siphon')
    elseif c.stage == 'siphon' then
        local recast = cooldown()
        if c.siphon_confirmed or (recast and recast > 0) then
            c.siphon_recast = recast and recast > 0
            if c.siphon_recast then trace('Siphon recast began: ' .. recast .. 's') end
            if not same_pet(pet, c.spirit_id) then
                abort('Selected spirit disappeared before cleanup.')
            else
                verbose(siphon_result(c) .. ' Waiting to Release ' .. pet.name .. '.')
                stage('after_siphon', 4)
            end
        elseif not same_pet(pet, c.spirit_id) then
            abort('Selected spirit disappeared while waiting for Elemental Siphon.')
        end
    elseif c.stage == 'after_siphon' and now - c.entered >= 1.5 then
        if not same_pet(pet, c.spirit_id) then abort('Spirit changed before Release.'); return end
        release(pet, false)
    elseif c.stage == 'settle_before_restore' and now - c.entered >= .6 then
        if last_release_sent and now - last_release_sent < .7 then return end
        if pet then abort('Another pet appeared during cleanup; not restoring automatically.'); return end
        if c.restore and c.original then
            local spell_id, spell = find_spell(c.original)
            summon(c.original, spell_id, spell and spell.mp_cost, player, true)
        else
            complete()
        end
    elseif c.stage == 'restore' then
        if pet and pet_name ~= normalized(c.original) then
            abort('Unexpected pet during restoration (' .. pet.name .. ').'); return
        end
        if pet_name == normalized(c.original) then complete() end
    end
end
local function own_action(act)
    local c = session
    if not act or act.actor_id ~= c.actor_id then return end
    local target = act.targets and act.targets[1]
    local result = target and target.actions and target.actions[1]
    local action = c.action
    if act.category == 8 then
        if act.param == cast_interrupted then
            interrupted()
        elseif act.param == cast_start and result then
            if c.stage == 'retry_summon' then
                if result.param ~= c.spirit_spell or target.id ~= c.actor_id then
                    abort('Summon retry cancelled because another cast started.'); return
                end
                stage('summon', 20)
                c.retry_used = true
                action = {name=c.selected, spell_id=c.spirit_spell}
                c.action = action
            end
            if action and action.spell_id then
                local matches = result.param == action.spell_id and target.id == c.actor_id
                action.casting = matches
                if matches then
                    verbose(action.name .. ' cast started.')
                elseif c.stage == 'summon' then
                    action.competing = true
                end
            end
        end
    elseif act.category == 4 and action and action.spell_id and act.param == action.spell_id and
        target and target.id == c.actor_id then
        if result and (result.message == 29 or result.message == 84) then
            abort('Paralysis stopped ' .. action.name .. '.'); return
        end
        action.casting, action.finished = false, true
        verbose(action.name .. ' cast ended. Waiting for the pet to appear.')
    elseif (c.stage == 'siphon' or c.stage == 'after_siphon') and
        (act.category == 6 or act.category == 14 or act.category == 15) and
        act.param == siphon_ability_id and result and target.id == c.actor_id then
        if result.message == 451 or result.message == 25 or result.message == 276 or result.message == 358 then
            c.siphon_confirmed, c.siphon_mp = true, result.param
        elseif result.message == 283 then
            c.siphon_confirmed, c.siphon_no_effect = true, true
        elseif result.message == 100 or result.message == 119 then
            c.siphon_confirmed = true
        elseif result.message == 29 or result.message == 84 then
            abort('Paralysis stopped Elemental Siphon.')
        end
    end
end
windower.register_event('incoming chunk', function(id, original, modified, injected)
    local c = session
    if not c or not c.actor_id or injected then return end
    if id == 0x028 then
        own_action(windower.packets.parse_action(original))
    elseif id == 0x029 and c.action and c.action.spell_id then
        local message = packets.parse('incoming', original)
        if not message or message.Actor ~= c.actor_id or type(message.Message) ~= 'number' then return end
        local message_id = message.Message % 32768
        if message_id == 16 then
            interrupted()
        elseif message_id == 34 and message['Param 1'] == c.action.spell_id then
            abort('Insufficient MP to cast ' .. c.action.name .. '.')
        end
    end
end)
-- Observe competing input even if Trust intercepts the outgoing packet.
local action_categories = {[0x02]=true, [0x03]=true, [0x07]=true, [0x09]=true, [0x0D]=true, [0x10]=true}
windower.register_event('outgoing chunk', function(id, original)
    local c = session
    if not c or (c.stage ~= 'summon' and c.stage ~= 'retry_summon') then return end
    if id ~= 0x01A and id ~= 0x037 then return end
    local packet = packets.parse('outgoing', original)
    if not packet or (id == 0x01A and not action_categories[packet.Category]) then return end
    local matches = id == 0x01A and packet.Category == 0x03 and
        packet.Param == c.spirit_spell and packet.Target == c.actor_id
    if c.stage == 'retry_summon' then
        if matches then
            stage('summon', 20)
            c.retry_used = true
            c.action = {name=c.selected, spell_id=c.spirit_spell}
            verbose(c.selected .. ' was requested again. Waiting for that cast.')
        else
            abort('Summon retry cancelled because another action was requested.')
        end
    elseif not matches then
        c.action.competing = true
    end
end)
windower.register_event('incoming text', function(original)
    local action = session and session.action
    if not action or action.casting or action.finished or type(original) ~= 'string' then return end
    local line, name = original:lower(), action.name:lower()
    if line:find('trust:', 1, true) then
        if line:find(' is next (replaces ' .. name .. ').', 1, true) and action.queued then
            abort('Trust replaced the queued ' .. action.name .. ' request.')
        elseif line:find('trust: ' .. name .. ' -> ', 1, true) and line:find(' is next', 1, true) then
            if not action.queued then verbose('Trust queued ' .. action.name .. '. Waiting for dispatch.') end
            action.queued = true
        end
    elseif not action.refusal_hint then
        local matches = action.spell_id and line:find('unable to cast spells at this time', 1, true) or
            not action.spell_id and line:find('unable to use job ability', 1, true)
        if matches then
            action.refusal_hint = true
            verbose('Game reported an action refusal. Still waiting for ' .. action.name .. '.')
        end
    end
end)
local function status()
    local player = windower.ffxi.get_player()
    local c, err = conditions()
    if not c or not player then display(err or 'No character data available.', 'error'); return end
    local owned = known_elements(player)
    local names = {}
    for _, id in ipairs(tie_order) do if owned[id] then names[#names+1] = elements[id].name end end
    local pet = current_pet()
    local id, score = select_spirit(owned, c, pet)
    display('Known spirits: ' .. (#names > 0 and table.concat(names, ', ') or 'none'))
    display(c.day_name .. ' / ' .. c.weather_name .. ' · Preferred: ' ..
        (id and (elements[id].spirit .. ' (' .. tostring(score - 100) .. '%)') or 'none'))
    if last_result then display('Last result: ' .. last_result) end
    display('State: ' .. (session and session.stage or 'Idle') ..
        ' · Restore: ' .. (settings.restore and 'on' or 'off') ..
        ' · Verbose: ' .. (settings.verbose and 'on' or 'off') ..
        ' · Retry: ' .. (settings.retry and 'on' or 'off') ..
        ' · Debug: ' .. (debug_enabled and 'on' or 'off'))
end
windower.register_event('addon command', function(...)
    local args = {...}
    local command = args[1] and args[1]:lower() or ''
    if command == '' or command == 'run' then run()
    elseif command == 'help' or command == '?' then help()
    elseif command == 'status' then status()
    elseif defaults[command] ~= nil then
        local next_value = args[2] and args[2]:lower()
        if next_value == 'on' then settings[command] = true
        elseif next_value == 'off' then settings[command] = false
        elseif next_value ~= nil and next_value ~= 'status' then
            display('Usage: //siphon ' .. command .. ' on|off', 'error'); return
        end
        if next_value == 'on' or next_value == 'off' then config.save(settings) end
        local label = command == 'restore' and 'Restore previous pet' or
            (command == 'verbose' and 'Verbose progress' or 'Interrupted summon retry')
        display(label .. ': ' .. (settings[command] and 'on' or 'off') .. '.')
    elseif command == 'cancel' then
        if session then
            local result = siphon_result(session)
            session = nil
            last_result = (result and result .. ' ' or '') .. 'Sequence cancelled.'
            display(last_result)
        else display('No active sequence.') end
    elseif command == 'debug' then
        if args[2] and args[2]:lower() == 'on' then debug_enabled = true
        elseif args[2] and args[2]:lower() == 'off' then debug_enabled = false
        else debug_enabled = not debug_enabled end
        display('Debug ' .. (debug_enabled and 'on' or 'off') .. '.')
    elseif command == 'restart' then
        session = nil
        display('Restarting addon.')
        windower.send_command('lua reload SmartSiphon')
    elseif command == 'unload' then
        session = nil
        display('Unloading addon.')
        windower.send_command('lua unload SmartSiphon')
    else
        display('Unknown command: ' .. command .. '.', 'error')
        help()
    end
end)
windower.register_event('prerender', tick)
for _, event in ipairs({'zone change', 'job change', 'logout'}) do
    windower.register_event(event, function()
        if session then abort('Session cancelled (' .. event .. ').') end
    end)
end
