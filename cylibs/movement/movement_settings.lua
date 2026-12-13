---------------------------
-- Fork (Move1, A 2026-12-11): character-wide movement choices from the Movement menu.
--   edge_distance  Measure from body edges: following, Mirror Distance and Combat
--                  Distance leave that gap between bodies instead of between centres.
--                  Default on. (Fan Out slots, Path and Retreat stay centre based.)
--   move_priority  Move Priority for combat positioning (Auto, Mirror, Flank):
--                  Low / Normal / High. Default Normal (the old behaviour).
-- Missing keys (older settings files) read as the defaults.
local movement_settings = {}

movement_settings.Defaults = { edge_distance = true, move_priority = 'Normal' }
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
