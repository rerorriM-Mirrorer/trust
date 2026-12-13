_addon.author = 'Cyrite'
_addon.commands = {'Trust','trust'}
_addon.name = 'Trust'
_addon.version = '17.7.3'
-- Fork: package label, bumped with every test package (A 2026-12-11). Shown by //trust version.
_addon.build = 'Test34 (Queue6+Chain4+Spirit1)'
_addon.release_notes = ""
_addon.release_url = "https://github.com/cyritegamestudios/trust/releases"
_addon.start_time = os.time()
_addon.timeout = nil

windower.trust = {}
local controller_menu
local control_publish
local queue_share
local queue_share_event
local action_trace_event
local movement_receiver
local widget_autohide
local widget_autohide_events
local autorun_monitor
local movement_keyboard
windower.trust.get_temp_dir = function(file_name)
	if file_name then
		return string.format("%s/temp/%s", windower.addon_path..'data', file_name)
	else
		return string.format("%s/temp", windower.addon_path..'data')
	end
end

-- Main

function load_user_files(main_job_id, sub_job_id)
	local start_time = os.clock()

	addon_system_message("Loaded Trust v".._addon.version..(_addon.build and (" ".._addon.build) or ""))

	local blacklisted_addons = L{}
	for addon_name in L{ 'ata', 'ATA' }:it() do
		local addon_path = string.format("%s/%s/%s/%s.lua", windower.windower_path, 'addons', addon_name, addon_name)

		if windower.file_exists(addon_path) then
			blacklisted_addons:append(addon_name)
		end
	end
	if blacklisted_addons:length() > 0 then
		addon_system_error(string.format("Please unload the following addons or Trust will not work properly: %s", localization_util.commas(blacklisted_addons)))
	end

	action_queue = ActionQueue.new(nil, true, 5, false, true, true)
    action_queue.control_state = 'Paused'
    action_queue.gate = function(action)
        return require('cylibs/trust/act_gate').open(action_queue, player and player.party, action)
    end

	addon_enabled = ValueRelay.new(false)
	addon_enabled:onValueChanged():addAction(function(_, isEnabled)
        -- Act is a running state too; only Control.set chooses between Act and Active.
        if isEnabled and not action_queue.parked then
            if action_queue.control_state ~= 'Act' then action_queue.control_state = 'Active' end
        elseif action_queue.control_state ~= 'Retreat' and not action_queue.parked then action_queue.control_state = 'Paused' end
		if isEnabled then
			player.player:monitor()
			action_queue:enable()
		else
			action_queue:disable()
            require('cylibs/movement/recovery').reset()
            -- A: retire any formation/path step, then resume plain following
            -- independently of job automation. Manual takeover has its own gate.
            local trust = player and player.trust and player.trust.main_job
            local follower = trust and trust:role_with_type('follower')
            if follower then follower:stop_following() end
            for _,job in pairs(player and player.trust and {
                player.trust.main_job, player.trust.sub_job } or {}) do
                local reacter=job:role_with_type('reacter')
                if reacter then reacter.react_action_queue:disable() end
            end
            windower.ffxi.run(false)
            windower.ffxi.follow()
		end
        do
            local trust = player and player.trust and player.trust.main_job
            local follower = trust and trust:role_with_type('follower')
            if follower then
                if isEnabled and not action_queue.movement_suspended then follower.manual_pause=false;follower.recovery_paused=false end
                follower:start_following()
            end
        end
	end)

	main_job_id = tonumber(main_job_id)

	if main_job_id and res.jobs[main_job_id] then
		player.main_job_id = main_job_id
		if res.jobs[main_job_id] then
			player.main_job_name = res.jobs[main_job_id]['en']
			player.main_job_name_short = res.jobs[main_job_id]['ens']
		end
	end

	if sub_job_id and res.jobs[sub_job_id] then
		player.sub_job_id = sub_job_id
		if res.jobs[sub_job_id] then
			player.sub_job_name = res.jobs[sub_job_id]['en']
			player.sub_job_name_short = res.jobs[sub_job_id]['ens']
		end
	end

	player.player = Player.new(windower.ffxi.get_player().id)
	player.player:monitor()

	local party_chat = PartyChat.new(addon_settings:getSettings().chat.ipc_enabled)

	player.alliance = Alliance.new(party_chat)
	player.alliance:monitor()
	player.party = player.alliance:get_parties()[1]
	player.party:add_party_member(windower.ffxi.get_player().id, windower.ffxi.get_player().name)
	player.party:set_assist_target(player.party:get_player())

	handle_status_change(windower.ffxi.get_player().status, windower.ffxi.get_player().status)

	local MigrationManager = require('settings/migrations/migration_manager')

	migration_manager = MigrationManager.new(main_trust_settings, addon_settings, weapon_skill_settings)
	migration_manager:perform()

	if player.sub_job_name ~= 'None' then
		sub_job_migration_manager = MigrationManager.new(sub_trust_settings, addon_settings, nil)
		sub_job_migration_manager:perform()
	end

	state.MainTrustSettingsMode:on_state_change():addAction(function(_, new_value)
		i18n.set_current_gearswap_locale(player.trust.main_job_settings[new_value].GearSwapSettings.Language or i18n.Locale.English)
		player.trust.main_job:set_trust_settings(player.trust.main_job_settings[new_value])
	end)

	state.SubTrustSettingsMode:on_state_change():addAction(function(_, new_value)
		player.trust.sub_job:set_trust_settings(player.trust.sub_job_settings[new_value])
	end)

	local TrustFactory = require('cylibs/trust/trust_factory')
	main_job_trust, sub_job_trust = TrustFactory.trusts(
			trust_for_job_short(player.main_job_name_short, addon_settings:getSettings(), player.trust.main_job_settings.Default, addon_settings, action_queue, player.player, player.alliance, player.party),
			trust_for_job_short(player.sub_job_name_short, addon_settings:getSettings(), player.trust.sub_job_settings.Default, addon_settings, action_queue, player.player, player.alliance, player.party)
	)

	main_job_trust:init()
	sub_job_trust:init()

	player.trust.main_job = main_job_trust
	player.trust.sub_job = sub_job_trust

    require('cylibs/movement/recovery').bind(player.player)

	local skillchainer = Skillchainer.new(action_queue, weapon_skill_settings, player.trust.main_job:get_job())

	if player.trust.main_job:role_with_type("puller") == nil and player.trust.sub_job:role_with_type("puller") == nil then
		local pull_abilities = player.trust.main_job_settings.Default.PullSettings.Abilities
		if pull_abilities == nil or pull_abilities:length() == 0 then
			pull_abilities = L{ Approach.new() }
		end
		player.trust.main_job:add_role(Puller.new(action_queue, player.trust.main_job_settings.Default.PullSettings, player.trust.main_job))
	end

	player.trust.main_job:add_role(Reacter.new(action_queue, player.trust.main_job_settings.Default.ReactionSettings, skillchainer))
	player.trust.main_job:add_role(Gambiter.default(action_queue, player.trust.main_job_settings.Default.GambitSettings))
	player.trust.main_job:add_role(Attacker.new(action_queue, player.trust.main_job_settings.Default.CombatSettings))
	player.trust.main_job:add_role(CombatMode.new(action_queue, player.trust.main_job_settings.Default.CombatSettings, addon_enabled))
	local follower = Follower.new(action_queue, addon_settings:getSettings().follow.distance, addon_settings)
	player.trust.main_job:add_role(follower)
	player.trust.main_job:add_role(Pather.new(action_queue, 'data/paths/', follower, player.trust.main_job:role_with_type("puller")))
	player.trust.main_job:add_role(skillchainer)
	player.trust.main_job:add_role(Spammer.new(action_queue, weapon_skill_settings))
	player.trust.main_job:add_role(Cleaver.new(action_queue, weapon_skill_settings))
	player.trust.main_job:add_role(Truster.new(action_queue, addon_settings:getSettings().battle.trusts))
	player.trust.main_job:add_role(Aftermather.new(action_queue, player.trust.main_job:role_with_type("skillchainer")))

	if player.sub_job_name_short ~= 'NON' then
		player.trust.sub_job:add_role(Reacter.new(action_queue, player.trust.sub_job_settings.Default.ReactionSettings, skillchainer))
		player.trust.sub_job:add_role(Gambiter.default(action_queue, player.trust.sub_job_settings.Default.GambitSettings))
	end

	player.trust.main_job:on_trust_roles_changed():addAction(function(trust, roles_added, roles_removed)
		TrustFactory.dedupe_roles(player.trust.main_job, player.trust.sub_job)
	end)

	player.trust.sub_job:on_trust_roles_changed():addAction(function(trust, roles_added, roles_removed)
		TrustFactory.dedupe_roles(player.trust.main_job, player.trust.sub_job)
	end)

	default_trust_name = string.gsub(string.lower(player.main_job_name), "%s+", "")

	load_trust_modes(player.main_job_name_short)

	windower.trust.settings = {}
	windower.trust.settings.get_addon_settings = function()
		return addon_settings
	end
	windower.trust.settings.get_mode_settings = function()
		return trust_mode_settings
	end
	windower.trust.settings.get_job_settings = function(job_name_short)
		for job_settings in L{ main_trust_settings, sub_trust_settings }:it() do
			if job_settings.jobNameShort == job_name_short then
				return job_settings
			end
		end
		return nil
	end
	windower.trust.get_inventory = function()
		return player.party:get_player():get_inventory()
	end

	windower.trust.ui = {}
	windower.trust.ui.get_hud = function()
		return hud
	end

	windower.trust.ui.widgets = {}
	windower.trust.ui.get_widget = function(widget_name)
		return widgets:getWidget(widget_name)
	end

	windower.trust.ui.add_widget = function(widget, widget_name)
		widgets:addWidget(widget, widget_name)
	end

	windower.trust.ui.remove_widget = function(widget_name)
		widgets:removeWidget(widget_name)
	end

	load_ui()
	load_trust_commands(player.main_job_name_short, player.trust.main_job, player.sub_job_name_short, player.trust.sub_job, action_queue, player.party, main_trust_settings, sub_trust_settings)

	if state.AutoEnableMode.value == 'Auto' then
		addon_enabled:setValue(true)
	else
		addon_enabled:setValue(false)
	end

	register_chat_handlers()
	check_files()

	local end_time = os.clock()

	local load_time = math.floor((end_time - start_time) * 1000 + 0.5) / 1000

	addon_system_message("Trust is up to date ("..load_time.."s).")

	logger.notice('performance', 'load_user_files', 'end', load_time)
