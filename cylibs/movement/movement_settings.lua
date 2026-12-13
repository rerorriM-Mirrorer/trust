---------------------------
-- Fork (Move1, A 2026-12-11): character-wide movement choices from the Movement menu.
--   edge_distance  Measure from body edges: following, Mirror Distance and Combat
--                  Distance leave that gap between bodies instead of between centres.
--                  Default on. (Fan Out slots, Path and Retreat stay centre based.)
--   move_priority  Move Priority for combat positioning (Auto, Mirror, Flank):
--                  Low / Normal / High. Default Normal (the old behaviour).
-- Missing keys (older settings files) read as the defaults.
local movement_settings = {}

-- Move5 (A 2026-12-13): resume_positioning = combat positioning comes back after a stick
-- takeover once engaged and still; check_seconds = seconds between positioning checks
-- (besides the checks triggered by the enemy's own actions).
movement_settings.Defaults = { edge_distance = true, move_priority = 'Normal', resume_positioning = true, check_seconds = 2 }
movement_settings.CheckRange = { 0.5, 5 }   -- s; //trust movement check <seconds>
-- Move4 (A 2026-12-13): Higher = level with main-job cures, songs and weapon skills;
-- Highest = above every action, and cancels the running one (not your own).
movement_settings.PriorityOptions = { 'Low', 'Normal', 'High', 'Higher', 'Highest' }

local function movement()
    local ok, settings = pcall(function()
        return windower.trust.settings.get_addon_settings():getSettings().movement
    end)
    return ok and settings or nil
end

function movement_settings.edges()
    local m = movement()
    if m == nil or m.edge_distance == nil then return movement_settings.Defaults.edge_distance end
    return m.edge_distance ~= false
end

function movement_settings.resume_positioning()
    local m = movement()
    if m == nil or m.resume_positioning == nil then return movement_settings.Defaults.resume_positioning end
    return m.resume_positioning ~= false
end

function movement_settings.check_seconds()
    local m = movement()
    local n = tonumber(m and m.check_seconds) or movement_settings.Defaults.check_seconds
    return math.max(movement_settings.CheckRange[1], math.min(movement_settings.CheckRange[2], n))
end

-- ActionPriority for combat positioning moves.
function movement_settings.priority()
    local m = movement()
    local value = (m and m.move_priority) or movement_settings.Defaults.move_priority
    if value == 'Low' then return ActionPriority.low end
    if value == 'High' then return ActionPriority.high end
    if value == 'Higher' then return ActionPriority.highest end
    if value == 'Highest' then return ActionPriority.interrupt end
    return ActionPriority.default
end

return movement_settings
