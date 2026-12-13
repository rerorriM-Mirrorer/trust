---------------------------
-- Fork addition: decision logic for the Tanker role (Auto Tank Mode helping party members).
-- Pure functions over plain mob tables so they can be tested without the game. The role
-- (cylibs/trust/roles/tanker.lua) gathers the game data and performs the chosen action.
--
-- A "loose" enemy is a live monster whose current target is a party member other than
-- the tank. FFXI does not expose enmity directly; the mob's target_index (who it is
-- attacking right now) is the clue Trust already uses in party_util.party_targeted.
-- @class module
-- @name tank_util

local tank_util = {}

-- Seconds to leave a mob alone after acting on it, so hate has time to move.
tank_util.RetryDelay = 6
-- Ranges in yalms, measured centre to centre (mob.distance), kept a little under the
-- game's limits so a cast is not refused as out of range.
tank_util.FlashRange = 19
tank_util.ProvokeRange = 16
tank_util.BanishRange = 19
-- Single-target order after the AoE check. Provoke (a WAR subjob ability) comes before the
-- Banishes because it builds far more hate; Banish II/Banish are the PLD-native fallbacks
-- when Flash is on cooldown.
-- Holy (PLD 55) is the last resort (user request, 2026-11-19).
tank_util.SingleOrder = { 'Flash', 'Provoke', 'Banish II', 'Banish', 'Holy' }
tank_util.Ranges = { Flash = 19, Provoke = 16, ['Banish II'] = 19, Banish = 19, Holy = 19 }
tank_util.BanishgaRange = 19
-- Banishga: loose mobs within ClusterRadius of the centre mob count as caught; any
-- uninvolved monster within SafetyRadius of the centre blocks the cast (it would be
-- pulled into the fight). SafetyRadius is deliberately larger than ClusterRadius.
tank_util.ClusterRadius = 7
tank_util.SafetyRadius = 11
tank_util.MinClusterSize = 2
-- Fork (Tank2, A 2026-12-13): after the single-target moves, a cure on the member being
-- hit (when hurt) also pulls hate; Banishga only when no single-target rescue is possible.
-- Tank3 (A 2026-12-13): the hate moves come first (Flash, Provoke), then a cure on the
-- member being hit (it draws more hate than a Banish), then the Banishes and Holy, then
-- Banishga. The cure is sized to the member's HP: the first tier whose HP limit the
-- member is under (Tank3b: Cure IV below 50%, Cure III below 65%, Cure II below 75%,
-- Cure below CureHpp), falling
-- back to whichever other cure is ready. Pets can't take cures; pets are only rescued
-- when ctx.rescue_pets (Auto Tank Pets mode, Off by default).
tank_util.FirstOrder = { 'Flash', 'Provoke' }
tank_util.LaterOrder = { 'Banish II', 'Banish', 'Holy' }
tank_util.CureTiers = { { 50, 'Cure IV' }, { 65, 'Cure III' }, { 75, 'Cure II' }, { 85, 'Cure' } }
tank_util.CureOrder = { 'Cure IV', 'Cure III', 'Cure II', 'Cure' }
tank_util.CureRange = 19          -- yalms to the member being hit
tank_util.CureHpp = 85            -- cure the member only below this HP %

local function dist2d(a, b)
    local dx, dy = a.x - b.x, a.y - b.y
    return math.sqrt(dx * dx + dy * dy)
end

local function is_live_monster(mob)
    return mob ~= nil and mob.spawn_type == 16 and (mob.hpp or 0) > 0
        and (mob.status == 0 or mob.status == 1) and mob.valid_target ~= false
end