end

function load_trust_modes(job_name_short)
	local characterModes = require('settings/character_modes')
	characterModes.configure(addon_settings)
	trust_mode_settings = TrustModeSettings.new(job_name_short, windower.ffxi.get_player().name, state.TrustMode)
	trust_mode_settings:copySettings()

	local function update_for_new_modes(new_modes)
		new_modes = characterModes.overlay(new_modes, get_state)
		for state_name, state_var in pairs(state) do
			if class(state_var) == 'mode' and state_name ~= 'TrustMode'
					and new_modes[state_name:lower()] == nil then
				state_var:reset()
			end
		end
		for state_name, value in pairs(new_modes) do
			local state_var = get_state(state_name)
			if state_var then
				unregister_help_text(state_name, state_var)
				local legacy = rawget(state_var, 'legacy_values')
				if legacy and type(value) == 'string' and legacy[value:lower()] then value = legacy[value:lower()] end
				if S(state_var:options()):contains(value) then
					state_var:set(value)
				else
					addon_system_error(get_state_name(state_name)..' has no value '..value..'. To fix this error, choose a new value and save your profile.')
				end
				register_help_text(state_name, state_var)
			end
		end
	end

	state.TrustMode:on_state_change():addAction(function(_, new_value)
		logger.notice("TrustMode is now", new_value)
		local new_modes = trust_mode_settings:getSettings()[new_value]
		update_for_new_modes(new_modes)
	end)

	state.AutoUnloadOnDeathMode:on_state_change():addAction(function(_, new_value)
		if new_value == 'Off' then
			if addon_settings:getSettings().flags.show_death_warning then
				windower.add_to_chat(122, "---== WARNING ==---- Disabling unload on death may result in unexpected Trust behavior. It is not recommended that you use this setting while AFK.")
				addon_settings:getSettings().flags.show_death_warning = false
				addon_settings:saveSettings(true)
			end
		end
	end)

	trust_mode_settings:loadSettings()

	set_help_text_enabled(addon_settings:getSettings().help.mode_text_enabled)

	player.trust.trust_name = job_name_short
