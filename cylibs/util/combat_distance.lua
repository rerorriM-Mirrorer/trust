---------------------------
-- Fork addition: combat positioning distances, measured either centre to centre (the
-- original behaviour) or from body edges (Combat Config "Measure from body edges").
-- Edge to edge adds both model sizes (Windower's model_size, a rough body radius) to
-- the configured Distance, so the same setting leaves the same gap on a crab and on a
-- dragon. Used by Auto and Flank, which compare and run on centre distances, and
-- (Move1, A 2026-12-11) by Mirror and following too.
-- @class module
-- @name combat_distance

local combat_distance = {}

local function my_mob()
    local player = windower.ffxi.get_player()
    return player and windower.ffxi.get_mob_by_index(player.index)
end

-------
-- Both bodies' sizes added together (0 for a missing entity).
function combat_distance.sizes(target, me)
    me = me or my_mob()
    return ((target and target.model_size) or 0) + ((me and me.model_size) or 0)
end

-------
-- The centre-to-centre distance that keeps `distance` between this character and
-- `target` (edge to edge when `edge`, otherwise unchanged).
-- Fork (Move1b): never below MinimumCentre, so 0 (allowed since 2026-12-11 for Mirror and
-- Combat Distance) with edges off still has a point where the run counts as arrived.
combat_distance.MinimumCentre = 0.2 -- yalms (default 0.2)
function combat_distance.effective(distance, target, edge, me)
    local centre = distance
    if edge then
        centre = distance + combat_distance.sizes(target, me)
    end
    return math.max(centre, combat_distance.MinimumCentre)
end

-------
-- Auto's band: under 4 yalms only "too far" moves; from 4 up, more than 1 yalm too far
-- or too close. `distance` is the configured value (which band applies); `effective`
-- is what it means for this target in centre distance.
function combat_distance.out_of_band(d, distance, effective)
    if distance < 4 then
        return d > effective
    end
    return d > effective + 1 or d < effective - 1
end

return combat_distance
