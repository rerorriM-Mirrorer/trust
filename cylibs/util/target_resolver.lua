-- Fork (Tank2, A 2026-12-13): copied unchanged from rerorriM-Mirrorer/enemybar2
-- targetResolver.lua at test/target2-2026-12-13@de1d28a (Target2). Keep the two copies
-- the same; change it in enemybar2 first, then copy here.
-- A: Target1 (2026-12-13). Works out whom an enemy is targeting from three
-- separate readings, so EnemyBar2 and (later) Trust can share one answer.
--
-- This file is plain Lua 5.1 with no Windower calls inside: the caller passes
-- the game data in. That keeps it testable offline and lets the same file be
-- copied into Trust unchanged (planned: cylibs/util/target_resolver.lua).
--
-- The three readings:
--   hit    - the last character this enemy acted on (melee round, TP move,
--            spell, including "readies"/"starts casting" packets), and how long ago.
--   game   - the game's own target field (mob.target_index), resolved to an entity.
--   facing - which candidate (party member or pet) the enemy is facing, within
--            facing_tolerance radians either side, nearest first.
local resolver={}

-- Tunables (all overridable per call through opts; enemybar2 saves them in settings).
resolver.defaults={
    facing_tolerance=0.15, -- radians either side of straight ahead (about 8.6 degrees)
    hit_seconds=4,         -- seconds a hit still counts as current
    facing_range=30,       -- yalms; candidates further away are never "faced"
    facing_hold=0.6,       -- seconds facing must stay on one character to count
    blank_seconds=1,       -- seconds without support before an answer goes blank
}

