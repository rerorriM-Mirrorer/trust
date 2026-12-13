---------------------------
-- Fork addition (Mirror1, A 2026-12-13): Mirror triangulation.
-- Mirror used to run straight at the assisted member until within Mirror Distance, so
-- followers piled onto the member and ignored the enemy. Now Mirror aims for the spot
-- where two rings meet: Mirror Distance around the assisted member and Combat Distance
-- around the enemy that member is fighting. When the rings don't meet (or meet badly),
-- the spot is the weighted best compromise, with Mirror Distance counting more.
--
-- solve() is pure math (host-tested); plan() reads the game.
-- @class module
-- @name mirror_triangulation

local combat_distance = require('cylibs/util/combat_distance')

local mirror_triangulation = {}

-- Tunables (E6).
mirror_triangulation.MirrorWeight = 3      -- weight of the Mirror Distance ring (default 3)
mirror_triangulation.CombatWeight = 1      -- weight of the Combat Distance ring (default 1)
mirror_triangulation.Iterations = 30       -- solver passes (default 30)
mirror_triangulation.TriggerDistance = 1.0 -- yalms; start a move only when the spot is this far away (default 1.0)
mirror_triangulation.ArriveDistance = 0.6  -- yalms; stop running this close to the spot (default 0.6)
mirror_triangulation.MaxEnemyDistance = 30 -- yalms; enemy farther than this from the member is ignored (default 30)

-- E7 toggle: On = triangulate, Off = the old Mirror (catch up to the member only).
state.MirrorTriangulationMode = state.MirrorTriangulationMode or M{['description'] = 'Mirror Triangulation', 'On', 'Off'}
state.MirrorTriangulationMode:set_description('On', "Mirror stands at Mirror Distance from the assisted member and Combat Distance from their enemy (Mirror Distance counts more).")
state.MirrorTriangulationMode:set_description('Off', "Mirror only catches up to the assisted member (old behaviour).")

function mirror_triangulation.enabled()
    return state.MirrorTriangulationMode == nil or state.MirrorTriangulationMode.value ~= 'Off'
end

-- Nearest point on the ring (centre cx,cy; radius r) to x,y. A point on the centre
-- itself has no direction, so it goes along `fallback` (a unit vector).
local function project(x, y, cx, cy, r, fx, fy)
    local dx, dy = x - cx, y - cy
    local d = math.sqrt(dx * dx + dy * dy)
    if d < 1e-6 then
        return cx + fx * r, cy + fy * r
    end
    return cx + dx / d * r, cy + dy / d * r
end

-------
-- Weighted spot between two rings, nearest the starting point.
-- @tparam table me {x,y} where this character stands (start point; picks the side)
-- @tparam table member {x,y} assisted member
-- @tparam table enemy {x,y} enemy
-- @tparam number mirror_r centre distance to keep from the member
-- @tparam number combat_r centre distance to keep from the enemy
-- @treturn number,number the spot
function mirror_triangulation.solve(me, member, enemy, mirror_r, combat_r, wm, wc, iterations)
    wm = wm or mirror_triangulation.MirrorWeight
    wc = wc or mirror_triangulation.CombatWeight
    iterations = iterations or mirror_triangulation.Iterations
    -- Fallback direction (used only when standing exactly on a centre): sideways from the
    -- member-enemy line, so we don't end up between them or behind the member.
    local lx, ly = enemy.x - member.x, enemy.y - member.y
    local ll = math.sqrt(lx * lx + ly * ly)
    local fx, fy = 1, 0
    if ll > 1e-6 then fx, fy = -ly / ll, lx / ll end

    local x, y = me.x, me.y
    for _ = 1, iterations do
        local mx, my = project(x, y, member.x, member.y, mirror_r, fx, fy)
        local ex, ey = project(x, y, enemy.x, enemy.y, combat_r, fx, fy)
        x = (wm * mx + wc * ex) / (wm + wc)
        y = (wm * my + wc * ey) / (wm + wc)
    end
    return x, y
end

local function my_mob()
    local player = windower.ffxi.get_player()
    return player and windower.ffxi.get_mob_by_index(player.index)
end

local function is_enemy(mob)
    return mob ~= nil and mob.spawn_type == 16 and (mob.hpp or 0) > 0 and mob.valid_target ~= false
end

-- The enemy the member is fighting: the member's own target first, then ours.
function mirror_triangulation.enemy_for(member, me)
    local candidates = { member and member.target_index, me and me.target_index }
    for _, index in ipairs(candidates) do
        if index and index ~= 0 then
            local mob = windower.ffxi.get_mob_by_index(index)
            if is_enemy(mob) then
                local dx, dy = mob.x - member.x, mob.y - member.y
                if math.sqrt(dx * dx + dy * dy) <= mirror_triangulation.MaxEnemyDistance then
                    return mob
                end
            end
        end
    end
    return nil
end

-------
-- Where Mirror should stand right now, or nil when triangulation doesn't apply (toggle
-- Off, no member, or no enemy to measure from) so the old Mirror takes over.
-- @treturn table {x, y, z, away, enemy_index, member_index}
function mirror_triangulation.plan(member_index, mirror_distance, combat_distance_value, edge)
    if not mirror_triangulation.enabled() then return nil end
    local member = windower.ffxi.get_mob_by_index(member_index)
    local me = my_mob()
    if member == nil or me == nil then return nil end
    local enemy = mirror_triangulation.enemy_for(member, me)
    if enemy == nil then return nil end
    local mirror_r = combat_distance.effective(mirror_distance or 0, member, edge, me)
    local combat_r = combat_distance.effective(combat_distance_value or 0, enemy, edge, me)
    local x, y = mirror_triangulation.solve(me, member, enemy, mirror_r, combat_r)
    local dx, dy = x - me.x, y - me.y
    return {
        x = x, y = y, z = member.z or me.z,
        away = math.sqrt(dx * dx + dy * dy),
        enemy_index = enemy.index, member_index = member_index,
    }
end

return mirror_triangulation
