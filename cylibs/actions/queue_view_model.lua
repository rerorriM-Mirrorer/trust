---------------------------
-- Fork (Queue1, A 2026-12-11): what Trust's action queue is doing, in words, for the
-- Queue widget and //trust queue status. Read-only: nothing here changes the queue.
--
-- snapshot(queue, env) returns
--   now  = { label = "Cure IV > Myrr", seconds = 1.2 } or nil
--   next = { "Protect > Self", ... }   (up to max_next, in the order they will run)
--   hold = "silenced" or nil           (why nothing new is starting)
--   last = { label = "Dia > Crab", result = "done"|"failed"|"skipped", age = 3.1 } or nil
--
-- env (all optional, so host tests can stand in for Windower):
--   clock()            seconds, same clock as ActionQueue (os.clock)
--   player()           windower.ffxi.get_player()
--   mob_by_index(i)    windower.ffxi.get_mob_by_index(i)
--   max_next           how many waiting actions to list (default QueueViewModel.MaxNext)
-- @class module
-- @name QueueViewModel

local QueueViewModel = {}

-- Tunables (E6). Changed live with //trust queue next <n>.
QueueViewModel.MaxNext = 3        -- waiting actions listed under Now (rows)
-- Queue4 (A 2026-12-13): Last stays until the next action ends (math.huge = never fades).
QueueViewModel.LastSeconds = math.huge  -- s the Last row stays after an action ends
QueueViewModel.SilenceBuff = 6    -- buff id of Silence

local function default_env(env)
    env = env or {}
    return {
        clock = env.clock or os.clock,
        player = env.player or function() return windower.ffxi.get_player() end,
        mob_by_index = env.mob_by_index or function(i) return windower.ffxi.get_mob_by_index(i) end,
        max_next = env.max_next or QueueViewModel.MaxNext,
    }
end

-- FFXI chat and Windower text want ASCII; actions describe targets with a UTF-8 arrow.
local function ascii(text)
    text = tostring(text or '')
    text = text:gsub('\226\134\146', '>')       -- U+2192 RIGHTWARDS ARROW
    text = text:gsub('[\128-\255]', '')         -- anything else non-ASCII
    text = text:gsub('%s+', ' '):gsub('^ ', ''):gsub(' $', '')
    return text
end
QueueViewModel.ascii = ascii

local function target_name(action, env)
    local index = action.target_index
    if index == nil and action.get_target_index then
        local ok, value = pcall(action.get_target_index, action)
        if ok then index = value end
    end
    if index == nil then return nil end
    local player = env.player()
    if player and player.index == index then return 'Self' end
    local mob = env.mob_by_index(index)
    return mob and mob.name or nil
end

---
-- One action as "Name > Target". Never throws: an action whose target has gone away
-- (its own tostring would fail) still gets a name.
--
function QueueViewModel.label(action, env)
    if action == nil then return '' end
    env = default_env(env)
    local text = action.display_name
    if text == nil or text == '' then
        local ok, value = pcall(function() return action:tostring() end)
        text = ok and value or nil
    end
    if (text == nil or text == '') and action.gettype then
        local ok, value = pcall(function() return action:gettype() end)
        text = ok and value or nil
    end
    text = ascii(text or 'Action')
    if action.manual then text = text..' (yours)' end
    if not text:find('>', 1, true) then
        local target = target_name(action, env)
        if target and target ~= 'Self' then text = text..' > '..target end
    end
    return text
end

local function has_buff(player, buff_id)
    for _, id in ipairs(player and player.buffs or {}) do
        if id == buff_id then return true end
    end
    return false
end

local function is_spell(action)
    if action == nil then return false end
    if action.getspellid then return true end
    -- forced-delay wrapper: Wait, then the real action
    if action.queue and action.queue.it then
        for inner in action.queue:it() do
            if inner.getspellid then return true end
        end
    end
    return false
end

---
-- Why the queue isn't starting anything new, or nil. First match wins, in the order a
-- player would want to know about it.
--
function QueueViewModel.hold_reason(queue, env)
    env = default_env(env)
    if queue == nil then return 'no queue' end
    if not queue.is_enabled then
        local state = queue.control_state
        if state and state ~= 'Active' and state ~= 'Act' then return 'off ('..state..')' end
        return 'off'
    end
    if queue.parked then return 'parked' end
    -- Queue4: movement_suspended (after a stick takeover) only drops Trust's own
    -- movement actions; spells and abilities keep running, so it is not a hold.
    -- //trust queue status reports it instead.
    local now = env.clock()
    if queue.hold_until and now < queue.hold_until then
        return string.format('%s %.1fs', queue.hold_reason or 'hold', queue.hold_until - now)
    end
    if queue.control_state == 'Act' and not queue.act_open then
        return 'Act: waiting for a fight'
    end
    local player = env.player()
    if player and has_buff(player, QueueViewModel.SilenceBuff) then
        for waiting in queue.queue:it() do
            if is_spell(waiting) then return 'silenced' end
        end
        if is_spell(queue.current_action) then return 'silenced' end
    end
    return nil
end

function QueueViewModel.snapshot(queue, env)
    env = default_env(env)
    local result = { next = {} }
    if queue == nil then
        result.hold = 'no queue'
        return result
    end
    local now = env.clock()
    local current = queue.current_action
    if current then
        local started = current.queue_started_at
        result.now = { label = QueueViewModel.label(current, env), seconds = started and math.max(0, now - started) or nil }
    end
    local count = 0
    for waiting in queue.queue:it() do
        if count >= env.max_next then break end
        count = count + 1
        result.next[count] = QueueViewModel.label(waiting, env)
    end
    result.waiting = queue.queue:length()
    result.hold = QueueViewModel.hold_reason(queue, env)
    local last = queue.last_outcome
    if last and now - last.at <= QueueViewModel.LastSeconds then
        result.last = { label = last.label, result = last.result, age = now - last.at }
    end
    return result
end

---
-- The snapshot as lines of text (widget rows and //trust queue status).
--
-- Queue4 (A 2026-12-13): Holding sits where Now would be (right under a running action,
-- or first when nothing runs). The Queue window drops the Now:/Next: labels and shows
-- them by colour; chat and the party share keep them.
function QueueViewModel.lines(snapshot)
    local lines = {}
    if snapshot.now then
        local seconds = snapshot.now.seconds and string.format(' (%.0fs)', snapshot.now.seconds) or ''
        lines[#lines + 1] = 'Now: '..snapshot.now.label..seconds
    end
    if snapshot.hold then lines[#lines + 1] = 'Holding: '..snapshot.hold end
    if not snapshot.now and not snapshot.hold then lines[#lines + 1] = 'Now: -' end
    for i, label in ipairs(snapshot.next) do
        lines[#lines + 1] = 'Next: '..label
    end
    local more = (snapshot.waiting or 0) - #snapshot.next
    if more > 0 then lines[#lines + 1] = string.format('  +%d more', more) end
    if snapshot.last then lines[#lines + 1] = 'Last: '..snapshot.last.label..' ('..snapshot.last.result..')' end
    return lines
end

return QueueViewModel
