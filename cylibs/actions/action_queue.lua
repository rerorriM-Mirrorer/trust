---------------------------
-- Action queue to execute Actions.
-- @class module
-- @name ActionQueue

require('tables')
require('logger')
require('vectors')
require('queues')

local DisposeBag = require('cylibs/events/dispose_bag')
local Event = require('cylibs/events/Luvent')
local JobAbilityAction = require('cylibs/actions/job_ability')
local RangedAttackAction = require('cylibs/actions/ranged_attack')
local SequenceAction = require('cylibs/actions/sequence')
local SpellAction = require('cylibs/actions/spell')
local Timer = require('cylibs/util/timers/timer')
local WeaponSkillAction = require('cylibs/actions/weapon_skill')

local Action = require('cylibs/actions/action')

local ActionQueue = {}
ActionQueue.__index = ActionQueue

ActionQueue.Mode = {}
ActionQueue.Mode.Default = "default"

ActionQueue.empty = Event.newEvent()

-- Event called when an action starts.
function ActionQueue:on_action_start()
	return self.action_start
end

-- Event called when an action ends.
function ActionQueue:on_action_end()
	return self.action_end
end

-- Event called when an action is added to the queue.
function ActionQueue:on_action_queued()
	return self.action_queued
end

function ActionQueue.new(completion, is_priority_queue, max_size, debugging_enabled, verbose, calculate_forced_delay)
	local self = setmetatable({
		current_action = nil;
	}, ActionQueue)

	self.queue = Q{}
	self.is_priority_queue = is_priority_queue
	self.max_size = max_size or 9999
	self.is_enabled = true
	self.completion = completion
	self.debugging_enabled = debugging_enabled
	self.verbose = verbose
	self.identifier = os.time()
	self.forced_delay_time = os.clock()
	self.mode = ActionQueue.Mode.Default
	self.dispose_bag = DisposeBag.new()
	self.action_start = Event.newEvent()
	self.action_end = Event.newEvent()
	self.action_queued = Event.newEvent()
	self.last_action_time = os.clock()
	self.next_action_time = os.clock()
	if calculate_forced_delay then
		local category_to_action_type = {
			[2] = RangedAttackAction.__type,
			[3] = WeaponSkillAction.__type,
			[4] = SpellAction.__type,
			[6] = JobAbilityAction.__type,
			[8] = SpellAction.__type,
		}
		self.dispose_bag:add(WindowerEvents.Action:addAction(function(action)
			if action.actor_id ~= windower.ffxi.get_player().id then
				return
			end
			if L{ 2, --[[3,]] 6 }:contains(action.category) then
				self.forced_delay_time = os.clock() + 2
			elseif action.category == 3 then
				self.forced_delay_time = os.clock() + 2
			elseif action.category == 4 or action.category == 8 and action.param == 28787 then
				self.last_action_time = os.clock()
				self.forced_delay_time = os.clock() + 3
			end
			if category_to_action_type[action.category] then
				self.last_action_type = category_to_action_type[action.category]
			end

			if self.forced_delay_time > self.next_action_time then
				--self.forced_delay_time = self.forced_delay_time - self.next_action_time
			end
		end), WindowerEvents.Action)

		windower.register_event('outgoing chunk', function(id, data)
			if id == 0x015 then
				self.next_action_time = os.clock() + 0.8
			end
		end)
	end

	self.timer = Timer.scheduledTimer(5)
	self.timer:onTimeChange():addAction(function(_)
		self:cleanup()
	end)

	self.dispose_bag:addAny(L{ self.timer })

	return self
end

function ActionQueue:destroy()
	self.destroyed = true
	Action.action_complete:removeAction(self.action_complete_id)

	self:on_action_start():removeAllActions()
	self:on_action_end():removeAllActions()
	self:on_action_queued():removeAllActions()

	self.dispose_bag:destroy()
end

function ActionQueue:get_forced_delay(action)
	local forced_delay = self.forced_delay_time - os.clock()
	if forced_delay > 0 then
		local action_type = action.__type
		if action_type == SequenceAction.__type and action.queue and action.queue:length() > 0 then
			action_type = action.queue[1].__type
		end
		if L{ JobAbilityAction.__type, SpellAction.__type, WeaponSkillAction.__type }:contains(action_type) then
			return forced_delay
		elseif action_type == RangedAttackAction.__type then
			--if self.last_action_type ~= RangedAttackAction.__type then
			--	return forced_delay
			--end
		end
	end
	return 0
