-- Queue1 (A 2026-12-11): the words the Queue widget and //trust queue status show.
local checks = 0
local function check(v, label) checks = checks + 1; assert(v, label) end

local function list(t)
    return { it = function() local i = 0; return function() i = i + 1; return t[i] end end,
             length = function() return #t end }
end
local clock = 100
local player = { index = 1, name = 'Cioara', buffs = {} }
local mobs = { [1] = { name = 'Cioara' }, [7] = { name = 'Myrr' }, [40] = { name = 'Crab' } }
local env = { clock = function() return clock end, player = function() return player end,
    mob_by_index = function(i) return mobs[i] end }

local VM = dofile('cylibs/actions/queue_view_model.lua')

-- Labels: display name, the UTF-8 arrow made ASCII, target added when missing, never throws.
local function spell(name, target)
    return { target_index = target, getspellid = function() return 1 end,
        tostring = function() return name..' \226\134\146 '..mobs[target].name end }
end
check(VM.label(spell('Cure IV', 7), env) == 'Cure IV > Myrr', VM.label(spell('Cure IV', 7), env))
check(VM.label({ display_name = 'Haste ', target_index = 1 }, env) == 'Haste', 'self target adds nothing')
check(VM.label({ display_name = 'Provoke', target_index = 40 }, env) == 'Provoke > Crab', 'target added')
local broken = { target_index = 99, tostring = function() error('target gone') end, gettype = function() return 'SpellAction' end }
check(VM.label(broken, env) == 'SpellAction', 'a failing tostring still gets a name')
check(VM.label({ display_name = 'Dia', manual = true, target_index = 40 }, env) == 'Dia (Yours) > Crab', 'manual marked')

-- Snapshot: now (with seconds), next in order (max_next), waiting count.
local current = { display_name = 'Cure IV > Myrr', queue_started_at = 98.5 }
local queue = { is_enabled = true, control_state = 'Active', current_action = current,
    queue = list({ { display_name = 'Protect', target_index = 1 }, spell('Dia', 40), { display_name = 'Haste', target_index = 7 }, { display_name = 'Refresh' } }) }
local snap = VM.snapshot(queue, { clock = env.clock, player = env.player, mob_by_index = env.mob_by_index, max_next = 2 })
check(snap.now.label == 'Cure IV > Myrr' and math.abs(snap.now.seconds - 1.5) < 1e-9, 'now')
check(#snap.next == 2 and snap.next[1] == 'Protect' and snap.next[2] == 'Dia > Crab', 'next in order')
check(snap.waiting == 4 and snap.hold == nil, 'nothing holding')
local lines = VM.lines(snap)
check(lines[1] == 'Now: Cure IV > Myrr (2s)' and lines[2] == 'Next: Protect' and lines[4] == '  +2 more', table.concat(lines, '|'))

-- Hold reasons, in order.
queue.hold_until, queue.hold_reason = 101.25, 'your action'
check(VM.hold_reason(queue, env) == 'your action', VM.hold_reason(queue, env))
queue.hold_until = 99
check(VM.hold_reason(queue, env) == nil, 'an old hold is over')
queue.control_state, queue.act_open = 'Act', false
check(VM.hold_reason(queue, env) == 'Act: waiting for a fight', 'Act gate')
queue.act_open = true
player.buffs = { 6 }
check(VM.hold_reason(queue, env) == 'silenced', 'silenced with a spell waiting')
queue.queue = list({ { display_name = 'Provoke' } }); queue.current_action = nil
check(VM.hold_reason(queue, env) == nil, 'silence does not hold job abilities')
player.buffs = {}
-- Queue4: after a stick takeover only Trust's own movement is dropped: not a hold.
queue.movement_suspended = true
check(VM.hold_reason(queue, env) == nil, 'stick takeover is not a hold')
queue.parked = true
check(VM.hold_reason(queue, env) == 'parked', 'parked before moving')
queue.is_enabled, queue.control_state = false, 'Paused'
check(VM.hold_reason(queue, env) == 'off (Paused)', 'off shows the state')
check(VM.snapshot(nil, env).hold == 'no queue', 'no queue')

-- Last: shown for LastSeconds, then gone.
queue = { is_enabled = true, queue = list({}), last_outcome = { label = 'Dia > Crab', result = 'skipped', at = 97 } }
snap = VM.snapshot(queue, env)
check(snap.now == nil and snap.last.result == 'skipped', 'last shown')
lines = VM.lines(snap)
check(lines[1] == 'Now: -' and lines[2] == 'Last: Dia > Crab (skipped)', table.concat(lines, '|'))
clock = 97 + 3600
check(VM.snapshot(queue, env).last.label == 'Dia > Crab', 'Queue4: last stays')
-- Queue4: Holding sits where Now would be: under a running action, or first.
lines = VM.lines({ now = { label = 'Cure' }, hold = 'silenced', next = { 'Haste' }, waiting = 1 })
check(table.concat(lines, '|') == 'Now: Cure|Holding: silenced|Next: Haste', table.concat(lines, '|'))
lines = VM.lines({ hold = 'chain step 0.3s', next = { 'Haste' }, waiting = 1 })
check(table.concat(lines, '|') == 'Holding: chain step 0.3s|Next: Haste', table.concat(lines, '|'))

-- Queue5 (A 2026-12-13)
-- Skillchain hold reads "Holding for Skillchain: <ability>".
lines = VM.lines({ hold = 'for Skillchain: Predator Claws', next = {}, waiting = 0 })
check(lines[1] == 'Holding for Skillchain: Predator Claws', lines[1])
-- Your own action that went straight to the game is the current one, not a hold.
clock = 200
queue = { is_enabled = true, queue = list({}), hold_until = 201, hold_reason = 'your action', manual_now = { label = 'Cure IV > Myrr', at = 199.5 } }
snap = VM.snapshot(queue, env)
check(snap.now.label == 'Cure IV > Myrr (Yours)' and snap.hold == nil, 'manual as Now')
clock = 202
check(VM.snapshot(queue, env).now == nil, 'gone after the hold')
-- Moves name the target and distance.
mobs[40].distance = 3.2 ^ 2
check(VM.label({ target_index = 40, gettype = function() return 'runtoaction' end }, env) == 'Move > Crab 3.2y', 'run to')
check(VM.label({ target_index = 40, gettype = function() return 'flankrunaction' end }, env) == 'Flank > Crab 3.2y', 'flank run')
-- Block: waiting actions, then recent finished ones up to Rows; at least one Last unless full.
local history = {}
for i = 1, 5 do history[i] = { label = 'A'..i, result = 'Done' } end
VM.LastRows = 5
lines = VM.lines({ now = { label = 'Cure' }, next = { 'N1', 'N2' }, waiting = 2, history = history })
check(table.concat(lines, '|') == 'Now: Cure|Next: N1|Next: N2|Last: A1 (Done)|Last: A2 (Done)|Last: A3 (Done)', table.concat(lines, '|'))
VM.LastRows = 1
lines = VM.lines({ now = { label = 'Cure' }, next = { 'N1', 'N2' }, waiting = 2, history = history })
check(table.concat(lines, '|') == 'Now: Cure|Next: N1|Next: N2|Last: A1 (Done)', 'Queue6: one Last row')
lines = VM.lines({ now = { label = 'Cure' }, next = { 'N1', 'N2', 'N3', 'N4' }, waiting = 4, history = history })
check(lines[#lines] == 'Last: A1 (Done)' and #lines == 6, 'one Last with 4 waiting')
lines = VM.lines({ now = { label = 'Cure' }, next = { 'N1', 'N2', 'N3', 'N4', 'N5' }, waiting = 5, history = history })
check(#lines == 6 and lines[6] == 'Next: N5', 'full queue: no Last')
-- Queue6: Last clears when the engaged status changes.
player.status = 0
queue = { is_enabled = true, queue = list({}), last_outcome = { label = 'Dia', result = 'Done', at = 1 } }
queue.last_outcomes = { queue.last_outcome }
check(#VM.snapshot(queue, env).history == 1, 'kept while status unchanged')
check(#VM.snapshot(queue, env).history == 1, 'still kept')
player.status = 1
check(#VM.snapshot(queue, env).history == 0 and queue.last_outcome == nil, 'cleared on engage')
print('queue_view_model_test: '..checks..' checks passed')
