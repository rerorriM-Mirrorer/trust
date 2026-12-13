---------------------------
-- Fork addition (Mirror1, A 2026-12-13): condition for CombatMode Mirror, checked on the
-- assisted member (Ally target).
--   'move'   triangulation applies and the spot is more than TriggerDistance away.
--   'legacy' triangulation doesn't apply (toggle Off, or no enemy to measure from), so
--            the old Mirror gambit (catch up to the member) may act.
-- Not offered in the gambit editor; CombatMode builds it in code.
-- @class module
-- @name MirrorPositionCondition

local mirror_triangulation = require('cylibs/movement/mirror_triangulation')

local Condition = require('cylibs/conditions/condition')
local MirrorPositionCondition = setmetatable({}, { __index = Condition })
MirrorPositionCondition.__index = MirrorPositionCondition
MirrorPositionCondition.__type = "MirrorPositionCondition"
MirrorPositionCondition.__class = "MirrorPositionCondition"

-------
-- @tparam string mode 'move' or 'legacy'
-- @tparam function get_mirror Returns Mirror Distance (read live)
-- @tparam function get_combat Returns Combat Distance (read live)
-- @tparam function get_edge Returns true to measure from body edges
function MirrorPositionCondition.new(mode, get_mirror, get_combat, get_edge)
    local self = setmetatable(Condition.new(), MirrorPositionCondition)
    self.mode = mode or 'move'
    self.get_mirror = get_mirror or function() return 0.5 end
    self.get_combat = get_combat or function() return 0 end
    self.get_edge = get_edge or function() return false end
    return self
end

function MirrorPositionCondition:is_satisfied(target_index)
    local plan = mirror_triangulation.plan(target_index, self.get_mirror(), self.get_combat(), self.get_edge())
    if self.mode == 'legacy' then
        return plan == nil
    end
    return plan ~= nil and plan.away > mirror_triangulation.TriggerDistance
end

function MirrorPositionCondition:tostring()
    if self.mode == 'legacy' then
        return "Mirror triangulation not in use"
    end
    return string.format("Away from the Mirror spot (%s yalms from member, %s from enemy)",
        tostring(self.get_mirror()), tostring(self.get_combat()))
end

function MirrorPositionCondition.valid_targets()
    return S{ Condition.TargetType.Ally }
end

function MirrorPositionCondition:serialize()
    return "MirrorPositionCondition.new()"
end

function MirrorPositionCondition:__eq(otherItem)
    return otherItem.__class == MirrorPositionCondition.__class and otherItem.mode == self.mode
end

return MirrorPositionCondition