-------
-- @tparam table ctx Fields:
--   me          the tank's mob table (needs index, x, y)
--   mobs        list of mob tables (windower.ffxi.get_mob_array values)
--   party       map index -> { id, hpp } of everyone the tank protects: party members
--               (alter egos/trusts are party members) and their pets, the tank included
--   max_range   ignore mobs further than this from the tank
-- @treturn list Loose mobs, the one attacking the lowest-HP party member first, then nearest.
-- Fork (Tank2): whom a mob is after, as a party index. ctx.victim_of (the shared target
-- resolver: who it hit, turned to, or the game's field) when the role provides it;
-- otherwise mob.target_index (always 0 for monsters in Windower, so it rarely helps).
function tank_util.victim(ctx, mob)
    if ctx.victim_of then return ctx.victim_of(mob) end
    return mob.target_index
end

function tank_util.loose_enemies(ctx)
    local party_ids = {}
    for _, member in pairs(ctx.party) do party_ids[member.id] = true end
    local result = {}
    for _, mob in ipairs(ctx.mobs) do
        local v = is_live_monster(mob) and tank_util.victim(ctx, mob) or nil
        if v ~= nil and v ~= ctx.me.index and ctx.party[v] ~= nil
                and (not ctx.party[v].pet or ctx.rescue_pets)
                and (mob.claim_id == nil or mob.claim_id == 0 or party_ids[mob.claim_id])
                and dist2d(mob, ctx.me) <= ctx.max_range then
            mob.victim_index = v
            result[#result + 1] = mob
        end
    end
    table.sort(result, function(a, b)
        local ha, hb = ctx.party[a.victim_index].hpp or 100, ctx.party[b.victim_index].hpp or 100
        if ha ~= hb then return ha < hb end
        return dist2d(a, ctx.me) < dist2d(b, ctx.me)
    end)
    return result
end

-------
-- True when a monster would be dragged in by an AoE: alive and neither attacking the
-- party nor claimed by it.
local function is_uninvolved(mob, ctx, party_ids)
    if not is_live_monster(mob) then return false end
    local v = tank_util.victim(ctx, mob)
    if v ~= nil and ctx.party[v] ~= nil then return false end
    if mob.claim_id ~= nil and mob.claim_id ~= 0 and party_ids[mob.claim_id] then return false end
    return true
end

-------
-- Picks a Banishga centre: the loose mob (within range of the tank) that catches the most
-- loose mobs, with no uninvolved monster nearby. Returns centre, list_of_caught or nil.
function tank_util.aoe_center(ctx, loose)
    local party_ids = {}
    for _, member in pairs(ctx.party) do party_ids[member.id] = true end
    local best, best_caught
    for _, center in ipairs(loose) do
        if dist2d(center, ctx.me) <= tank_util.BanishgaRange then
            local caught = {}
            for _, other in ipairs(loose) do
                if dist2d(other, center) <= tank_util.ClusterRadius then caught[#caught + 1] = other end
            end
            if #caught >= tank_util.MinClusterSize and (best_caught == nil or #caught > #best_caught) then
                local safe = true
                for _, mob in ipairs(ctx.mobs) do
                    if is_uninvolved(mob, ctx, party_ids) and dist2d(mob, center) <= tank_util.SafetyRadius then
                        safe = false
                        break
                    end
                end
                if safe then best, best_caught = center, caught end
            end
        end
    end
    return best, best_caught
end

-------
-- Chooses what to do. `ready` maps 'Banishga'/'Flash'/'Provoke'/'Banish II'/'Banish'/'Holy' to true when that action
-- is known and ready; `recent` maps mob id -> time last acted on; `now` is the clock.
-- @treturn table|nil { name = action name, target = mob, marks = list of mobs to mark }
-- Tank3: the cure for a hurt member, sized to their HP; nil for pets, healthy members,
-- or out of range.
function tank_util.cure_for(member, ready, ctx)
    if member.pet or not member.x or (member.hpp or 100) >= tank_util.CureHpp
            or dist2d(member, ctx.me) > tank_util.CureRange then
        return nil
    end
    for _, tier in ipairs(tank_util.CureTiers) do
        if member.hpp < tier[1] and ready[tier[2]] then return tier[2] end
    end
    for _, name in ipairs(tank_util.CureOrder) do
        if ready[name] then return name end
    end
    return nil
end

function tank_util.choose(ctx, ready, recent, now)
    local fresh = {}
    for _, mob in ipairs(tank_util.loose_enemies(ctx)) do
        local last = recent[mob.id]
        if last == nil or now - last >= tank_util.RetryDelay then fresh[#fresh + 1] = mob end
    end
    if #fresh == 0 then return nil end
    -- Tank3 (A 2026-12-13): Flash/Provoke, then a cure on the hurt member being hit,
    -- then Banish II/Banish/Holy, and Banishga only when none of those can be used.
    local function single(order)
        for _, mob in ipairs(fresh) do
            local d = dist2d(mob, ctx.me)
            for _, name in ipairs(order) do
                if ready[name] and d <= tank_util.Ranges[name] then
                    return { name = name, target = mob, enemy = mob, marks = { mob } }
                end
            end
        end
    end
    local choice = single(tank_util.FirstOrder)
    if choice then return choice end
    for _, mob in ipairs(fresh) do
        local member = ctx.party[mob.victim_index]
        local name = member and tank_util.cure_for(member, ready, ctx)
        if name then return { name = name, target = member, enemy = mob, marks = { mob } } end
    end
    choice = single(tank_util.LaterOrder)
    if choice then return choice end
    if ready.Banishga then
        local center, caught = tank_util.aoe_center(ctx, fresh)
        if center then return { name = 'Banishga', target = center, enemy = center, marks = caught } end
    end
    return nil
end

return tank_util