end

function load_trust_commands(job_name_short, main_job_trust, sub_job_name_short, sub_job_trust, action_queue, party, main_trust_settings, sub_trust_settings)
    require('cylibs/trust/stealth/party_stealth').attach(main_job_trust, action_queue, addon_enabled)
    -- Fork (Chain1): party skillchains (ported from Boom); //trust chain
    require('cylibs/trust/chain/party_chain').attach(main_job_trust, action_queue, addon_enabled)
	local common_commands = L{
		AssistCommands.new(main_job_trust, action_queue),
		require('cylibs/trust/commands/chain_commands').new(),
		AttackCommands.new(main_job_trust, main_trust_settings, action_queue),
		state.AutoBuffMode and BuffCommands.new(main_job_trust, main_trust_settings),
		state.AutoDebuffMode and DebuffCommands.new(main_job_trust, main_trust_settings),
		require('commands/DefaultsCommands').new(job_name_short, trust_mode_settings),
		FollowCommands.new(main_job_trust, action_queue),
		FlankCommands.new(),
		GeneralCommands.new(main_job_trust, action_queue, addon_enabled, trust_mode_settings, main_trust_settings, sub_trust_settings),
		state.AutoHealMode and HealCommands.new(main_job_trust:role_with_type("healer") and main_job_trust or sub_job_trust:role_with_type("healer") and sub_job_trust, main_trust_settings),
		state.AutoStatusRemovalMode and StatusRemovalCommands.new(main_job_trust, main_trust_settings),
		LoggingCommands.new(main_job_trust, action_queue),
		state.AutoMagicBurstMode and MagicBurstCommands.new(main_job_trust, main_trust_settings, action_queue),
		MenuCommands.new(main_job_trust, action_queue, hud),
		MountCommands.new(main_job_trust),
		state.AutoNukeMode and NukeCommands.new(main_job_trust, main_trust_settings, action_queue),
		PathCommands.new(main_job_trust, action_queue),
		ProfileCommands.new(main_trust_settings, sub_trust_settings, trust_mode_settings, weapon_skill_settings),
		PullCommands.new(main_job_trust, main_trust_settings, action_queue, main_job_trust:role_with_type("puller") or sub_job_trust:role_with_type("puller")),
		ScenarioCommands.new(main_job_trust, action_queue, party, addon_settings, main_trust_settings),
		SendAllCommands.new(main_job_trust, action_queue),
		SendCommands.new(main_job_trust, action_queue),
		SkillchainCommands.new(main_job_trust, weapon_skill_settings, action_queue),
		SoundCommands.new(hud.mediaPlayer),
		TargetCommands.new(main_trust_settings, state.MainTrustSettingsMode, party, action_queue, main_job_trust:role_with_type("puller") or sub_job_trust:role_with_type("puller")),
		WarpCommands.new(main_job_trust:role_with_type("follower").walk_action_queue),
	}:compact_map():extend(get_job_commands(job_name_short, main_job_trust, action_queue, main_trust_settings, weapon_skill_settings)):extend(get_job_commands(sub_job_name_short, sub_job_trust, action_queue, sub_trust_settings, weapon_skill_settings))

	hud:setCommands(common_commands)

	local add_command = function(command)
		shortcuts[command:get_command_name()] = command
	end

	for command in common_commands:it() do
		add_command(command)
	end

	local CommandWidget = require('ui/widgets/CommandWidget')

	command_widget = CommandWidget.new()
	command_widget:setPosition(16, windower.get_windower_settings().ui_y_res - 233)
	command_widget:setUserInteractionEnabled(true)
	command_widget:setAllowsMultipleSelection(false)
	command_widget:setVisible(false)

	local all_commands = L{}

	for command in common_commands:it() do
		for text in command:get_all_commands():it() do
			all_commands:append(text)
		end
	end

	for state_name, _ in pairs(state) do
		local state_var = get_state(state_name)
		if state_var then
			all_commands:append('// trust cycle '..state_name)
			for _,option in ipairs(require('cylibs/trust/commands/mode_aliases').options(state_var) or {}) do
				all_commands:append('// trust set '..state_name..' '..option)
			end
		end
	end

	for _,command in ipairs(require('cylibs/trust/commands/mode_aliases').commands(state,shortcuts)) do
		all_commands:append(command)
	end

	all_commands:sort()

	local ChatAutoCompleter = require('cylibs/ui/input/autocomplete/chat_auto_completer')
	local MultiPickerConfigItem = require('ui/settings/editors/config/MultiPickerConfigItem')

	command_widget:getDelegate():didHighlightItemAtIndexPath():addAction(function(indexPath)
        if not addon_settings:getSettings().autocomplete.visible then return end
		local term = command_widget:getDataSource():itemAtIndexPath(indexPath)
		if term and term:getText() then
			term = "// trust "..term:getText()

			local description

			local args = string.split(term, " ")
			if args[3] and args[4] and shortcuts[args[3]] and type(shortcuts[args[3]]) ~= 'function' then
				description = shortcuts[args[3]]:get_description(args[4], true)
			end
			if description == nil or description:empty() then
				description = term
			end

			if not hud.trustMenu:isVisible() then
				hud.infoBar:setTitle("Commands")
				hud.infoBar:setDescription(description or '')
				hud.infoBar:setVisible(description ~= nil)
				hud.infoBar:layoutIfNeeded()
			end
		end
	end)

    if chat_auto_completer then chat_auto_completer:destroy() end
    local function hideCommandSuggestions()
        if command_widget:isVisible() then
            command_widget:setVisible(false)
            command_widget:getDataSource():removeAllItems()
            if not hud.trustMenu:isVisible() then hud.infoBar:setVisible(false);hud.infoBar:layoutIfNeeded() end
        end
    end
    chat_auto_completer = ChatAutoCompleter.new(all_commands,function()
        return addon_settings:getSettings().autocomplete.visible~=false
    end)
    chat_auto_completer.disposeBag:add(addon_settings:onSettingsChanged():addAction(function()
        if addon_settings:getSettings().autocomplete.visible==false then hideCommandSuggestions() end
    end),addon_settings:onSettingsChanged())
	chat_auto_completer:onAutoCompleteListChange():addAction(function(_, terms)
        if addon_settings:getSettings().autocomplete.visible==false then
            hideCommandSuggestions();return
        end
        command_widget:getDataSource():removeAllItems()
		if terms:length() > 0 then
			command_widget:setVisible(true)
			command_widget:setContentOffset(0, 0)
			local configItem = MultiPickerConfigItem.new("Commands", L{}, terms:map(function(term) return term:gsub("^//%s*trust ", "") end), function(term)
				return term
			end)
			command_widget:setConfigItems(L{ configItem })

			if not hud.trustMenu:isVisible() then
				hud.infoBar:setTitle("Commands")
				hud.infoBar:setDescription('Press Ctrl + Up to focus on the command list.')
				hud.infoBar:setVisible(true)
				hud.infoBar:layoutIfNeeded()
			end
		else
			if command_widget:isVisible() then
				command_widget:setVisible(false)
				command_widget:setContentOffset(0, 0)
				if not hud.trustMenu:isVisible() then
					hud.infoBar:setVisible(false)
					hud.infoBar:layoutIfNeeded()
				end
			end
		end
	end)
