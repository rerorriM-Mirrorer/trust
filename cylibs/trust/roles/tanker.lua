---------------------------
-- Fork addition: Tanker role. While Auto Tank Mode is Auto and this character is engaged,
-- it pulls loose enemies (ones attacking another party member) back onto itself:
--   two or more loose enemies close together, nothing else nearby -> Banishga
--   otherwise, the enemy hitting the lowest-HP party member -> Flash, else Provoke
--   (WAR subjob), else Banish II, else Banish, else Holy (last resort)
-- "Party" includes alter egos (trusts) and every party member's pet.
-- It never moves and never changes the engaged target: spells and abilities are aimed at
-- the loose enemy by index, so the tank stays on the party leader's target. Each enemy is
-- left alone for a few seconds after an attempt. Decisions live in cylibs/util/tank_util.lua.
-- First version: added to PLD only (cylibs/trust/data/PLD.lua). Provoke needs a WAR subjob.
-- @class module
-- @name Tanker

local tank_util = require('cylibs/util/tank_util')
local EnemyTargets = require('cylibs/battle/enemy_targets')

local Gambiter = require('cylibs/trust/roles/gambiter')
local Tanker = setmetatable({}, { __index = Gambiter })
Tanker.__index = Tanker
Tanker.__class = "Tanker"

function Tanker.new(action_queue)
    local self = setmetatable(Gambiter.new(action_queue, { Gambits = L{} }, L{ state.AutoTankMode }), Tanker)
    self.action_queue = action_queue
    self.recent = {}
    self.abilities = {
        Banishga = Spell.new('Banishga', L{}, L{}),
        Flash = Spell.new('Flash', L{}, L{}),
        Provoke = JobAbility.new('Provoke', L{}, L{}),
        ['Banish II'] = Spell.new('Banish II', L{}, L{}),
        Banish = Spell.new('Banish', L{}, L{}),
        Holy = Spell.new('Holy', L{}, L{}),
        -- Tank2: a cure on the member being hit also pulls hate.
        ['Cure IV'] = Spell.new('Cure IV', L{}, L{}),
        ['Cure III'] = Spell.new('Cure III', L{}, L{}),
        ['Cure II'] = Spell.new('Cure II', L{}, L{}),
        Cure = Spell.new('Cure', L{}, L{}),
    }
    -- Fork (Tank2, A 2026-12-13): whom each enemy is after, from its actions (who it
    -- hit), the game's field and its facing (cylibs/util/target_resolver.lua, shared
    -- with enemybar2). Windower gives monsters no target index, so the helper never
    -- saw a loose enemy before this.
    self.targets = EnemyTargets.new({
        get_mob_by_id = function(id) return windower.ffxi.get_mob_by_id(id) end,
        get_mob_by_index = function(index) return windower.ffxi.get_mob_by_index(index) end,
        clock = os.clock,
    })
    self.last_poll = -100
    self.last_event_check = -100
    return self
end

-- Tunables (E6)
Tanker.PollSeconds = 2      -- s between backstop checks (catches enemies turning toward someone)
Tanker.EventSeconds = 0.3   -- s; at most one hit-triggered check this often

-------
-- Tank2: check the moment an enemy's action lands on someone other than the tank.
function Tanker:on_add()
    Gambiter.on_add(self)
    self.gambiter_dispose_bag:add(WindowerEvents.Action:addAction(function(act)
        local enemy_id, victim_id = self.targets:observe(act)
        if not enemy_id then return end
        local me = windower.ffxi.get_player()
        if not me or victim_id == me.id or me.status ~= 1 or not self:is_enabled() then return end
        local now = os.clock()
        if now - self.last_event_check < Tanker.EventSeconds then return end
        self.last_event_check = now
        self:check_gambits(true)
    end), WindowerEvents.Action)
end

function Tanker:get_type()
    return "tanker"
end

function Tanker:allows_duplicates()
    return false
end

function Tanker:allows_multiple_actions()
    return false
end

function Tanker:get_cooldown()
    return 1
end

-- Tank2+: high (user request). Ahead of buffs, gambits and ordinary cures queued at the
-- same time; emergency cures, weaponskills and skillchain steps (highest) still go first.
-- Tank2 (A 2026-12-13): rescues rank with main-job cures and songs (Higher).
function Tanker:get_priority()
    return ActionPriority.highest or ActionPriority.high
end

-- Known, off cooldown, and (for spells) enough MP.
function Tanker:is_ready(name, player)
    local ability = self.abilities[name]
    if ability == nil or not ability:is_valid() then
        return false
    end
    if not Condition.check_conditions(ability:get_conditions(), player.index) then
        return false
    end
    if ability.get_spell then
        local spell = ability:get_spell()
        if spell and spell.mp_cost and player.vitals and player.vitals.mp < spell.mp_cost then
            return false
        end
    end
    return true
