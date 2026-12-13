-- Tanker role wiring with game and Trust doubles: production tanker.lua + tank_util.lua
-- + enemy_targets.lua + target_resolver.lua. Tank2 (A 2026-12-13): victims come from the
-- shared resolver (hits, the game field when set, facing); checks fire on enemy hits.
local pass, fail = 0, 0
local function check(name, ok)
    if ok then pass = pass + 1 else fail = fail + 1; print('FAIL: ' .. name) end
end
local list = {}; function list:it() local i = 0; return function() i = i + 1; return self[i] end end
L = function(t) return setmetatable(t or {}, { __index = list }) end
state = { AutoTankMode = { value = 'Auto' } }
ActionPriority = { medium = 2, high = 3, highest = 999 }
logger = { isEnabled = false }
Condition = { check_conditions = function() return true end }
local now = 100
os.clock = function() return now end

local handlers = {}
WindowerEvents = { Action = { addAction = function(_, f) handlers[#handlers + 1] = f; return #handlers end } }
local G = {}; G.__index = G
function G.new(queue, _, vars) return setmetatable({ action_queue = queue, state_vars = vars, last_gambit_time = -10,
    gambiter_dispose_bag = { add = function() end } }, G) end
function G:is_enabled() return self.state_vars[1].value ~= 'Off' end
function G:get_action_identifier() return self:get_type() .. '_action' end
function G:get_player() return { player = true } end
function G:on_add() end
package.loaded['cylibs/trust/roles/gambiter'] = G

local known = { Banishga = true, Flash = true, Provoke = false, ['Banish II'] = true, Banish = true }
local function ability(name, spell)
    return { is_valid = function() return known[name] end, get_conditions = function() return {} end,
             get_spell = spell and function() return { mp_cost = 10 } end or nil,
             to_action = function(_, index) return { name = name, target_index = index } end }
end
Spell = { new = function(name) return ability(name, true) end }
JobAbility = { new = function(name) return ability(name, false) end }

local player = { index = 1, id = 101, status = 1, vitals = { mp = 100 } }
local me = { index = 1, id = 101, x = 0, y = 0, name = 'Clairvaux' }
local myrr = { index = 2, id = 102, x = 6, y = 0, name = 'Myrr', pet_index = 5 }
local pet = { index = 5, id = 105, x = 7, y = 1, hpp = 80, name = 'Carbuncle' }
local mobs = {
    [10] = { id = 10, index = 10, x = 3, y = 0, spawn_type = 16, hpp = 100, status = 1, target_index = 0, claim_id = 101, name = 'Goobbue' },
    [11] = { id = 11, index = 11, x = 8, y = 0, spawn_type = 16, hpp = 100, status = 1, target_index = 0, claim_id = 101, name = 'Crab' },
}
local by_index = function(i)
    if i == 1 then return me elseif i == 2 then return myrr elseif i == 5 then return pet end
    return mobs[i]
end
windower = { ffxi = {
    get_player = function() return player end,
    get_mob_by_index = by_index,
    get_mob_by_id = function(id)
        for _, m in pairs({ me, myrr, pet }) do if m.id == id then return m end end
        return mobs[id]
    end,
    get_party = function() return { p0 = { hpp = 100, name = 'Clairvaux', mob = me }, p1 = { hpp = 50, name = 'Myrr', mob = myrr } } end,
    get_mob_array = function() return mobs end,
} }
local function hit(enemy, victim) for _, h in ipairs(handlers) do h({ actor_id = enemy, category = 1, targets = { { id = victim } } }) end end

local pushed = {}
local queue = { has_action = function() return #pushed > 0 end, push_action = function(_, a) pushed[#pushed + 1] = a end }
local Tanker = require('cylibs/trust/roles/tanker')
local t = Tanker.new(queue)
t:on_add()
check('subscribes to enemy actions', #handlers == 1)

-- target_index is 0 for monsters: no hits seen -> nothing is loose.
t:check_gambits(true)
check('no hits seen, target_index 0 -> nothing', #pushed == 0)

player.status = 0
hit(11, 102)
check('idle -> nothing', #pushed == 0)
player.status = 1; now = 101
hit(10, 101)
check('enemy hits the tank -> no check, nothing', #pushed == 0)
hit(11, 102)
local a = pushed[1]
check('crab hits Myrr -> Flash queued at once', a and a.name == 'Flash' and a.target_index == 11)
check('queued with tanker identifier and Higher priority', a and a.identifier == 'tanker_action' and a.priority == 999)
check('label names the member', a and a.display_name == 'Flash > Crab (for Myrr)')
check('validate true while crab still on Myrr', a and a.validate() == true)
now = 102; hit(11, 101)
check('validate false once crab is back on the tank', a and a.validate() == false)

pushed = {}; now = 103
hit(11, 102)
check('same crab within retry delay -> nothing', #pushed == 0)
state.AutoTankMode.value = 'Off'; now = 120
hit(11, 102)
check('AutoTankMode Off -> nothing', #pushed == 0)
state.AutoTankMode.value = 'Auto'; player.vitals.mp = 5; now = 121
hit(11, 102)
check('no MP for any spell and no Provoke -> nothing', #pushed == 0)

player.vitals.mp = 100; now = 140; pushed = {}
mobs[11] = nil
mobs[12] = { id = 12, index = 12, x = 6, y = 0, spawn_type = 16, hpp = 100, status = 1, target_index = 0, claim_id = 102, name = 'Bat' }
hit(12, 105)
check('Tank3: enemy on a pet ignored with Auto Tank Pets Off', #pushed == 0)
state.AutoTankPetsMode = { value = 'On' }; now = 141
hit(12, 105)
check("enemy on a party member's pet is loose -> Flash", pushed[1] and pushed[1].name == 'Flash' and pushed[1].target_index == 12
    and pushed[1].display_name == 'Flash > Bat (for Carbuncle)')
known.Flash = false; pushed = {}; now = 160
hit(12, 105)
check('Flash unknown, no WAR -> Banish II', pushed[1] and pushed[1].name == 'Banish II')

-- Backstop: at most every PollSeconds without a hit.
known.Flash = true; pushed = {}; now = 170
hit(12, 105); pushed = {}; now = 180
t:check_gambits()
check('backstop check acts on a recent hit', pushed[1] and pushed[1].name == 'Flash')
pushed = {}; now = 180.5
t:check_gambits()
check('backstop waits PollSeconds', #pushed == 0)

print(string.format('tanker_role_test: %d pass, %d fail', pass, fail))
if fail > 0 then os.exit(1) end