end

function get_job_commands(job_name_short, trust, action_queue, main_trust_settings, weapon_skill_settings)
	local root_paths = L{windower.windower_path..'addons/libs/', windower.addon_path}
	for root_path in root_paths:it() do
		local file_prefix = root_path..'cylibs/trust/commands/'..job_name_short
		if windower.file_exists(file_prefix..'_'..windower.ffxi.get_player().name..'.lua') then
			local TrustCommands = require('cylibs/trust/commands/'..job_name_short..'_'..windower.ffxi.get_player().name)
			return L{ TrustCommands.new(trust, action_queue, main_trust_settings, weapon_skill_settings) }
		elseif windower.file_exists(file_prefix..'.lua') then
			local TrustCommands = require('cylibs/trust/commands/'..job_name_short)
			return L{ TrustCommands.new(trust, action_queue, main_trust_settings, weapon_skill_settings) }
		end
	end
	return L{}
end

function load_ui()
	local FFXISoundTheme = require('sounds/FFXISoundTheme')
	local MediaPlayer = require('cylibs/sounds/media_player')

	local mediaPlayer = MediaPlayer.new(windower.addon_path..'sounds')
	mediaPlayer:setEnabled(not ((require('settings/shared_preferences').shared():read() or {}).Sounds or {disabled=true}).disabled)

	local soundTheme = FFXISoundTheme.default()

	local TrustWidgets = require('ui/TrustWidgets')

	widgets = TrustWidgets.new(action_queue, addon_enabled, player.trust.main_job, mediaPlayer, soundTheme)
	widgets:setNeedsLayout()
	widgets:layoutIfNeeded()
	widgets:setUserInteractionEnabled(true)

	hud = TrustHud.new(player, action_queue, addon_settings, trust_mode_settings, addon_enabled, 500, 500, mediaPlayer, soundTheme)
    if controller_menu then controller_menu:close() end
    controller_menu=require('cylibs/ui/input/controller_menu').new({
        clock=require('socket').gettime,open=io.open,remove=os.remove,
        path=function(id) return windower.addon_path..'data/controller-menu-'..tostring(windower.ffxi.get_info().server)..'-'..id..'.txt' end,
        keyName=function(key) return require('cylibs/ui/input/keyboard').input():getKey(key,0) end,
        trace=function(...)
            local menu_trace=require('cylibs/ui/diagnostics/menu_trace')
            if menu_trace.enabled then menu_trace.event('ctl',...) end
        end,
        context=function()
            local character=windower.ffxi.get_player()
            local menu=hud and hud.trustMenu
            local focus=require('cylibs/ui/focus/focus_manager').shared():getFocusable()
            local info=windower.ffxi.get_info()
            local mode='closed'
            if menu and menu:isVisible() then
                mode='navigation'
                if not windower.has_focus() or info.chat_open or not info.logged_in or not character
                        or character.status==4 or not focus or focus.destroyed then mode='paused'
                elseif focus.acceptsTextInput and focus:acceptsTextInput() then mode='text' end
            end
            return menu,focus,mode,character and character.id
        end})
    windower.trust.controller_menu=controller_menu
    -- Fork (Queue3, A 2026-12-12): every character sends its Queue lines to the other
    -- Trust clients; the one the others assist shows them in its Queue window.
    if queue_share then queue_share:close() end
    if queue_share_event then windower.unregister_event(queue_share_event) end
    local QueueViewModel=require('cylibs/actions/queue_view_model')
    local function ipc_mode() return state and state.IpcMode and state.IpcMode.value or 'All' end
    queue_share=require('cylibs/trust/queue_share').new({
        send=function(text) windower.send_ipc_message(text) end,
        name=function() local p=windower.ffxi.get_player(); return p and p.name end,
        assist=function()
            local target=player and player.party and player.party:get_assist_target()
            return target and target:get_name()
        end,
        lines=function() return QueueViewModel.lines(QueueViewModel.snapshot(action_queue)) end,
        clock=require('socket').gettime,
        can_send=function() local m=ipc_mode(); return m=='All' or m=='Send' end,
        can_receive=function() local m=ipc_mode(); return m=='All' or m=='Receive' end})
    queue_share_event=windower.register_event('ipc message',function(message) queue_share:receive(message) end)
    -- Fork (Queue5): //trust queue debug records this character's and its pet's action packets.
    if action_trace_event then windower.unregister_event(action_trace_event) end
    action_trace_event=windower.register_event('action',function(act)
        local trace=require('cylibs/actions/action_trace')
        if not trace.enabled then return end
        local p=windower.ffxi.get_player();local pet=windower.ffxi.get_mob_by_target('pet')
        trace.record(act,p and p.id,pet and pet.id)
    end)
    windower.trust.queue_share=queue_share
    -- xivcrossbar Trust toggle slots read this character's control state.
    if control_publish then control_publish:close() end
    control_publish=require('cylibs/trust/control_publish').new({
        queue=action_queue,open=io.open,remove=os.remove,clock=require('socket').gettime,time=os.time,
        id=function() local p=windower.ffxi.get_player(); return p and p.id end,
        path=function(id) return windower.addon_path..'data/control-state-'..tostring(windower.ffxi.get_info().server)..'-'..id..'.txt' end})
    if movement_receiver then movement_receiver:close() end
    if movement_keyboard then windower.unregister_event(movement_keyboard) end
    windower.create_dir(windower.addon_path..'data/movement')
    movement_receiver=require('cylibs/ui/input/movement_receiver').new({
        settings=function() return addon_settings:getSettings().movement end,
        autorun_state=function() return require('cylibs/movement/autorun').read() end,
        autorun_vector=function() return require('cylibs/movement/autorun').vector() end,
        focused=windower.has_focus,clock=require('socket').gettime,timestamp=os.time,
        open=io.open,remove=os.remove,
        name=function()
            local info=windower.ffxi.get_info()
            local character=windower.ffxi.get_player()
            return info and info.logged_in and character and character.name or nil
        end,
        path=function(name)return windower.addon_path..'data/movement/'..name..'.lease' end,
        blocked=function(local_only)
            if not windower.has_focus() then return 'unfocused' end
            if action_queue.parked then return 'Parked - use Pause or Act first' end
            local info=windower.ffxi.get_info()
            if not info or not info.logged_in then return 'logged out' end
            if info.chat_open then return 'chat input' end
            local character=windower.ffxi.get_player()
            if not character then return 'no character' end
            if info.menu_open and not require('cylibs/movement/recovery').battle_menu(character) then return 'game menu' end
            if character.status==4 then return 'event/cutscene' end
            if hud.trustMenu:isVisible() then return 'Trust menu' end
        end,
        perform=function(local_only, leader)
            local movement=addon_settings:getSettings().movement
            if action_queue.parked then return false,'Parked - use Pause or Act first' end
            shortcuts.follow.pending_follow=nil
            local kept=require('cylibs/movement/takeover').apply(player.trust.main_job,action_queue,addon_enabled,movement.stop_on_movement,false,movement.keep_autorun==true)
            movement_receiver.takeover_note=kept and 'autorun kept' or nil
            if local_only or movement.enabled==false then return true end
            if state.IpcMode.value~='All' and state.IpcMode.value~='Send' then return false,'Local takeover complete; IPC sending unavailable' end
            local quiet=movement.feedback~=true
            return require('cylibs/util/command_feedback').run(quiet,function()
                local flags=(movement.start_others and '1' or '0')..' '..(movement.assist_others==true and '1' or '0')..' '..(quiet and '1' or '0')
                local issuer=windower.ffxi.get_player().name
                for _,name in ipairs(shortcuts.follow:get_receipt_recipients()) do
                    IpcRelay.shared():send_message(require('cylibs/messages/command_message').new('trust movementhandoff '..issuer..' '..flags,name))
                end
                if not quiet then addon_system_message('Movement follow requested.') end
                return true
            end)
        end,
    })
    windower.trust.movement=movement_receiver
    movement_keyboard=windower.register_event('keyboard',function(...)return movement_receiver:key(...)end)
    movement_receiver:tick(true)
    -- A: optional Autorun on/off notices; see cylibs/movement/autorun.lua.
    local autorun=require('cylibs/movement/autorun')
    autorun_monitor=autorun.monitor({
        clock=require('socket').gettime,
        enabled=function() return addon_settings:getSettings().movement.autorun_messages==true end,
        read=autorun.read,
        owned=function()
            local trust=player and player.trust and player.trust.main_job
            return trust~=nil and require('cylibs/movement/takeover').owned(trust,action_queue)
        end,
        notify=function(on) addon_system_message(on and 'Autorun on.' or 'Autorun off.') end,
        unavailable=function() addon_system_message('Autorun state is not available from Windower.') end,
    })

    -- A: one idle-autohide controller for every Trust widget (off by default).
    -- Only player activity restarts its timer; Trust's own follow/path movement
    -- is excluded so background automation cannot keep widgets on screen.
    if widget_autohide then widget_autohide:close() end
    if widget_autohide_events then
        for _,event in pairs(widget_autohide_events) do windower.unregister_event(event) end
    end
    widget_autohide=require('ui/WidgetAutohide').new({
        settings=function() return addon_settings:getSettings().widgets end,
        save=function() return addon_settings:saveSettings(true) end,
        clock=require('socket').gettime,
        focused=windower.has_focus,
        -- Show When Engaged: this character is fighting (status 1 = engaged).
        engaged=function()
            local me=windower.ffxi.get_player()
            return me~=nil and me.status==1
        end,
        apply=function(visible) if widgets then widgets:setAutohidden(not visible) end end,
        position=function()
            local me=windower.ffxi.get_mob_by_target('me')
            return me and {x=me.x,y=me.y} or nil
        end,
        automated=function()
            local ok,result=pcall(function()
                local takeover=require('cylibs/movement/takeover')
                if takeover.is_movement(action_queue.current_action) then return true end
                local follower=player.trust and player.trust.main_job and player.trust.main_job:role_with_type('follower')
                return follower~=nil and follower.walk_action_queue~=nil
                    and takeover.is_movement(follower.walk_action_queue.current_action)
            end)
            -- When in doubt, do not treat movement as player input.
            return (not ok) or result
        end,
        suspended=function()
            if hud and hud.trustMenu and hud.trustMenu:isVisible() then return 'Trust menu' end
            if hud and hud.viewStack and hud.viewStack.currentView then return 'Trust view' end
            return widgets and widgets:getInteractionReason() or nil
        end,
    })
    windower.trust.autohide=widget_autohide
    -- These handlers only observe: they return nothing, so no input is blocked.
    widget_autohide_events={
        keyboard=windower.register_event('keyboard',function() widget_autohide:touch('keyboard',true) end),
        mouse=windower.register_event('mouse',function() widget_autohide:touch('mouse',true) end),
    }

	hud:addSubview(widgets)

	hud:setNeedsLayout()
	hud:layoutIfNeeded()
