---------------------------
-- Fork addition (Siphon1): the decision half of A's SmartSiphon addon, moved into Trust.
-- Pure functions only (no game calls), so host tests can run them:
--   * which elemental spirit is best for the current day and weather
--   * reading the "20%" style values of the SMN percentage modes
-- The step-by-step sequence (Release, summon, Siphon, Release) lives in
-- cylibs/actions/elemental_siphon.lua.
-- @class module
-- @name siphon_logic

local siphon_logic = {}

-- Windower resource element ids: 0 Fire, 1 Ice, 2 Wind, 3 Earth, 4 Lightning, 5 Water, 6 Light, 7 Dark.
-- weak_to = the element whose day/weather works against this spirit.
siphon_logic.elements = {
    [0] = { name = 'Fire', spirit = 'Fire Spirit', weak_to = 5 },
    [1] = { name = 'Ice', spirit = 'Ice Spirit', weak_to = 0 },
    [2] = { name = 'Wind', spirit = 'Air Spirit', weak_to = 1 },
    [3] = { name = 'Earth', spirit = 'Earth Spirit', weak_to = 2 },
    [4] = { name = 'Lightning', spirit = 'Thunder Spirit', weak_to = 3 },
    [5] = { name = 'Water', spirit = 'Water Spirit', weak_to = 4 },
    [6] = { name = 'Light', spirit = 'Light Spirit', weak_to = 7 },
    [7] = { name = 'Dark', spirit = 'Dark Spirit', weak_to = 6 },
}

-- Ties: an already-summoned spirit wins, otherwise this order (Earth is the neutral fallback).
siphon_logic.tie_order = { 3, 2, 5, 1, 6, 0, 4, 7 }

siphon_logic.SIPHON_RECAST_ID = 175   -- recast group (get_ability_recasts), not the ability's resource id
siphon_logic.SIPHON_ABILITY_ID = 232  -- job ability resource id, seen as param in action packets

-- Pet names have no spaces ("AirSpirit"); compare names with letters only, lowercase.
function siphon_logic.normalized(name)
    return type(name) == 'string' and (name:lower():gsub('[^%a]', '')) or ''
end

local spirit_by_name = {}
for id, entry in pairs(siphon_logic.elements) do
    spirit_by_name[siphon_logic.normalized(entry.spirit)] = id
end

-- Element id of a spirit name (spell or pet spelling), or nil if it isn't a spirit.
function siphon_logic.spirit_element(name)
    return spirit_by_name[siphon_logic.normalized(name)]
end

-------
-- Score of one spirit: 100 = neutral. Day +/-10. Single weather +/-10, double weather +/-25.
-- @tparam number id element id
-- @tparam table c { day_id, weather_id, intensity }
function siphon_logic.score(id, c)
    local spirit = siphon_logic.elements[id]
    local score = 100
    if c.day_id == id then score = score + 10
    elseif c.day_id == spirit.weak_to then score = score - 10 end
    if (c.intensity or 0) > 0 then
        local amount = c.intensity >= 2 and 25 or 10
        if c.weather_id == id then score = score + amount
        elseif c.weather_id == spirit.weak_to then score = score - amount end
    end
    return score
end

-------
-- Best known spirit for the conditions.
-- @tparam table owned set of element ids the character can summon ({[3]=true, ...})
-- @tparam table c conditions (see score)
-- @tparam string pet_name current pet's name or nil (wins ties)
-- @treturn number|nil element id, @treturn number|nil score
function siphon_logic.select(owned, c, pet_name)
    local pet_id = pet_name and siphon_logic.spirit_element(pet_name)
    local best_id, best_score
    for _, id in ipairs(siphon_logic.tie_order) do
        if owned[id] then
            local n = siphon_logic.score(id, c)
            if not best_score or n > best_score or (n == best_score and id == pet_id) then
                best_id, best_score = id, n
            end
        end
    end
    return best_id, best_score
end

-------
-- "20%" -> 20; "Off" or anything else -> nil.
function siphon_logic.percent(value)
    if type(value) ~= 'string' then return nil end
    local n = value:match('^(%d+)%%$')
    return n and tonumber(n) or nil
end

-------
-- Should Trust start a siphon on its own right now? Pure: callers pass the facts.
-- @tparam table f { restore_mode, siphon_mode, mpp, recast, in_town, main_job, main_job_level, busy }
-- @treturn boolean, string reason when false
function siphon_logic.should_auto_siphon(f)
    if f.restore_mode == 'Off' then return false, 'AutoRestoreManaMode is Off' end
    local threshold = siphon_logic.percent(f.siphon_mode)
    if not threshold then return false, 'AutoSiphonMode is Off' end
    if f.main_job ~= 'SMN' or (f.main_job_level or 0) < 50 then return false, 'needs SMN 50 main' end
    if f.busy then return false, 'a siphon is already running' end
    if f.in_town then return false, 'in town' end
    if f.mpp == nil or f.mpp >= threshold then return false, 'MP is not below '..threshold..'%' end
    if f.recast ~= 0 then return false, 'Elemental Siphon is not ready' end
    return true
end

-------
-- Should the avatar check run (summon or replace the AutoAvatarMode avatar)? Pure.
-- @tparam table f { mpp, min_mode, replace_mode, has_pet, pet_name, wanted, siphoning }
-- @treturn string 'skip' | 'summon' | 'replace' | 'keep'
function siphon_logic.avatar_decision(f)
    if f.siphoning then return 'skip' end
    if f.wanted == nil or f.wanted == 'Off' then return 'skip' end
    local min = siphon_logic.percent(f.min_mode) or 0
    if f.mpp ~= nil and f.mpp < min then return 'skip' end
    if not f.has_pet then return 'summon' end
    if siphon_logic.normalized(f.pet_name) == siphon_logic.normalized(f.wanted) then return 'keep' end
    if f.replace_mode == 'Off' then return 'keep' end
    return 'replace'
end

-------
-- Fork (Ward1): should the avatar check wait for a missing Blood Pact: Ward? Pure.
-- Before, ANY enabled ward whose buff was missing stopped the check, even one that
-- couldn't be used (pact on recast, avatar not learned, too little MP), so Auto Avatar
-- Mode almost never ran (A 2026-12-10: Garuda only came out for Hastega).
-- A ward blocks only when it is usable right now, and for at most wait_seconds.
-- @tparam table wards { {name=, active=, usable=} ... } (enabled wards only)
-- @tparam table since name -> first time this ward was seen missing and usable (updated here)
-- @tparam number now seconds
-- @tparam number wait_seconds how long to wait for the buffer (Ward wait)
-- @treturn string|nil the ward being waited for
function siphon_logic.ward_to_wait_for(wards, since, now, wait_seconds)
    local waiting = nil
    for _, w in ipairs(wards) do
        if w.active or not w.usable then
            since[w.name] = nil
        else
            since[w.name] = since[w.name] or now
            if now - since[w.name] < wait_seconds and waiting == nil then waiting = w.name end
        end
    end
    return waiting
end

return siphon_logic