-- Status ids that stop an enemy turning: sleep 2/19, petrify 7, stun 10, bind 11, terror 28.
-- (A 2026-11-24: skip facing for enemies that can't turn.)
resolver.no_turn_status={[2]=true,[19]=true,[7]=true,[10]=true,[11]=true,[28]=true}

local TWO_PI=2*math.pi

-- FFXI facing runs the opposite way to math.atan2: an entity with facing f looks
-- along (cos(-f), sin(-f)). This matches Trust's flanking_util (confirmed live).
-- Returns the absolute angle in radians (0..pi) between where `mob` looks and the
-- direction to `other`, or nil when either position is missing.
function resolver.facing_delta(mob,other)
    if not mob or not other or mob.facing==nil or mob.x==nil or other.x==nil then return nil end
    local dx,dy=other.x-mob.x,other.y-mob.y
    if dx*dx+dy*dy<1e-6 then return 0 end -- standing on top of each other
    local wanted=-math.atan2(dy,dx)
    -- Wrap the difference into 0..pi, so the seam at +/-pi causes no false misses.
    local d=(mob.facing-wanted)%TWO_PI
    if d>math.pi then d=TWO_PI-d end
    return d
end

-- True only when `other` is in FRONT of `mob` within the tolerance.
-- (The classic check folded the angle in half, so "directly away" also passed.)
function resolver.faces(mob,other,tolerance)
    local d=resolver.facing_delta(mob,other)
    return d~=nil and d<=(tolerance or resolver.defaults.facing_tolerance)
end

local function dist2(a,b)
    local dx,dy=a.x-b.x,a.y-b.y
    return dx*dx+dy*dy
end

-- The nearest candidate the enemy faces, or nil.
function resolver.faced(mob,candidates,tolerance,range)
    local best,best_d
    local max2=(range or resolver.defaults.facing_range)^2
    for _,c in ipairs(candidates or {}) do
        if c and c.x and c.id~=mob.id then
            local d=dist2(mob,c)
            if d<=max2 and resolver.faces(mob,c,tolerance) and (not best_d or d<best_d) then best,best_d=c,d end
        end
    end
    return best
end

-- input fields:
--   mob        the enemy entity (needs id, x, y, facing; status 1 = engaged)
--   now        seconds (any clock, same one used for hit.time)
--   hit        {id=, time=} last character the enemy acted on, or nil
--   game       entity from mob.target_index, or nil when unset/unknown
--   memo       a table the caller keeps per enemy between calls (answer, timers)
--   candidates list of party members and pets (entities with id, x, y)
--   get        function(id) -> entity or nil, to look up hit/answer positions
--   can_turn   false while asleep/petrified/stunned/bound/terrorized
--   opts       optional {facing_tolerance=, hit_seconds=, facing_range=,
--              facing_hold=, blank_seconds=}
-- returns {id=, source='hit'|'game'|'turning'|'held'|'facing'|nil, readings={...}}
--
-- Target2 (2026-12-13, after A's first logs): facing only counts once it has
-- pointed at the same character for facing_hold seconds, a fresh hit stands on
-- its own, and an answer only goes blank after blank_seconds with no support.
-- That removes the sub-second flicker seen with several enemies around a party.
function resolver.resolve(input)
    local opts=input.opts or {}
    local tol=opts.facing_tolerance or resolver.defaults.facing_tolerance
    local hit_seconds=opts.hit_seconds or resolver.defaults.hit_seconds
    local hold=opts.facing_hold or resolver.defaults.facing_hold
    local blank=opts.blank_seconds or resolver.defaults.blank_seconds
    local mob,get,now=input.mob,input.get or function() return nil end,input.now
    local memo=input.memo or {}
    local can_turn=input.can_turn~=false
    local engaged=mob.status==1

    local readings={}
    local hit=input.hit
    if hit and hit.id then
        local age=now-(hit.time or now)
        local entity=get(hit.id)
        readings.hit={id=hit.id,age=age,fresh=age<=hit_seconds,
            faces=entity and resolver.faces(mob,entity,tol) or false,
            delta=entity and resolver.facing_delta(mob,entity) or nil}
    end
    local game=input.game
    if game and game.id and game.id~=mob.id then
        readings.game={id=game.id,faces=resolver.faces(mob,game,tol)}
    end
    -- Facing has to stay on the same character for `hold` seconds to count.
    local faced=can_turn and resolver.faced(mob,input.candidates,tol,opts.facing_range) or nil
    local faced_id=faced and faced.id or nil
    if faced_id~=memo.face_id then memo.face_id,memo.face_since=faced_id,now end
    local steady=faced_id and now-(memo.face_since or now)>=hold-1e-9 and faced_id or nil
    if faced_id then readings.facing={id=faced_id,steady=steady~=nil} end

    local id,source
    local h,g=readings.hit,readings.game
    if h and h.fresh then
        -- 1. A fresh hit is the answer, unless the enemy has steadily turned to
        --    someone else since (the switch shows before its next hit lands).
        -- "Since" matters: the turn must have started after that hit landed.
        if steady and steady~=h.id and (hit.time or now)<(memo.face_since or now) then
            id=steady
            source=(g and g.id==steady) and 'game' or 'turning'
        else
            id,source=h.id,'hit'
        end
    elseif g then
        -- 2. The game's own target field.
        id,source=g.id,'game'
    elseif memo.answer then
        -- 3. Keep the last answer while nothing contradicts it: a steady turn to
        --    someone else replaces it; losing sight of it blanks after `blank`.
        if steady and steady~=memo.answer and engaged then
            id,source=steady,'facing'
        else
            local entity=get(memo.answer)
            local supported=not can_turn or (entity~=nil and resolver.faces(mob,entity,tol))
            if supported then memo.lost_since=nil
            else memo.lost_since=memo.lost_since or now end
            if supported or now-memo.lost_since<blank-1e-9 then id,source=memo.answer,'held' end
        end
    elseif steady and engaged then
        -- 4. An engaged enemy steadily facing someone it hasn't acted on yet.
        id,source=steady,'facing'
    end
    if id~=memo.answer then memo.lost_since=nil end
    memo.answer=id
    return {id=id,source=source,readings=readings}
end

-- Short one-line summary for //eb why: "hit Myrr 1.2s | game Myrr | face Myrr > Myrr (hit)".
function resolver.describe(result,name_of,extra)
    name_of=name_of or function(id) return tostring(id) end
    local r=result.readings or {}
    local parts={}
    if r.hit then
        local angle=r.hit.delta and string.format(' %ddeg',math.floor(math.deg(r.hit.delta)+.5)) or ''
        parts[#parts+1]=string.format('hit %s %.1fs%s',name_of(r.hit.id),r.hit.age,angle)
    else parts[#parts+1]='hit -' end
    parts[#parts+1]=(r.game and ('game '..name_of(r.game.id)) or 'game -')..(extra or '')
    parts[#parts+1]=r.facing and ('face '..name_of(r.facing.id)..(r.facing.steady and '' or '?')) or 'face -'
    local answer=result.id and (name_of(result.id)..' ('..result.source..')') or 'none'
    return table.concat(parts,' | ')..' > '..answer
end

return resolver
