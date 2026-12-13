-- Mirror1: Mirror triangulation (solver, plan, condition) against game doubles.
-- Host simulation only; no live FFXI claim.
local pass, fail = 0, 0
local function check(name, ok)
    if ok then pass = pass + 1 else fail = fail + 1; print('FAIL: ' .. name) end
end
local function near(a, b, tol) return math.abs(a - b) < (tol or 0.01) end
local function dist(ax, ay, bx, by) return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) end

S = function(t) local s = {}; for _, v in ipairs(t or {}) do s[v] = true end; return s end
M = function(t)
    local m = { value = t[1], descriptions = {} }
    function m:set_description(k, v) self.descriptions[k] = v end
    return m
end
state = {}
package.loaded['cylibs/conditions/condition'] = (function()
    local C = {}; C.__index = C; C.TargetType = { Enemy = 'Enemy', Ally = 'Ally' }
    function C.new() return setmetatable({ editable = true }, C) end
    function C:is_editable() return self.editable end
    return C
end)()

local mt = require('cylibs/movement/mirror_triangulation')
local MPC = require('cylibs/conditions/mirror_position')

check('toggle defaults On', state.MirrorTriangulationMode.value == 'On' and mt.enabled())

-- 1) Solver: rings that meet. Member at origin, enemy 4 yalms east. Mirror 2, Combat 3.
local member, enemy = { x = 0, y = 0 }, { x = 4, y = 0 }
local x, y = mt.solve({ x = 1, y = 3 }, member, enemy, 2, 3)
check('meets: on Mirror ring', near(dist(x, y, 0, 0), 2, 0.05))
check('meets: on Combat ring', near(dist(x, y, 4, 0), 3, 0.05))
check('meets: picks my side (north)', y > 0)
local x2, y2 = mt.solve({ x = 1, y = -3 }, member, enemy, 2, 3)
check('meets: south start picks south', y2 < 0 and near(x2, x, 0.05))

-- 2) Rings that don't meet: member far from enemy (12 yalms). Mirror wins the trade.
x, y = mt.solve({ x = 0, y = 5 }, { x = 0, y = 0 }, { x = 12, y = 0 }, 1, 2)
local dm, de = dist(x, y, 0, 0), dist(x, y, 12, 0)
check('apart: Mirror error smaller than Combat error', math.abs(dm - 1) < math.abs(de - 2))
check('apart: leans toward the enemy', x > 0)

-- 3) Weight: Mirror counting more keeps us nearer the member than equal weights do.
local xa, ya = mt.solve({ x = 0, y = 5 }, { x = 0, y = 0 }, { x = 12, y = 0 }, 1, 2, 1, 1)
check('weight: higher Mirror weight stays closer to member', dist(x, y, 0, 0) < dist(xa, ya, 0, 0))

-- 4) Standing exactly on the member: no NaN, ends up beside the member-enemy line.
x, y = mt.solve({ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 4, y = 0 }, 2, 3)
check('on centre: finite', x == x and y == y)
check('on centre: sideways, not between', math.abs(y) > 0.5)

-- 5) plan() and the condition with game doubles. Cioara (2) assisted, crab (50) her target.
local me = { id = 1, index = 1, x = 0, y = 0.3, z = 0, model_size = 0.5 }
local cioara = { id = 2, index = 2, x = 0, y = 0, z = 1, model_size = 0.5, target_index = 50 }
local crab = { id = 900, index = 50, x = 5, y = 0, z = 0, model_size = 1, spawn_type = 16, hpp = 100 }
local by_index = { [1] = me, [2] = cioara, [50] = crab }
windower = { ffxi = {
    get_player = function() return { index = 1 } end,
    get_mob_by_index = function(i) return by_index[i] end,
} }
local mirror, combat, edge = 0.5, 0, true
local move = MPC.new('move', function() return mirror end, function() return combat end, function() return edge end)
local legacy = MPC.new('legacy', function() return mirror end, function() return combat end, function() return edge end)

local plan = mt.plan(2, mirror, combat, edge)
check('plan: found', plan ~= nil and plan.enemy_index == 50 and plan.z == 1)
-- Edges on: Mirror ring 0.5+1.0 = 1.5 around Cioara, Combat ring 0+1.5 = 1.5 around the crab.
-- The rings don't meet (5 apart): weighted 3:1 the spot is 2.0 from Cioara toward the crab.
check('plan: spot 2.0 from Cioara toward the crab', plan and near(plan.x, 2.0, 0.1) and near(plan.y, 0, 0.1))
check('plan: spot nearer crab than Cioara is', plan and dist(plan.x, plan.y, 5, 0) < 5)
check('move satisfied when far from spot', move:is_satisfied(2) and not legacy:is_satisfied(2))

me.x, me.y = plan.x, plan.y
check('move not satisfied at the spot', not move:is_satisfied(2))

-- No enemy: legacy takes over.
cioara.target_index = 0
check('no enemy: legacy', legacy:is_satisfied(2) and not move:is_satisfied(2))
-- Our own target is used when the member's isn't known.
me.target_index = 50
check('own target fallback', mt.plan(2, mirror, combat, edge) ~= nil)
me.target_index = nil
cioara.target_index = 50
-- Dead or non-enemy target: legacy.
crab.hpp = 0
check('dead enemy: legacy', legacy:is_satisfied(2))
crab.hpp = 100
-- Too far away from the member: legacy.
crab.x = 40
check('distant enemy: legacy', legacy:is_satisfied(2))
crab.x = 5
-- Toggle Off: legacy.
state.MirrorTriangulationMode.value = 'Off'
check('toggle Off: legacy', legacy:is_satisfied(2) and not move:is_satisfied(2))
state.MirrorTriangulationMode.value = 'On'

print(string.format('mirror_triangulation_test: %d passed, %d failed', pass, fail))
if fail > 0 then error('mirror_triangulation_test failed') end
