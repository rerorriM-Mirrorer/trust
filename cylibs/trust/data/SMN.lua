Summoner = require('cylibs/entity/jobs/SMN')

local SummonerTrust = setmetatable({}, {__index = Trust })
SummonerTrust.__index = SummonerTrust

local Avatar = require('cylibs/entity/avatar')

local MagicBurster = require('cylibs/trust/roles/magic_burster')
local Summoner = require('cylibs/entity/jobs/SMN')
local Buffer = require('cylibs/trust/roles/buffer')
local Frame = require('cylibs/ui/views/frame')
local Puller = require('cylibs/trust/roles/puller')
--local Nuker = require('cylibs/trust/roles/nuker')

state.AutoAssaultMode = M{['description'] = 'Auto Assault Mode', 'Off', 'Auto'}
-- Fork (Siphon1): renamed from 'Avatar Mode' so it reads like the other Auto modes.
state.AutoAvatarMode = M{['description'] = 'Auto Avatar Mode', 'Off', 'Ifrit', 'Ramuh', 'Shiva', 'Garuda', 'Leviathan', 'Titan', 'Carbuncle', 'Diabolos', 'Fenrir', 'Siren', 'Cait Sith', 'Release'}

-- Fork (Siphon1): A's Summoning menu settings. Percent modes are read by
-- cylibs/trust/smn/siphon_logic.lua (percent); the first option is the default.
state.AutoAvatarMinMPMode = M{['description'] = 'Avatar Min MP', '20%', '0%', '10%', '30%', '40%', '50%'}
for _, value in ipairs({ '0%', '10%', '20%', '30%', '40%', '50%' }) do
	state.AutoAvatarMinMPMode:set_description(value, value == '0%' and "Always check for the Auto Avatar Mode avatar."
		or "Skip the Auto Avatar Mode check while MP is below "..value..".")
end
state.AutoAvatarReplaceMode = M{['description'] = 'Replace Avatar', 'On', 'Off'}
state.AutoAvatarReplaceMode:set_description('On', "Release a different pet to summon the Auto Avatar Mode avatar.")
state.AutoAvatarReplaceMode:set_description('Off', "Only summon when no pet is out; never replace one.")
-- Fork (Ward1): how long the avatar check waits for a usable missing Blood Pact: Ward.
state.AutoAvatarWardWaitMode = M{['description'] = 'Ward Wait', '15 s', '0 s', '5 s', '10 s', '30 s', '60 s'}
for _, value in ipairs({ '5 s', '10 s', '15 s', '30 s', '60 s' }) do
	state.AutoAvatarWardWaitMode:set_description(value, "With Buff Self and Party on, hold the avatar check up to "..value.." while a missing Blood Pact: Ward can be used.")
end
state.AutoAvatarWardWaitMode:set_description('0 s', "Never hold the avatar check for Blood Pact: Wards.")
state.AutoSiphonMode = M{['description'] = 'Auto Siphon MP', '20%', '10%', '30%', '40%', '50%', '60%', '70%', 'Off'}
for _, value in ipairs({ '10%', '20%', '30%', '40%', '50%', '60%', '70%' }) do
	state.AutoSiphonMode:set_description(value, "Elemental Siphon with the best spirit when MP is below "..value.." (needs Auto Restore Mana Mode).")
end
state.AutoSiphonMode:set_description('Off', "Never siphon on my own. //trust siphon still works.")
-- Fork (Quiet2, A 2026-12-13): Siphon chat lines (day/weather pick, MP restored, retries).
-- Off hides them; problems are still shown.
state.SiphonMessagesMode = M{['description'] = 'Siphon Messages', 'On', 'Off'}
state.SiphonMessagesMode:set_description('On', "Show Elemental Siphon progress in chat.")
state.SiphonMessagesMode:set_description('Off', "Hide Elemental Siphon progress in chat; problems are still shown.")

local siphon_logic = require('cylibs/trust/smn/siphon_logic')
local ElementalSiphonAction = require('cylibs/actions/elemental_siphon')

function SummonerTrust.new(settings, action_queue, battle_settings, trust_settings)
	local job = Summoner.new()
	local roles = S{
		Buffer.new(action_queue, trust_settings.BuffSettings, state.AutoBuffMode, job),
		MagicBurster.new(action_queue, trust_settings.NukeSettings, 0.8, L{}, job, true),
		--Nuker.new(action_queue, trust_settings.NukeSettings, 0.8, L{}, job),
		Puller.new(action_queue, trust_settings.PullSettings, job),
	}

	local self = setmetatable(Trust.new(action_queue, roles, trust_settings, job), SummonerTrust)

	self.settings = settings
	self.action_queue = action_queue
	self.party_buffs = trust_settings.BuffSettings.Gambits or L{}
	self.last_buff_time = os.time()
	self.last_avatar_check_time = os.time()
	self.is_auto_avatar_enabled = true

	return self
end