end

-- Snapshot of what tank_util needs from the game.
function Tanker:get_context(player)
    local me = windower.ffxi.get_mob_by_index(player.index)
    if me == nil then
        return nil
    end
    local party, by_id, candidates = {}, {}, {}
    local function add(mob, hpp, name, pet)
        party[mob.index] = { id = mob.id, hpp = hpp, x = mob.x, y = mob.y, index = mob.index, name = name or mob.name, pet = pet }
        by_id[mob.id] = mob.index
        candidates[#candidates + 1] = mob
    end
    for key, member in pairs(windower.ffxi.get_party()) do
        if type(member) == 'table' and type(key) == 'string' and key:match('^p%d$') and member.mob then
            add(member.mob, member.hpp, member.name)
            -- Pets count too: an enemy hitting Myrr's avatar or a puppet is loose.
            local pet = member.mob.pet_index and windower.ffxi.get_mob_by_index(member.mob.pet_index)
            if pet and pet.hpp and pet.hpp > 0 then
                add(pet, pet.hpp, nil, true)
            end
        end
    end
    local mobs = {}
    for _, mob in pairs(windower.ffxi.get_mob_array()) do
        if mob.spawn_type == 16 then
            mobs[#mobs + 1] = mob
        end
    end
    local targets = self.targets
    -- Tank3: pets are only rescued with Auto Tank Pets On (default Off).
    local rescue_pets = state.AutoTankPetsMode ~= nil and state.AutoTankPetsMode.value == 'On'
    return { me = me, party = party, mobs = mobs, candidates = candidates, rescue_pets = rescue_pets,
        max_range = tank_util.FlashRange + 1,
        victim_of = function(mob)
            local id = targets:target_of(mob, candidates)
            return id and by_id[id] or nil
        end }
end

-- force: an enemy just hit someone other than the tank (Tank2); otherwise the backstop
-- runs at most every PollSeconds.
function Tanker:check_gambits(force)
    if force ~= true then force = false end
    if not self:is_enabled() or (os.clock() - self.last_gambit_time) < self:get_cooldown() then
        return
    end
    if not force then
        if os.clock() - self.last_poll < Tanker.PollSeconds then return end
        self.last_poll = os.clock()
    end
    if self.action_queue.pull_action or self.action_queue:has_action(self:get_action_identifier()) then
        return
    end
    local player = windower.ffxi.get_player()
    if player == nil or player.status ~= 1 then
        return -- only while engaged
    end
    local ctx = self:get_context(player)
    if ctx == nil then
        return
    end
    local ready = {}
    for name, _ in pairs(self.abilities) do
        ready[name] = self:is_ready(name, player)
    end
    local now = os.clock()
    local choice = tank_util.choose(ctx, ready, self.recent, now)
    if choice == nil then
        return
    end
    self:perform_choice(choice, now, ctx)
end

function Tanker:perform_choice(choice, now, ctx)
    local target_index, target_id = choice.target.index, choice.target.id
    local enemy = choice.enemy or choice.target
    local enemy_index, enemy_id = enemy.index, enemy.id
    local action = self.abilities[choice.name]:to_action(target_index, self:get_player())
    if action == nil then
        return
    end
    for _, mob in ipairs(choice.marks) do
        self.recent[mob.id] = now
    end
    self.last_gambit_time = now
    action.priority = self:get_priority()
    action.identifier = self:get_action_identifier()
    -- Re-check just before it fires: the enemy must still exist and not be attacking us
    -- already (another party member may have pulled it, or it died).
    -- Tank2: in the Queue window, "Flash > Crab (for Myrr)".
    local victim = ctx and enemy.victim_index and ctx.party[enemy.victim_index]
    action.display_name = choice.name..' > '..tostring(choice.target.name or 'enemy')
        ..(victim and victim.name and (' (for '..victim.name..')') or '')
    action.validate = function()
        if not self:is_enabled() then return false end
        local target = windower.ffxi.get_mob_by_index(target_index)
        local mob = windower.ffxi.get_mob_by_index(enemy_index)
        local p = windower.ffxi.get_player()
        if target == nil or target.id ~= target_id or (target.hpp or 0) <= 0 then return false end
        if mob == nil or mob.id ~= enemy_id or (mob.hpp or 0) <= 0 or p == nil then return false end
        -- Tank2: skip it if the enemy is already back on the tank.
        local after = self.targets:target_of(mob, ctx and ctx.candidates or nil)
        return after ~= p.id
    end
    if logger.isEnabled then
        logger.notice(self.__class, 'perform_choice', choice.name, choice.target.name or target_index)
    end
    self.action_queue:push_action(action, true)
end

return Tanker