end

function trust_for_job_short(job_name_short, settings, trust_settings, addon_settings, action_queue, player, alliance, party)
	local trust
	if job_name_short == 'WHM' then
		WhiteMageTrust = require('cylibs/trust/data/WHM')
		trust = WhiteMageTrust.new(settings.WHM, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'RDM' then
		RedMageTrust = require('cylibs/trust/data/RDM')
		trust = RedMageTrust.new(settings.RDM, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'COR' then
		CorsairTrust = require('cylibs/trust/data/COR')
		trust = CorsairTrust.new(settings.COR, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'GEO' then
		GeomancerTrust = require('cylibs/trust/data/GEO')
		trust = GeomancerTrust.new(settings.GEO, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'SMN' then
		SummonerTrust = require('cylibs/trust/data/SMN')
		trust = SummonerTrust.new(settings.SMN, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'SCH' then
		ScholarTrust = require('cylibs/trust/data/SCH')
		trust = ScholarTrust.new(settings.SCH, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'DRK' then
		DarkKnightTrust = require('cylibs/trust/data/DRK')
		trust = DarkKnightTrust.new(settings.DRK, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'PUP' then
		PuppetmasterTrust = require('cylibs/trust/data/PUP')
		trust = PuppetmasterTrust.new(settings.PUP, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'NIN' then
		NinjaTrust = require('cylibs/trust/data/NIN')
		trust = NinjaTrust.new(settings.NIN, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'WAR' then
		WarriorTrust = require('cylibs/trust/data/WAR')
		trust = WarriorTrust.new(settings.WAR, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'RUN' then
		RuneFencerTrust = require('cylibs/trust/data/RUN')
		trust = RuneFencerTrust.new(settings.RUN, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'BLM' then
		BlackMageTrust = require('cylibs/trust/data/BLM')
		trust = BlackMageTrust.new(settings.BLM, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'PLD' then
		PaladinTrust = require('cylibs/trust/data/PLD')
		trust = PaladinTrust.new(settings.PLD, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'BRD' then
		BardTrust = require('cylibs/trust/data/BRD')
		trust = BardTrust.new(settings.BRD, action_queue, settings.battle, trust_settings, addon_settings)
	elseif job_name_short == 'MNK' then
		MonkTrust = require('cylibs/trust/data/MNK')
		trust = MonkTrust.new(settings.MNK, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'BLU' then
		BlueMageTrust = require('cylibs/trust/data/BLU')
		trust = BlueMageTrust.new(settings.BLU, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'DNC' then
		DancerTrust = require('cylibs/trust/data/DNC')
		trust = DancerTrust.new(settings.DNC, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'SAM' then
		SamuraiTrust = require('cylibs/trust/data/SAM')
		trust = SamuraiTrust.new(settings.SAM, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'DRG' then
		DragoonTrust = require('cylibs/trust/data/DRG')
		trust = DragoonTrust.new(settings.DRG, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'RNG' then
		RangerTrust = require('cylibs/trust/data/RNG')
		trust = RangerTrust.new(settings.RNG, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'THF' then
		ThiefTrust = require('cylibs/trust/data/THF')
		trust = ThiefTrust.new(settings.THF, action_queue, settings.battle, trust_settings)
	elseif job_name_short == 'BST' then
		BeastmasterTrust = require('cylibs/trust/data/BST')
		trust = BeastmasterTrust.new(settings.BST, action_queue, settings.battle, trust_settings)
	else
		NoneTrust = require('cylibs/trust/data/NON')
		trust = NoneTrust.new(action_queue)
	end

	trust:set_player(player)
	trust:set_alliance(alliance)
	trust:set_party(party)

	return trust
end

function check_version()
	local UrlRequest = require('cylibs/util/network/url_request')

	local manifest_url = addon_settings:getSettings().updater.manifest_url or 'https://raw.githubusercontent.com/cyritegamestudios/trust/main/manifest.json'
	local request = UrlRequest.new('GET', manifest_url, {})

	local fetch = request:get()
	local success, response, code, body, status = coroutine.resume(fetch)
	if success then
		local version = body.version
		if version and version ~= _addon.version then
			return version
		end
	end
	return nil
end

function check_files()
	if addon_settings:getSettings().flags.check_files then
		if windower.file_exists(windower.windower_path..'/addons/libs/cylibs/Cylibs-Include.lua') then
			error('Please remove the', windower.windower_path..'addons/libs/cylibs/', 'folder and reload Trust.')
		end
	end
end

function register_chat_handlers()
	local ChatInput = require('cylibs/ui/input/chat_input')
	chat_input = ChatInput.new(main_trust_settings, state.MainTrustSettingsMode)
	-- Fork (Manual1): the player's own actions go first.
	require('cylibs/trust/manual_input').attach(action_queue)
	-- Fork (EngageWith1): engage together with Trust's next action on a claimed monster.
	action_queue.before_perform = require('cylibs/trust/engage_with_action').before_perform
end

-- Helpers

-- Retain the helper signature while sharing labeled fragment formatting.
function addon_message(color,str)
    require('cylibs/ui/chat/command_message').show(str, false, color)
end

function addon_system_message(str)
	require('cylibs/ui/chat/command_message').show(str, false, 122)
end

function addon_system_error(str)
	require('cylibs/ui/chat/command_message').show(str, true)
end

-- Handlers

function handle_pause(cancel_follow)
    local trust = player and player.trust and player.trust.main_job
    require('cylibs/trust/control_state').set(action_queue, addon_enabled, trust, 'Paused', cancel_follow)
    require('cylibs/movement/recovery').reset()
end

-- Internal lifecycle/death/timeout guards remain local pauses. The public Stop
-- command is a separate coordinated retreat, never called by lifecycle events.
function handle_stop(cancel_follow)
    if action_queue.control_state == 'Retreat' then return end
    handle_pause(cancel_follow)
end

function handle_tic(old_time, new_time)
	if should_check_version then
		if os.time() - addon_load_time > 5 then
			should_check_version = false
			local new_version = check_version()
			if new_version then
				addon_system_message("A newer version of Trust is available! Use the installer to update to v"..new_version..".")
			end
		end
	end

	player.alliance:tic(old_time, new_time)

	if not player.trust.main_job or not windower.ffxi.get_player() or not addon_enabled:getValue() or not player or not player.trust then return end

	action_queue:set_enabled(addon_enabled:getValue())
	-- Act: notice a fight ending even when nothing is pushed, and clear its leftovers.
	require('cylibs/trust/act_gate').open(action_queue, player.party)

	player.trust.main_job:tic(old_time, new_time)
	player.trust.sub_job:tic(old_time, new_time)

	if _addon.timeout and os.time() > _addon.start_time + _addon.timeout * 60 then
		handle_stop()
	end
end

function handle_status_change(new_status_id, old_status_id)
	player.status = res.statuses[new_status_id].english

	if player.status == 'Dead' then
		if state.AutoUnloadOnDeathMode.value == 'Disable' then
			handle_stop()
		elseif state.AutoUnloadOnDeathMode.value == 'Auto' then
			handle_unload()
		end
	elseif player.status == 'Event' then
		-- A: this also runs once during startup, before the job trusts exist
		-- (player.trust.main_job is built later in loaded()), so loading Trust
		-- while a character is in a cutscene used to fail here. Clear whatever
		-- queues exist; the follower's queue starts empty when it is created.
		local queues = { action_queue }
		local main_job = player.trust and player.trust.main_job
		local follower = main_job and main_job:role_with_type("follower")
		if follower then queues[#queues + 1] = follower.walk_action_queue end
		for _, queue in ipairs(queues) do
			queue:clear()
		end
	end
end

function handle_unload()
    require('cylibs/movement/recovery').close()
	windower.chat.input('// lua unload trust')
end

function handle_job_change(_, _, _, _)
	handle_stop()
	unloaded()
	handle_unload()
end

function handle_zone_change(_, _)
	action_queue:clear()
	if state.AutoDisableMode.value ~= 'Off' then
		handle_stop()
	end
end

-- Setup

local function addon_command(cmd, ...)
    -- Internal direct input never traverses tactical command/autosave dispatch.
    if cmd=='__controller' then
        if widget_autohide then widget_autohide:touch('controller') end
        if controller_menu then controller_menu:accept(...) end
        return
    end
    -- Only the command category is normalized. Names of players, profiles,
    -- paths, items and forwarded commands in ... must retain their casing.
    local cmd = type(cmd) == 'string' and cmd:lower() or 'help'

    local arguments={...}
    local alias,aliasError=require('cylibs/trust/commands/mode_aliases').resolve(cmd,arguments,shortcuts,state)
    if aliasError then addon_system_error(aliasError);return end
    if alias then cmd,arguments=alias.command,alias.arguments end
	
    local menuVisible=hud.trustMenu:isVisible()
    local menuEffect
    if menuVisible then
        menuEffect=require('cylibs/ui/menu/menu_command_policy').effect(cmd,arguments)
        if menuEffect=='blocked' then
            addon_system_error('Close the menu before changing profiles, reloading, or editing settings with this command. Use //trust menu close.')
            return
        end
        if menuEffect=='commit' and not hud.trustMenu:commitCurrentEditor('command:'..cmd) then return end
    end

    local commandSettings=require('cylibs/trust/commands/command_settings')
    local pending=commandSettings.capture(cmd, {main=main_trust_settings, sub=sub_trust_settings,
        weapons=weapon_skill_settings, addon=addon_settings}, state, trust_mode_settings, arguments)
    local handled, success
    if shortcuts[cmd] then
        handled, success=shortcuts[cmd]:handle_command(unpack(arguments))
	elseif shortcuts['default']:is_valid_command(cmd, ...) then
		handled, success=shortcuts['default']:handle_command(cmd, unpack(arguments))
	else
		error("Unknown command %s":format(cmd))
    end
    commandSettings.finish(pending, success, state)
    if menuEffect=='commit' then hud.trustMenu:refreshAfterCommand() end
end

function load_chunk_event()
	load_user_files(windower.ffxi.get_player().main_job_id, windower.ffxi.get_player().sub_job_id or 0)

	trust_remote_commands = TrustRemoteCommands.new()

	local CommandMessage = require('cylibs/messages/command_message')
	IpcRelay.shared():on_message_received():addAction(function(ipc_message)
		if ipc_message.__class == CommandMessage.__class then
			local target_name = ipc_message:get_target_name()
			if target_name == 'all' or target_name == windower.ffxi.get_player().name then
				windower.send_command(ipc_message:get_windower_command())
			end
		end
	end)
end

function unload_chunk_event()
	for key in L{'up','down','left','right','enter','numpadenter', addon_settings:getSettings().menu_key}:extend(L{'a','w','s','d','f','e','h','i','k','l'}):it() do
		windower.send_command('unbind %s':format(key))
	end
	IpcRelay.shared():destroy()
end

function unloaded()
    local manual = package.loaded['cylibs/trust/manual_input']
    if manual then manual.detach() end
    local stealth = package.loaded['cylibs/trust/stealth/party_stealth']
    if stealth then stealth.detach() end
    if chat_auto_completer then chat_auto_completer:destroy();chat_auto_completer=nil end
    local recovery=package.loaded['cylibs/movement/recovery']
    if recovery then recovery.close() end
    if movement_keyboard then windower.unregister_event(movement_keyboard);movement_keyboard=nil end
    if movement_receiver then movement_receiver:close();movement_receiver=nil end
    autorun_monitor=nil
    windower.trust.movement=nil
    if widget_autohide_events then
        for _,event in pairs(widget_autohide_events) do windower.unregister_event(event) end
        widget_autohide_events=nil
    end
    if widget_autohide then widget_autohide:close();widget_autohide=nil end
    windower.trust.autohide=nil
    if controller_menu then controller_menu:close();controller_menu=nil end
    windower.trust.controller_menu=nil
    if control_publish then control_publish:close();control_publish=nil end
    if queue_share then queue_share:close();queue_share=nil end
    if queue_share_event then windower.unregister_event(queue_share_event);queue_share_event=nil end
    if action_trace_event then windower.unregister_event(action_trace_event);action_trace_event=nil end
    windower.trust.queue_share=nil
    if user_events then
        for _,event in pairs(user_events) do
            windower.unregister_event(event)
        end
        user_events = nil
    end
	if player.trust then
		if player.trust.main_job then
			player.trust.main_job:destroy()
		end
		if player.trust.sub_job then
			player.trust.sub_job:destroy()
		end
	end
	player.trust = nil
	unload_chunk_event()
end

function loaded()
	addon_system_message("Loading Trust...")

	if windower.ffxi.get_player() == nil or windower.ffxi.get_mob_by_id(windower.ffxi.get_player().id) == nil then
		addon_system_error("Player not loaded, retrying in 5 seconds...")
		coroutine.schedule(function()
			loaded()
		end, 5)
		return
	end

	addon_load_time = os.time()

	-- Fork (Quiet1, A 2026-12-13): no upstream version check after load. It asked
	-- Cyrite's manifest (not this fork) and its installer would overwrite fork files.
	should_check_version = false

	-- Fork (Quiet1): Trust opens no web pages (wiki, Discord, donate, help buttons,
	-- //trust wiki). Each addon has its own Lua state, so this touches only Trust.
	windower.open_url = function()
		addon_system_message('Trust no longer opens web pages.')
	end

	player = {}
	shortcuts = {}

	require('lists')

	local temp_dirs = L{
		windower.addon_path..'data',
		windower.trust.get_temp_dir(),
		windower.trust.get_temp_dir(windower.ffxi.get_player().name),
	}
	for dir in temp_dirs:it() do
		if not windower.dir_exists(dir) then
			windower.create_dir(dir)
		end
	end

	local res = require('resources')

	local finalize_init = function()
		if not user_events then
			load_chunk_event()
			user_events = {}
			user_events.tic = windower.register_event('time change', handle_tic)
			user_events.status = windower.register_event('status change', handle_status_change)
			user_events.job_change = windower.register_event('job change', handle_job_change)
			user_events.zone_change = windower.register_event('zone change', handle_zone_change)
		end
		coroutine.schedule(function()
			windower.send_command('bind %s trust menu':format(addon_settings:getSettings().menu_key))
		end, 0.2)
	end

	local Loading = require('loading/Trust-Init-Include')

	local ActionQueue = require('cylibs/actions/action_queue')

	init_action_queue = ActionQueue.new()

	local import_paths = L{
		'includes/Windower-Include',
		'commands/Trust-Commands-Include',
		'Trust-Include',
		'includes/Trust-Cylibs-Include',
		'includes/Trust-Cylibs-Actions-Include',
		'includes/Trust-Cylibs-Conditions-Include',
		'includes/Trust-Cylibs-Settings-Include',
		'includes/Trust-Cylibs-Roles-Include',
		'includes/Trust-Cylibs-Util-Include',
	}

	local actions = L{
		Loading.LoadDependenciesAction.new(import_paths),
		Loading.LoadSettingsAction.new(settings, res.jobs[windower.ffxi.get_player().main_job_id].ens, res.jobs[windower.ffxi.get_player().sub_job_id or 0].ens),
		Loading.Loadi18nAction.new(),
		Loading.LoadGlobalsAction.new(),
		Loading.LoadLoggerAction.new(),
		Loading.LoadThemeAction.new(),
	}

	local num_complete = 0
	init_action_queue:on_action_end():addAction(function(action, success)
		num_complete = num_complete + 1
		if num_complete == actions:length() then
			finalize_init()
		end
	end)

	for action in actions:it() do
		init_action_queue:push_action(action)
	end
end

windower.register_event('addon command', addon_command)
windower.register_event('prerender', function()
    local menu_trace = require('cylibs/ui/diagnostics/menu_trace')
    if menu_trace.enabled then
        menu_trace.frame()
        local menu = hud and hud.trustMenu
        local focus = require('cylibs/ui/focus/focus_manager').shared():getFocusable()
        menu_trace.context(menu and menu:isVisible() and 'menu' or 'closed',
            focus and menu_trace.id(focus, 'view').id or 'none', controller_menu and controller_menu.mode or '-')
    end
    if controller_menu then controller_menu:tick() end
    if control_publish then control_publish:tick() end
    if queue_share then queue_share:tick() end
    if movement_receiver then movement_receiver:tick() end
    -- Fork (Move5): combat positioning comes back after the stick (engaged, standing still).
    if action_queue then
        require('cylibs/movement/resume_positioning').tick(action_queue,{
            enabled=function() return require('cylibs/movement/movement_settings').resume_positioning() end,
            engaged=function() local p=windower.ffxi.get_player(); return p and p.status==1 end,
            position=function() local m=windower.ffxi.get_mob_by_target('me'); return m and {m.x,m.y} end,
            clock=os.clock})
    end
    if widget_autohide then widget_autohide:tick() end
    if autorun_monitor then autorun_monitor:update() end
    local shared=require('settings/shared_preferences').poll()
    if shared and hud and hud.mediaPlayer then hud.mediaPlayer:setEnabled(not shared.Sounds.disabled)end
end)
windower.register_event('gain focus',function()
    -- Switching to this client wakes its widgets.
    if widget_autohide then widget_autohide:touch('focus') end
    if movement_receiver then movement_receiver.down=false;movement_receiver:tick(true) end
end)
windower.register_event('lose focus',function()
    if movement_receiver then movement_receiver.down=false;movement_receiver:tick(true) end
end)
windower.register_event('load', loaded)
windower.register_event('unload', unloaded)
windower.register_event('logout', function() windower.send_command('lua unload trust') end)