function SummonerTrust:on_init()
	Trust.on_init(self)

	if pet_util.has_pet() then
		self:update_avatar(pet_util.get_pet().id, pet_util.get_pet().name)
	end

	self:get_party():get_player():on_pet_change():addAction(
			function (_, pet_id, pet_name)
				self:update_avatar(pet_id, pet_name)
			end)

	self:on_trust_settings_changed():addAction(function(_, new_trust_settings)
		self.party_buffs = new_trust_settings.BuffSettings.Gambits or L{}
	end)
end

function SummonerTrust:tic(old_time, new_time)
	Trust.tic(self, old_time, new_time)

	self:check_avatar()
	self:check_mp()
end

function SummonerTrust:check_avatar()
	if os.time() - self.last_avatar_check_time < 10 or Condition.check_conditions(L{ InTownCondition.new() }, windower.ffxi.get_player().index) then
		return
	end
	self.last_avatar_check_time = os.time()

	-- Fork (Ward1): wait only for a ward that can go up now, for at most AutoAvatarWardWaitMode.
	if state.AutoBuffMode.value ~= 'Off' and self:ward_to_wait_for() ~= nil then
		return
	end

	-- Fork (Siphon1): never touch the pet while a siphon runs or waits in the queue.
	if self:is_siphoning() then
		return
	end

	-- Fork (Silence1): summoning is a spell, so while silenced leave the pet alone
	-- (releasing now would leave no avatar until silence wears off).
	if self:is_silenced() then
		return
	end

	if state.AutoAvatarMode.value == 'Release' then
		if self.avatar then
			local actions = L{
				JobAbilityAction.new(0, 0, 0, 'Release'),
				WaitAction.new(0, 0, 0, 2)
			}
			self:push_avatar_action(SequenceAction.new(actions, 'release_avatar'))
		end
		return
	end

	-- TODO: maybe use a mode delta to turn AutoAvatarMode Off when there are inactive buffs so I can use avatar gambits?
	-- Fork (Siphon1): Avatar Min MP and Replace Avatar decide (siphon_logic.avatar_decision).
	local player = windower.ffxi.get_player()
	local decision = siphon_logic.avatar_decision({
		siphoning = false,
		wanted = state.AutoAvatarMode.value,
		mpp = player and player.vitals and player.vitals.mpp,
		min_mode = state.AutoAvatarMinMPMode.value,
		replace_mode = state.AutoAvatarReplaceMode.value,
		has_pet = self.avatar ~= nil,
		pet_name = self.avatar and self.avatar:get_mob() and self.avatar:get_mob().name,
	})
	if decision == 'replace' then
		local actions = L{
			JobAbilityAction.new(0, 0, 0, 'Release'),
			WaitAction.new(0, 0, 0, 2),
			SpellAction.new(0, 0, 0, spell_util.spell_id(state.AutoAvatarMode.value), nil, self:get_player()),
			WaitAction.new(0, 0, 0, 2)
		}
		self:push_avatar_action(SequenceAction.new(actions, 'summon_avatar'))
	elseif decision == 'summon' then
		local actions = L{
			SpellAction.new(0, 0, 0, spell_util.spell_id(state.AutoAvatarMode.value), nil, self:get_player()),
			WaitAction.new(0, 0, 0, 2)
		}
		self:push_avatar_action(SequenceAction.new(actions, 'summon_avatar'))
	end
end

-------
-- Fork (Chain1): keeping the avatar out is upkeep, not fighting, so it passes Act's
-- fight gate (before, in Act a summon between fights was refused until the next pull;
-- A 2026-12-09 saw late avatars, especially right after a siphon).
function SummonerTrust:push_avatar_action(action)
	action.act_exempt = true
	self.action_queue:push_action(action, true)
end

-------
-- Fork (Ward1): the enabled Blood Pact: Ward the avatar check should wait for, or nil.
-- Usable = Blood Pact: Ward recast ready, enough MP, and the ward's avatar learned.
function SummonerTrust:ward_to_wait_for()
	local wait = tonumber(tostring(state.AutoAvatarWardWaitMode.value):match('^(%d+) s$'))
	if not wait or wait <= 0 then return nil end
	local player = windower.ffxi.get_player()
	local recasts = windower.ffxi.get_ability_recasts() or {}
	local ward_recast = res.job_abilities:with('en', 'Blood Pact: Ward')
	local recast_ready = ward_recast and recasts[ward_recast.recast_id] == 0
	local learned = windower.ffxi.get_spells() or {}
	local wards = {}
	for gambit in self.party_buffs:it() do
		local ability = gambit:isEnabled() and gambit:getAbility()
		if ability and ability.__type == 'BloodPactWard' then
			local buff = buff_util.buff_for_job_ability(ability:get_job_ability_id())
			local avatar = ability:get_avatar_name()
			local spell_id = avatar and spell_util.spell_id(avatar)
			wards[#wards + 1] = {
				name = ability:get_name(),
				active = buff ~= nil and buff_util.is_buff_active(buff.id),
				usable = buff ~= nil and recast_ready and spell_id ~= nil and learned[spell_id] == true
					and player ~= nil and player.vitals.mp >= ability:get_mp_cost(),
			}
		end
	end
	self.ward_missing_since = self.ward_missing_since or {}
	return siphon_logic.ward_to_wait_for(wards, self.ward_missing_since, os.time(), wait)
