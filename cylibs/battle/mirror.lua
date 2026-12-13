---------------------------
-- Fork addition (Mirror1, A 2026-12-13): gambit action for CombatMode Mirror with
-- triangulation. Runs to the spot at Mirror Distance from the assisted member and Combat
-- Distance from their enemy (see cylibs/movement/mirror_triangulation.lua), then faces
-- the enemy. Uses stuck recovery like the other combat moves. Built in code by
-- CombatMode only.
-- @class module
-- @name Mirror

local RunToLocationAction = require('cylibs/actions/runtolocation')
local mirror_triangulation = require('cylibs/movement/mirror_triangulation')

local Mirror = {}
Mirror.__index = Mirror
Mirror.__type = "Mirror"
Mirror.__class = "Mirror"

function Mirror.new(get_mirror, get_combat, get_edge)
    local self = setmetatable({}, Mirror)
    self.get_mirror = get_mirror or function() return 0.5 end
    self.get_combat = get_combat or function() return 0 end
    self.get_edge = get_edge or function() return false end
    self.conditions = L{}
    return self
end

function Mirror:destroy()
end

function Mirror:get_conditions()
    return self.conditions
end

function Mirror:get_range()
    return 999
end

function Mirror:get_name()
    return 'Mirror'
end

function Mirror:get_localized_name()
    return 'Mirror'
end

function Mirror:get_display_name()
    return 'Move between the assisted member and their enemy'
end

-------
-- @tparam number target_index the assisted member's index
function Mirror:to_action(target_index, _)
    local plan = mirror_triangulation.plan(target_index, self.get_mirror(), self.get_combat(), self.get_edge())
    if plan == nil or plan.away <= mirror_triangulation.ArriveDistance then
        -- Gambiter assigns action.validate before checking for nil, so never return nil.
        return BlockAction.new(function() end, self.__class..'_mirror')
    end
    local enemy_index = plan.enemy_index
    local action = SequenceAction.new(L{
        RunToLocationAction.new(plan.x, plan.y, plan.z, mirror_triangulation.ArriveDistance, 'Mirror'),
        BlockAction.new(function()
            local enemy = windower.ffxi.get_mob_by_index(enemy_index)
            if enemy then player_util.face(enemy) end
        end),
    }, self.__class..'_mirror')
    local enemy = windower.ffxi.get_mob_by_index(enemy_index)
    local enemy_id = enemy and enemy.id
    require('cylibs/movement/recovery').tag(action, 'combat', enemy_id, 'combat:'..tostring(enemy_id))
    return action
end

function Mirror:serialize()
    return "Mirror.new()"
end

function Mirror:copy()
    return Mirror.new(self.get_mirror, self.get_combat, self.get_edge)
end

function Mirror:__eq(otherItem)
    return otherItem.__type == self.__type
end

function Mirror:is_valid()
    return true
end

return Mirror
