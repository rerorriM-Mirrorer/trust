---------------------------
-- Fork (Queue5, A 2026-12-13): `//trust queue debug on` records the game's action
-- packets from this character and its pet (category, param, how long ago), so we can
-- see which signal a pet command (Assault) or a summon (Garuda) really sends and make
-- Trust listen for it. Off by default; nothing is recorded while off.
-- @class module
-- @name ActionTrace

local ActionTrace = {}

-- Tunables (E6)
ActionTrace.Size = 8          -- packets kept, newest first
ActionTrace.enabled = false

-- Category names from the action packet (0x028).
ActionTrace.Categories = {
    [1] = 'melee', [2] = 'ranged finish', [3] = 'weapon skill / job ability finish', [4] = 'spell finish',
    [5] = 'item finish', [6] = 'job ability', [7] = 'weapon skill start', [8] = 'spell start',
    [9] = 'item start', [11] = 'monster ability', [12] = 'ranged start', [13] = 'pet ability',
    [14] = 'dance/flourish', [15] = 'rune', [16] = 'migratory',
}

ActionTrace.entries = {}

local function clock() return os.clock() end

---
-- Called for every 'action' event; keeps the ones from `player_id` or `pet_id`.
--
function ActionTrace.record(act, player_id, pet_id, now)
    if not ActionTrace.enabled or type(act) ~= 'table' then return false end
    local who
    if act.actor_id == player_id then who = 'me' elseif pet_id and act.actor_id == pet_id then who = 'pet' end
    if not who then return false end
    table.insert(ActionTrace.entries, 1, { who = who, category = act.category, param = act.param, at = now or clock() })
    for i = #ActionTrace.entries, ActionTrace.Size + 1, -1 do ActionTrace.entries[i] = nil end
    return true
end

function ActionTrace.lines(now)
    now = now or clock()
    local out = {}
    for _, e in ipairs(ActionTrace.entries) do
        out[#out + 1] = string.format('%s: category %s (%s), param %s, %.1fs ago', e.who, tostring(e.category),
            ActionTrace.Categories[e.category] or '?', tostring(e.param), now - e.at)
    end
    return out
end

function ActionTrace.set(enabled)
    ActionTrace.enabled = enabled and true or false
    if not ActionTrace.enabled then ActionTrace.entries = {} end
end

return ActionTrace
