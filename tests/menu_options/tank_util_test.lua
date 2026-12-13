-- Tanker decisions: production tank_util against plain mob tables. Host simulation only.
local pass, fail = 0, 0
local function check(name, ok)
    if ok then pass = pass + 1 else fail = fail + 1; print('FAIL: ' .. name) end
end
local tu = require('cylibs/util/tank_util')

-- Tank (index 1) at origin; Myrr (index 2, 40% HP) and Cioara (index 3, 90% HP).
local function ctx(mobs)
    return {
        me = { index = 1, x = 0, y = 0 },
        party = { [1] = { id = 101, hpp = 100 }, [2] = { id = 102, hpp = 40 }, [3] = { id = 103, hpp = 90 } },
        mobs = mobs, max_range = 20,
    }
end
local function mob(id, x, y, target_index, extra)
    local m = { id = id, index = id, x = x, y = y, spawn_type = 16, hpp = 100, status = 1,
                target_index = target_index, claim_id = 101 }
    for k, v in pairs(extra or {}) do m[k] = v end
    return m
end
local all = { Banishga = true, Flash = true, Provoke = true }

-- Loose detection
local main = mob(10, 3, 0, 1)                         -- on the tank: not loose
local onMyrr = mob(11, 8, 0, 2)
local onCioara = mob(12, 5, 5, 3)
local otherParty = mob(13, 4, 0, 2, { claim_id = 999 }) -- claimed by another party
local dead = mob(14, 4, 0, 2, { hpp = 0 })
local far = mob(15, 30, 0, 2)
local npc = mob(16, 4, 0, 2, { spawn_type = 2 })
local loose = tu.loose_enemies(ctx({ main, onMyrr, onCioara, otherParty, dead, far, npc }))
check('only party-attacking, live, in-range monsters are loose', #loose == 2)
check('enemy on lowest-HP member first', loose[1] and loose[1].id == 11)

-- Single loose enemy -> Flash
local c = tu.choose(ctx({ main, onMyrr }), all, {}, 100)
check('single loose -> Flash on it', c and c.name == 'Flash' and c.target.id == 11)
c = tu.choose(ctx({ main, onMyrr }), { Provoke = true }, {}, 100)
check('Flash not ready -> Provoke', c and c.name == 'Provoke')
c = tu.choose(ctx({ main, onMyrr }), { Provoke = true, ['Banish II'] = true, Banish = true }, {}, 100)
check('Flash not ready, WAR sub -> Provoke before Banishes', c and c.name == 'Provoke')
c = tu.choose(ctx({ main, onMyrr }), { ['Banish II'] = true, Banish = true }, {}, 100)
check('Flash and Provoke not ready -> Banish II', c and c.name == 'Banish II')
c = tu.choose(ctx({ main, onMyrr }), { Banish = true }, {}, 100)
check('only Banish ready -> Banish', c and c.name == 'Banish')
c = tu.choose(ctx({ main, mob(11, 18, 0, 2) }), { Provoke = true }, {}, 100)
check('Provoke out of range -> nothing', c == nil)
c = tu.choose(ctx({ main }), all, {}, 100)
check('nothing loose -> nothing', c == nil)

-- Retry delay
c = tu.choose(ctx({ main, onMyrr }), all, { [11] = 97 }, 100)
check('acted 3s ago -> wait', c == nil)
c = tu.choose(ctx({ main, onMyrr }), all, { [11] = 90 }, 100)
check('acted 10s ago -> act again', c and c.name == 'Flash')

-- Banishga
local a = mob(20, 8, 0, 2)
local b = mob(21, 10, 2, 3)
-- Tank2 (A 2026-12-13): single-target moves first; Banishga only when none can be used.
c = tu.choose(ctx({ main, a, b }), all, {}, 100)
check('two loose close together, Flash ready -> Flash first', c and c.name == 'Flash')
c = tu.choose(ctx({ main, a, b }), { Banishga = true }, {}, 100)
check('two loose close together, no single move -> Banishga', c and c.name == 'Banishga' and #c.marks == 2)
local idle = mob(30, 12, 6, nil, { claim_id = 0, status = 0 })
c = tu.choose(ctx({ main, a, b, idle }), { Banishga = true }, {}, 100)
check('uninvolved monster near cluster -> no Banishga', c == nil)
local spread = mob(21, 8, 15, 3)
c = tu.choose(ctx({ main, a, spread }), all, {}, 100)
check('two loose far apart -> Flash', c and c.name == 'Flash')
c = tu.choose(ctx({ main, a, b }), { Flash = true }, {}, 100)
check('Banishga not ready -> Flash', c and c.name == 'Flash')

-- Tank2: a cure on the hurt member being hit, after single moves, before Banishga.
local function ctxp(mobs)
    local x = ctx(mobs)
    x.party[2].x, x.party[2].y = 6, 0
    x.party[3].x, x.party[3].y = 5, 5
    return x
end
local cures = { Cure = true, ['Cure II'] = true, ['Cure III'] = true, ['Cure IV'] = true }
c = tu.choose(ctxp({ main, onMyrr }), { Cure = true, ['Cure II'] = true, ['Cure III'] = true, ['Cure IV'] = true, Banishga = true }, {}, 100)
check('Myrr at 40% -> Cure IV on Myrr', c and c.name == 'Cure IV' and c.target.x == 6 and c.enemy.id == 11)
c = tu.choose(ctxp({ main, onMyrr }), { ['Cure III'] = true }, {}, 100)
check('Tank3b: 40%, only Cure III ready -> Cure III', c and c.name == 'Cure III')
c = tu.choose(ctxp({ main, onCioara }), cures, {}, 100)
check('member above CureHpp -> no cure', c == nil)
c = tu.choose(ctxp({ main, onMyrr }), { Flash = true, ['Cure III'] = true }, {}, 100)
check('Flash ready -> Flash before the cure', c and c.name == 'Flash')
-- Tank3: the cure goes before Banish II/Banish/Holy; sized to HP.
c = tu.choose(ctxp({ main, onMyrr }), { ['Banish II'] = true, ['Cure III'] = true }, {}, 100)
check('Tank3: cure before Banish II', c and c.name == 'Cure III')
local x3 = ctxp({ main, onMyrr }); x3.party[2].hpp = 60
c = tu.choose(x3, cures, {}, 100)
check('Tank3b: 60% -> Cure III', c and c.name == 'Cure III')
x3.party[2].hpp = 70
c = tu.choose(x3, cures, {}, 100)
check('Tank3b: 70% -> Cure II', c and c.name == 'Cure II')
x3.party[2].hpp = 80
c = tu.choose(x3, cures, {}, 100)
check('Tank3: 80% -> Cure', c and c.name == 'Cure')
x3.party[2].hpp = 40
c = tu.choose(x3, { Cure = true }, {}, 100)
check('Tank3: only Cure ready -> Cure', c and c.name == 'Cure')
x3.party[2].hpp = 90
c = tu.choose(x3, { ['Banish II'] = true, ['Cure III'] = true }, {}, 100)
check('Tank3: member healthy -> Banish II', c and c.name == 'Banish II')
-- Tank3: pets are rescued only with rescue_pets, and never cured.
local xp = ctxp({ main, onMyrr }); xp.party[2].pet = true
check('Tank3: enemy on a pet not loose by default', #tu.loose_enemies(xp) == 0)
xp.rescue_pets = true
c = tu.choose(xp, { ['Cure III'] = true, ['Banish II'] = true }, {}, 100)
check('Tank3: rescue_pets -> Banish II, never a cure on the pet', c and c.name == 'Banish II')
-- Tank2: the resolver's answer (ctx.victim_of) replaces target_index.
local x = ctx({ mob(40, 8, 0, 0), mob(41, 9, 0, 0) })
x.victim_of = function(m) return m.id == 40 and 2 or 1 end
local l = tu.loose_enemies(x)
check('victim_of: only the mob after Myrr is loose', #l == 1 and l[1].id == 40 and l[1].victim_index == 2)
c = tu.choose(x, { Flash = true }, {}, 100)
check('victim_of: Flash on that mob', c and c.name == 'Flash' and c.target.id == 40)
x.victim_of = function() return nil end
check('victim_of nil (unknown) -> nothing loose', #tu.loose_enemies(x) == 0)

print(string.format('tank_util_test: %d pass, %d fail', pass, fail))
if fail > 0 then os.exit(1) end