end

function SummonerTrust:get_inactive_buffs()
	return self.party_buffs:filter(function(gambit)
		return gambit:isEnabled() and not buff_util.is_buff_active(buff_util.buff_for_job_ability(gambit:getAbility():get_job_ability_id()).id)
	end)
end

-------
-- Fork (Silence1): true while this character is silenced (no summons, no siphon).
function SummonerTrust:is_silenced()
	return buff_util.is_buff_active(buff_util.buff_id('silence'))
end

-------
-- Fork (Siphon1): true while a siphon this Trust started is queued or running.
-- Forgets a siphon the queue dropped without running (no completion after 60 s).
function SummonerTrust:is_siphoning()
	local action = self.siphon_action
	if action == nil then return false end
	if action.completed or action.is_destroyed or os.time() - (self.siphon_started_at or 0) > 60 then
		self.siphon_action = nil
		return false
	end
	return true
end

-------
-- Fork (Siphon1): queue A's SmartSiphon sequence (cylibs/actions/elemental_siphon.lua).
-- @tparam boolean manual started by //trust siphon (reported even when it can't start)
-- @treturn boolean, string
function SummonerTrust:start_siphon(manual)
	-- Fork (Silence1): the spirit summon is a spell.
	if self:is_silenced() then
		return false, 'Silenced: Elemental Siphon needs a spirit summon.'
	end
	if self:is_siphoning() then
		return false, 'Elemental Siphon is already running ('..self.siphon_action:stage_name()..').'
	end
	local action = ElementalSiphonAction.new({ manual = manual })
	self.siphon_action = action
	self.siphon_started_at = os.time()
	action:on_action_complete():addAction(function(a, _)
		if self.siphon_action == a then self.siphon_action = nil end
		-- Let Auto Avatar Mode bring the avatar back promptly instead of up to 10 s later.
		self.last_avatar_check_time = 0
	end)
	self.action_queue:push_action(action, true)
	return true, manual and 'Elemental Siphon queued.' or nil
end

function SummonerTrust:check_mp()
	-- Fork (Siphon1): was a fixed Release -> day spirit -> 2 s -> Siphon at 20% MP with no recast,
	-- weather or learned-spell checks. Now Auto Siphon MP + siphon_logic.should_auto_siphon decide.
	if os.time() - (self.last_siphon_check_time or 0) < 2 then
		return
	end
	self.last_siphon_check_time = os.time()
	local player = windower.ffxi.get_player()
	if not player then return end
	local recasts = windower.ffxi.get_ability_recasts()
	local ok = siphon_logic.should_auto_siphon({
		restore_mode = state.AutoRestoreManaMode.value,
		siphon_mode = state.AutoSiphonMode.value,
		mpp = player.vitals and player.vitals.mpp,
		recast = recasts and recasts[siphon_logic.SIPHON_RECAST_ID],
		main_job = player.main_job,
		main_job_level = player.main_job_level,
		busy = self:is_siphoning(),
		in_town = Condition.check_conditions(L{ InTownCondition.new() }, player.index),
	})
	if ok then
		self:start_siphon(false)
	end
end

function SummonerTrust:update_avatar(pet_id, pet_name)
	if self.avatar then
		self.avatar:destroy()
		self.avatar = nil
	end
	if pet_id and L{
		'Shiva','Ramuh','Ifrit','Carbuncle','Fenrir',
		'Diabolos','Garuda','Leviathan','Titan','Siren',
		'Cait Sith','FireSpirit','IceSpirit','AirSpirit',
		'EarthSpirit','ThunderSpirit','WaterSpirit',
		'LightSpirit','DarkSpirit'
	}:contains(pet_name) then
		self.avatar = Avatar.new(pet_id, self.action_queue)
		self.avatar:monitor()
	end

	local magic_burster = self:role_with_type("magicburster")
	if magic_burster then
		magic_burster:set_nuke_settings(self:get_trust_settings().NukeSettings)
	end
	local skillchainer = self:role_with_type("skillchainer")
	if skillchainer then
		skillchainer:update_abilities()
	end
end

function SummonerTrust:get_widget()
    -- Pet automation/tracking remains active; omit its entire visual layer by default.
    local widgets = addon_settings:getSettings().widgets or {}
    if widgets.hide_pet ~= false then return nil end
	local AvatarStatusWidget = require('ui/widgets/AvatarStatusWidget')
	local petStatusWidget = AvatarStatusWidget.new(
			Frame.new(132, 324, 125, 57),
			self:get_party():get_player(),
			windower.trust.ui.get_hud(),
			windower.trust.settings.get_job_settings('SMN'),
			state.MainTrustSettingsMode
	)
	return petStatusWidget, "pet"
end

return SummonerTrust