end

-- Performs the next action in the queue if the
-- queue is not empty
function ActionQueue:perform_next_action()
    -- A: cancellation completes synchronously and can ask for the next action
    -- while disable() is clearing. Never start work from a disabled queue.
    if not self.is_enabled then return end
	if self.current_action ~= nil then
		return
	end
	
	if self.queue:empty() then
		ActionQueue.empty:trigger(self)
		return
	end

	-- Fork (Manual1): after the player's own action went straight through, Trust waits
	-- (hold) before its next one; a queued manual action is never held.
	if self.hold_until and os.clock() < self.hold_until and not self:front_is_manual() then
		if not self.hold_pending then
			self.hold_pending = true
			coroutine.schedule(function()
				self.hold_pending = false
				if not self.destroyed then self:perform_next_action() end
			end, self.hold_until - os.clock() + 0.05)
		end
		return
	end

	local next_action = self.queue:pop()
	if next_action ~= nil and next_action:can_perform() and next_action:validate() then
		local forced_delay = self:get_forced_delay(next_action)
		if forced_delay > 0 then
			local display_name = next_action.display_name
			-- NOTE: the latency between sending a packet and the action firing on the server can
			-- take up to 400ms, so there will be cases where we force a longer delay than necessary
			next_action = SequenceAction.new(L{
				WaitAction.new(0, 0, 0, forced_delay),
				next_action,
			}, next_action:getidentifier())
			next_action.display_name = display_name or next_action:tostring()
		end

		next_action:set_action_queue_id(self.identifier)
		if self.debugging_enabled then
			print(tostring(self.identifier)..' '..next_action:gettype()..' '..(next_action:getidentifier() or 'nil')..' start')
			windower.chat.input('// lua m')
		end
		self.current_action = next_action

		self:on_action_start():trigger(self, next_action)

		self.current_action:on_action_complete():addAction(function(a, success) self:handle_action_completed(a, success) end)
		self.current_action:set_start_time(os.time())
		-- Fork (Queue1): sub-second start for the Queue widget's "Now (2s)".
		self.current_action.queue_started_at = os.clock()
		-- Fork (EngageWith1): e.g. engage together with this action.
		if self.before_perform then
			local ok, err = pcall(self.before_perform, self.current_action)
			if not ok and self.debugging_enabled then print('before_perform: '..tostring(err)) end
		end
		self.current_action:perform()
	else
		if next_action ~= nil then
			-- Fork (Queue1): the Queue widget shows what was dropped here (target gone,
			-- out of range, not ready...): before Queue1 this left no trace at all.
			self:record_outcome(next_action, 'Skipped')
			next_action:destroy()
		end
		self:perform_next_action()
	end
end

-- Fork (Queue1): remembers the last action that ended, for the Queue widget's Last row.
-- The label is taken now, while the action can still describe itself.
function ActionQueue:record_outcome(action, result)
	local ok, label = pcall(function()
		return require('cylibs/actions/queue_view_model').label(action)
	end)
	self.last_outcome = { label = ok and label or 'Action', result = result, at = os.clock() }
	-- Queue5: the last few, newest first, for the Queue window's Last rows.
	self.last_outcomes = self.last_outcomes or {}
	table.insert(self.last_outcomes, 1, self.last_outcome)
	for i = #self.last_outcomes, 6, -1 do self.last_outcomes[i] = nil end
end

