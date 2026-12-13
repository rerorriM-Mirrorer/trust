---------------------------
-- Fork (Tank2, A 2026-12-13): whom each enemy is going after, for Auto Tank Mode (and
-- later Flank and healers). Windower reports target_index 0 for monsters (enemybar2
-- Target2 log), so the game's own field can't tell us; instead every monster action
-- (melee round, TP move, spell, "readies"/"starts casting") records its first target,
-- and cylibs/util/target_resolver.lua (shared with enemybar2) turns that hit, the game
-- field when it has one, and the enemy's facing into one answer per enemy.
--
-- Plain Lua; the game lookups come in through `env` so it can be tested offline.
-- @class module
-- @name EnemyTargets

local resolver = require('cylibs/util/target_resolver')

local EnemyTargets = {}
EnemyTargets.__index = EnemyTargets

-- Tunables (E6). Passed to the resolver; defaults match enemybar2's.
EnemyTargets.Opts = {
    facing_tolerance = resolver.defaults.facing_tolerance, -- rad
    hit_seconds = resolver.defaults.hit_seconds,           -- s a hit counts as current
    facing_hold = resolver.defaults.facing_hold,           -- s facing must hold
    blank_seconds = resolver.defaults.blank_seconds,       -- s before an answer blanks
}
EnemyTargets.ForgetSeconds = 30   -- s without a hit before an enemy's record is dropped

---
-- env: get_mob_by_id(id), get_mob_by_index(index), clock()
--
function EnemyTargets.new(env)
    local self = setmetatable({}, EnemyTargets)
    self.env = env
    self.victims = {}   -- [enemy id] = { id = victim id, time = clock }
    self.memos = {}     -- [enemy id] = resolver memo
    return self
end

---
-- Records the first target of a monster's action. Returns enemy id, victim id when it
-- recorded something.
--
function EnemyTargets:observe(act)
    if type(act) ~= 'table' or not act.targets or not act.targets[1] then return nil end
    local victim_id = act.targets[1].id
    if victim_id == nil or victim_id == act.actor_id then return nil end
    local actor = self.env.get_mob_by_id(act.actor_id)
    if not actor or actor.spawn_type ~= 16 then return nil end
    self.victims[actor.id] = { id = victim_id, time = self.env.clock() }
    return actor.id, victim_id
end

---
-- Whom `mob` is going after: victim id (or nil) and the resolver's source
-- ('hit', 'game', 'turning', 'held', 'facing').
-- candidates: party members and pets (entities with id, x, y).
--
function EnemyTargets:target_of(mob, candidates, can_turn)
    if not mob or not mob.id then return nil end
    local now = self.env.clock()
    local hit = self.victims[mob.id]
    if hit and now - hit.time > EnemyTargets.ForgetSeconds then
        self.victims[mob.id], self.memos[mob.id], hit = nil, nil, nil
    end
    local memo = self.memos[mob.id]
    if not memo then memo = {}; self.memos[mob.id] = memo end
    local ti = mob.target_index
    local game = mob.status == 1 and ti and ti > 0 and self.env.get_mob_by_index(ti) or nil
    local result = resolver.resolve({
        mob = mob, now = now, hit = hit, game = game, memo = memo,
        candidates = candidates or {}, get = self.env.get_mob_by_id,
        can_turn = can_turn ~= false, opts = EnemyTargets.Opts,
    })
    return result.id, result.source
end

function EnemyTargets:forget(mob_id)
    self.victims[mob_id], self.memos[mob_id] = nil, nil
end

return EnemyTargets