function ActionQueue:handle_action_completed(a, success)
	-- Queue5: Done / Failed / Interrupted (Move Priority Highest) / Timed Out (the stale
	-- action cleanup gave up waiting for the game's confirmation).
	local result = success and 'Done' or 'Failed'
	if self.interrupting then result = 'Interrupted' elseif self.timing_out then result = 'Timed Out' end
	self:record_outcome(a, result)
	self:on_action_end():trigger(a, success)

	self.current_action:destroy()
	self.current_action = nil

	if self.debugging_enabled then
		print('actions created: '..actions_created..' actions destroyed: '..actions_destroyed)

		print(a:gettype()..' '..(a:getidentifier() or 'nil')..' end, success: '..tostring(success))
		windower.chat.input('// lua m')
	end
	--print(a:gettype()..' '..(a:getidentifier() or 'nil')..' end, success: '..tostring(success))

	self:perform_next_action()
end

-- Pushes the given action onto the queue
function ActionQueue:push_action(action, check_duplicates)
    if self.movement_suspended and require('cylibs/movement/takeover').is_movement(action) then require('cylibs/movement/takeover').discard(action); return end
	self:cleanup()

	-- Fork (Act): an optional gate holds new actions until a fight trigger is live.
	if not self.is_enabled or (self.gate and not self.gate(action)) or (check_duplicates and check_duplicates == true and self:contains(action)) then
		action:destroy()
		return
	end
	-- Fork: a full priority queue used to drop every new action, whatever its priority,
	-- so e.g. the PLD tank helper's Banish (high) was lost behind five queued buffs and
	-- debuffs. Now a higher-priority action replaces the lowest-priority waiting one;
	-- the role that queued that one simply queues it again on a later check.
	if self:length() >= self.max_size and not (self.is_priority_queue and self:evict_lower_than(action)) then
		action:destroy()
		return
	end
	self.queue:push(action)

	if self.is_priority_queue and self.queue:length() > 1 then
		self.queue:sort(function (action1, action2)
			if action1 == nil then
				return false
			end
			if action2 == nil then
				return false
			end
			return action1:getpriority() > action2:getpriority()
		end)
	end

	if self.current_action == nil then
		self:perform_next_action()
	else
		self:on_action_queued():trigger(self)
		-- Fork (Move4, A 2026-12-13): Move Priority Highest cancels the running Trust
		-- action (a cast is stopped by the move itself); the player's own action and
		-- another interrupt-level action are left alone.
		self:interrupt_for(action)
	end
end

function ActionQueue:interrupt_for(action)
	local current = self.current_action
	local level = (ActionPriority and ActionPriority.interrupt) or 1001
	if not current or (action:getpriority() or 0) < level then return false end
	if current.manual or (current:getpriority() or 0) >= level then return false end
	self.interrupting = true
	local ok, err = pcall(function() current:cancel() end)
	self.interrupting = false
	if not ok and self.debugging_enabled then print('interrupt: '..tostring(err)) end
	return ok
end

-- Fork: removes the lowest-priority waiting action if it ranks below `action`.
-- Returns true when room was made. The running action is never touched.
function ActionQueue:evict_lower_than(action)
	local incoming = action:getpriority() or 0
	local lowest, lowest_priority = nil, nil
	for queued in self.queue:it() do
		local p = queued:getpriority() or 0
		if lowest_priority == nil or p < lowest_priority then
			lowest, lowest_priority = queued, p
		end
	end
	if lowest == nil or lowest_priority >= incoming then
		return false
	end
	local kept = {}
	for queued in self.queue:it() do
		if queued ~= lowest then kept[#kept + 1] = queued end
	end
	self.queue:clear()
	for _, queued in ipairs(kept) do self.queue:push(queued) end
	lowest:destroy()
	return true
end

-- Fork (Manual1): Trust holds its next action until `seconds` from now.
-- Queue1: `reason` (e.g. 'your action', 'chain step') is shown by the Queue widget.
function ActionQueue:hold(seconds, reason)
	local hold_until = os.clock() + (seconds or 0)
	if hold_until > (self.hold_until or 0) then
		self.hold_until = hold_until
		self.hold_reason = reason
	end
end

function ActionQueue:front_is_manual()
	for queued in self.queue:it() do
		return queued.manual == true
	end
	return false
end

-- Fork (Manual1): puts the player's own action at the front. One manual slot: an older
-- waiting manual action is replaced (its name is returned); every other waiting action
-- stays, so the queue may hold max_size + 1 for a moment. Skips the Act gate.
function ActionQueue:push_manual(action)
	if not self.is_enabled then
		action:destroy()
		return nil
	end
	local replaced
	local kept = {}
	for queued in self.queue:it() do
		if queued.manual then
			replaced = queued.spec and queued.spec.name or 'an earlier press'
			queued:destroy()
		else
			kept[#kept + 1] = queued
		end
	end
	self.queue:clear()
	self.queue:push(action)
	for _, queued in ipairs(kept) do self.queue:push(queued) end

	if self.current_action == nil then
		self:perform_next_action()
	else
		self:on_action_queued():trigger(self)
	end
	return replaced
end

-- Pushes the given actions onto the queue
function ActionQueue:push_actions(actions, check_duplicates)
    if self.movement_suspended then
        actions=actions:filter(function(action)
            if require('cylibs/movement/takeover').is_movement(action) then
                require('cylibs/movement/takeover').discard(action);return false
            end
            return true
        end)
    end
	if not self.is_enabled or (self.gate and not self.gate()) or (self:length() + actions:length()) >= self.max_size then
		for action in actions:it() do
			action:destroy()
		end
		return
	end

	if check_duplicates then
		actions = L(actions:filter(function(a) return not self:contains(a) end))
	end

	if actions:length() == 0 then
		return
	end

	for action in actions:it() do
		self.queue:push(action)
	end

	if self.is_priority_queue and self.queue:length() > 1 then
		self.queue:sort(function (action1, action2)
			if action1 == nil then
				return false
			end
			if action2 == nil then
				return false
			end
			return action2 == nil or action1:getpriority() > action2:getpriority()
		end)
	end
	if self.current_action == nil then
		self:perform_next_action()
	else
		self:on_action_queued():trigger(self)
	end
end

-- Returns true if the queue is empty
function ActionQueue:is_empty()
	return self.queue:empty()
end

-- Returns true if the queue alrady contains a matching action
function ActionQueue:contains(action)
	for a in self.queue:it() do
		if a:is_equal(action) then return true end
	end
	if self.current_action and action:is_equal(self.current_action) then
		return true
	end
	return false
end

-- Returns true if the queue already contains an action matching the given type
function ActionQueue:contains_action_of_type(action_type)
	for a in self.queue:it() do
		if a:gettype() == action_type then return true end
	end
	return false
end

-- Returns the last element in the queue, without removing it
function ActionQueue:last()
	if self.queue:empty() then
		return nil
	end
	return self.queue[self:length()-1]
end

-- Returns the number of actions in the queue
function ActionQueue:length()
	return self.queue:length()
end

-- Clears all actions if the current action has been executing for too long
function ActionQueue:cleanup()
	if self.current_action ~= nil and self.current_action:get_start_time() then
		if (os.time() - self.current_action:get_start_time()) > self.current_action:get_max_duration() then
			if self.debugging_enabled then
				print('clearing stale actions becasee '..self.current_action:gettype()..'_'..self.current_action:getidentifier())
			end
			self.timing_out = true
			local ok, err = pcall(function() self:clear() end)
			self.timing_out = false
			if not ok then error(err) end
		end
	end
end

-- Clears all actions in the queue
function ActionQueue:clear()
	if self.current_action ~= nil then
		self.current_action:cancel()
	end

	for action in self.queue:it() do
		action:destroy()
	end
	self.queue:clear()
end

function ActionQueue:set_enabled(is_enabled)
	is_enabled = is_enabled and windower.ffxi.get_player() and not L{ 2, 3 }:contains(windower.ffxi.get_player().status)
	if is_enabled then
		self:enable()
	else
		self:disable()
	end
end

-------
-- Enables the action queue.
function ActionQueue:enable()
    if self.parked then return end
	self.is_enabled = true
	self.timer:start()
end

-------
-- Disables the action queue. All queued actions will be cleared and new actions added with push_action will
-- be ignored.
function ActionQueue:disable()
	if self.is_enabled == false then
		return
	end
	self.is_enabled = false
	self:clear()
end

---
-- Sets the mode of the ActionQueue object.
--
-- This function allows you to set the operating mode for the ActionQueue.
--
-- @tparam ActionQueue.Mode mode The mode to set. Should be ActionQueue.Mode.Default.
-- @see ActionQueue.Mode
--
function ActionQueue:set_mode(mode)
	if not L{ ActionQueue.Mode.Default }:contains(mode) then
		mode = ActionQueue.Mode.default
	end
	if self.mode == mode then
		return
	end
	self.mode = mode
end

---
-- Gets the current operating mode of the ActionQueue object.
--
-- @treturn ActionQueue.Mode Returns the current mode, which can be ActionQueue.Mode.Default.
-- @see ActionQueue.Mode
--
function ActionQueue:get_mode()
	return self.mode
end

-- Debug functions

-------
-- Returns the list of actions in the queue.
-- @treturn L List of actions
--
function ActionQueue:get_actions()
	local actions = L{}
	if self.current_action then
		actions:append(self.current_action)
	end
	for action in self.queue:it() do
		actions:append(action)
	end
	return actions
end

function ActionQueue:has_action(identifier)
	if self.current_action and self.current_action:getidentifier() == identifier then
		return true
	end
	for action in self.queue:it() do
		if action:getidentifier() == identifier then
			return true
		end
	end
	return false
end

return ActionQueue



