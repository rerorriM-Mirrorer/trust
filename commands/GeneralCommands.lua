local CommandMessage = require('cylibs/messages/command_message')
local party_util = require('cylibs/util/party_util')
local Control = require('cylibs/trust/control_state')

local TrustCommands = require('cylibs/trust/commands/trust_commands')
local GeneralTrustCommands = setmetatable({}, {__index = TrustCommands })
GeneralTrustCommands.__index = GeneralTrustCommands
GeneralTrustCommands.__class = "GeneralTrustCommands"

function GeneralTrustCommands.new(trust, action_queue, addon_enabled, trust_mode_settings, main_trust_settings, sub_trust_settings)
    local self = setmetatable(TrustCommands.new(), GeneralTrustCommands)

    self.trust = trust
    self.action_queue = action_queue
    self.addon_enabled = addon_enabled
    self.trust_mode_settings = trust_mode_settings
    self.main_trust_settings = main_trust_settings
    self.sub_trust_settings = sub_trust_settings
    self.hud = hud

    -- General
    self:add_command('version', self.handle_version, 'Trust version')
    self:add_command('help', self.handle_help, 'Learn more on the wiki')
    self:add_command('commands', self.handle_command_list, 'See all Trust commands')
    self:add_command('aggro', self.handle_aggro_status, 'Show defensive targeting diagnostics: //trust aggro')
    self:add_command('debug', self.handle_debug, 'Show debug info')
    self:add_command('timeout', self.handle_timeout, 'Unload Trust after a specified number of minutes, // trust timeout num_minutes or // trust timeout clear')
    self:add_command('item', self.handle_use_item, 'Use an item by name, // trust item item_name')

    self:add_command('sneak', self.handle_stealth, 'Prepare party Sneak: //trust sneak')
    self:add_command('invisible', self.handle_stealth, 'Prepare party Invisible: //trust invisible')
    self:add_command('stealth', self.handle_stealth, 'Prepare both: //trust stealth [status|cancel]')

    self:add_command('movementhandoff', self.handle_movement_handoff, 'Internal movement request')
    -- State
    self:add_command('start', self.handle_start, 'Start Trust')
    self:add_command('act', self.handle_act, 'Act: run Trust, but queue actions only once a fight starts: //trust act')
    self:add_command('ready', self.handle_ready, 'Assist and follow me; Act on other party clients: //trust ready')
    self:add_command('standdown', self.handle_standdown, 'Pause everyone and follow me with configured Fan Out: //trust standdown')
    self:add_command('partyrequest', self.handle_party_request, 'Internal coordinated party request')
    self:add_command('handoff', self.handle_handoff, 'Follow and assist a party member, then start: //trust handoff <name>')
    self:add_command('startall', self.handle_start_all, 'Start Trust on all characters, or only party members with // trust startall party')
    self:add_command('actall', self.handle_act_all, 'Assist me and Act on every party client, me included: //trust actall')
    self:add_command('stop', self.handle_stop, 'Park party movement and actions; disengage')
    self:add_command('pause', self.handle_pause, 'Pause job actions; keep following and configured Fan Out')
    self:add_command('stopall', self.handle_stop_all, 'Park party (alias for stop): //trust stopall [party]')
    self:add_command('pauseall', self.handle_pause_all, 'Pause all Trust clients, or only party members with //trust pauseall party')
    self:add_command('toggle', self.handle_toggle, 'Toggle local Act and Pause')
    self:add_command('reload', self.handle_reload, 'Reload job settings files')
    self:add_command('status', self.handle_status, 'View Trust status')
    self:add_command('autosuggest', self.handle_autosuggest, 'Toggle command suggestions: //trust autosuggest [on|off]')
    self:add_command('movement', self.handle_movement, 'Movement receiver status, or the positioning check interval: //trust movement [status|check <seconds>]')
    self:add_command('keepautorun', self.handle_keep_autorun, 'Keep native autorun when stick movement takes over: //trust keepautorun [on|off]')
    self:add_command('fan', self.handle_fan, 'Toggle Fan Out, or set it explicitly: //trust fan [on|off]')
    self:add_command('fanall', self.handle_fan_all, 'Set Fan Out on all receiving clients: //trust fanall [on|off]')
    self:add_command('combat', self.handle_combat, 'Show or set combat positioning: //trust combat [auto|mirror|off]')
    self:add_command('widget', self.handle_widget, 'Widgets: // trust widget [full|compact|toggle] [all|trust|party|target] | left|right | look [stop|pause|act|start|off] [acting] | fade <ms> | song <x> <y>')
    self:add_command('queue', self.handle_queue, 'Queue window: what Trust is doing, next and why it waits: //trust queue [on|off|status|next <n>]')
    self:add_command('autohide', self.handle_autohide, 'Hide all widgets when idle: // trust autohide [on|off|engaged|seconds]')
    self:add_command('engagewith', self.handle_engagewith, 'Engage together with the next action: // trust engagewith [on|off|status]')
    self:add_command('manual', self.handle_manual, 'Your own actions go first: // trust manual [on|off|hold seconds|status]')
    self:add_command('menuperf', self.handle_menuperf, 'Measure CPU time opening Trust menu: // trust menuperf [on|off]')

    -- Modes
    self:add_command('set', self.handle_set_mode, 'Set a mode to a given value, // trust set mode_name mode_value')
    self:add_command('cycle', self.handle_cycle_mode, 'Cycle the value of a mode, // trust cycle mode_name')
    self:add_command('load', self.handle_load_set, 'Load a mode set, // trust load mode_set_name')
    self:add_command('save', self.handle_save_set, 'Save changes to the current mode set or new set, // trust save mode_set_name (optional)')

    return self
end

function GeneralTrustCommands:handle_stealth(command, option, ...)
    if select('#', ...) > 0 or (option and (command ~= 'stealth' or (option ~= 'status' and option ~= 'cancel'))) then
        return false, 'Usage: //trust sneak | //trust invisible | //trust stealth [status|cancel]'
    end
    self.party_stealth = require('cylibs/trust/stealth/party_stealth').current()
    if not self.party_stealth then return false, 'Stealth is not initialized' end
    if option == 'status' then return true, 'Stealth: '..self.party_stealth:status() end
    if option == 'cancel' then self.party_stealth:cancel(); return true end
    return self.party_stealth:start(command)
end

function GeneralTrustCommands:handle_movement_handoff(_,name,act,assist,quiet,...)
    if select('#',...)>0 or type(name)~='string' or not name:match('^%a+$')
        or not ({['0']=true,['1']=true})[act] or not ({['0']=true,['1']=true})[assist]
        or not ({['0']=true,['1']=true})[quiet] then return false,'Invalid movement request' end
    if self.action_queue.parked then return true end -- discard; never replay or Act
    return require('cylibs/util/command_feedback').run(quiet=='1',function()
        local ok,message=shortcuts.follow:handle_follow_party_member(name)
        if ok==false then return false,message end
        if assist=='1' then
            ok,message=shortcuts.assist:handle_assist_player(name)
            if ok==false then return false,message end
        end
        if act=='1' and not self.addon_enabled:getValue() then self:handle_start() end
        return true
    end)
end

function GeneralTrustCommands:apply_park()
    shortcuts.follow.pending_follow=nil
    require('cylibs/movement/takeover').apply(self.trust,self.action_queue,self.addon_enabled,true,true)
    local character=windower.ffxi.get_player()
    if character.status==1 then windower.send_command('input /attack off') end
    local pet=windower.ffxi.get_mob_by_target('pet')
    if pet and (character.main_job_id==15 or character.sub_job_id==15) then
        windower.send_command('input /pet "Retreat" <me>')
    elseif pet and (character.main_job_id==9 or character.sub_job_id==9) then
        windower.send_command('input /pet "Heel" <me>')
    end
    return true
end

function GeneralTrustCommands:handle_autosuggest(_, value, ...)
    if select('#', ...) > 0 or (value ~= nil and
            (type(value) ~= 'string' or not ({on=true,off=true})[value:lower()])) then
        return false, 'Usage: //trust autosuggest [on|off]'
    end
    local settings = addon_settings:getSettings().autocomplete
    local enabled
    if value == nil then enabled = settings.visible == false
    else enabled = value:lower() == 'on' end
    if settings.visible ~= enabled then
        settings.visible = enabled
        local success, message = addon_settings:saveSettings(true)
        if success == false then return false, message or 'Unable to save Autosuggest settings.' end
    end
    require('chat')
    local label = enabled and 'ON' or 'OFF'
    windower.add_to_chat(0, ('[Trust] '):color(200)..('Autosuggest '):color(167)
        ..label:color(enabled and 158 or 167))
    return true
end

-- Fork (Move2, A 2026-12-11): the Movement menu's Status button moved here.
function GeneralTrustCommands:handle_movement(_, sub, value, ...)
    -- Fork (Move5): //trust movement check <seconds> sets the positioning check interval.
    if sub ~= nil and sub:lower() == 'check' and select('#', ...) == 0 then
        local ms = require('cylibs/movement/movement_settings')
        local n = tonumber(value)
        if not n or n < ms.CheckRange[1] or n > ms.CheckRange[2] then
            return false, 'Usage: //trust movement check <'..ms.CheckRange[1]..'-'..ms.CheckRange[2]..' seconds>'
        end
        addon_settings:getSettings().movement.check_seconds = n
        local success, message = addon_settings:saveSettings(true)
        if success == false then return false, message or 'Unable to save settings.' end
        return true, 'Positioning checks every '..n..' s (and when the enemy acts)'
    end
    if value ~= nil or select('#', ...) > 0 or (sub ~= nil and sub:lower() ~= 'status') then
        return false, 'Usage: //trust movement [status|check <seconds>]'
    end
    local receiver = windower.trust and windower.trust.movement
    addon_system_message('Movement | '..(receiver and receiver:status() or 'initializing'))
    return true
end

-- A: Movement > Keep autorun on stick movement. Off (default) keeps the original
-- takeover, which also cancels native follow/autorun.
function GeneralTrustCommands:handle_keep_autorun(_, value, ...)
    if select('#', ...) > 0 or (value ~= nil and
            (type(value) ~= 'string' or not ({on=true,off=true})[value:lower()])) then
        return false, 'Usage: //trust keepautorun [on|off]'
    end
    local movement = addon_settings:getSettings().movement
    local enabled
    if value == nil then enabled = movement.keep_autorun ~= true
    else enabled = value:lower() == 'on' end
    if movement.keep_autorun ~= enabled then
        movement.keep_autorun = enabled
        local success, message = addon_settings:saveSettings(true)
        if success == false then return false, message or 'Unable to save Movement settings.' end
    end
    require('chat')
    local label = enabled and 'ON' or 'OFF'
    windower.add_to_chat(0, ('[Trust] '):color(200)..('Keep autorun on stick movement '):color(167)
        ..label:color(enabled and 158 or 167))
    return true
end

function GeneralTrustCommands:handle_fan(_, value, quiet, ...)
    if (quiet ~= nil and quiet ~= '--quiet') or (quiet and value == nil) or select('#', ...) > 0 or (value ~= nil and
            (type(value) ~= 'string' or not ({on=true,off=true})[value:lower()])) then
        return false, 'Usage: //trust fan [on|off]'
    end
    local owner = addon_settings
    local follow = owner:getSettings().follow
    local enabled = value == nil and follow.fan_out == false or
        (type(value) == 'string' and value:lower() == 'on')
    if follow.fan_out ~= enabled then
        follow.fan_out = enabled
        owner:saveSettings(true)
    end
    if quiet ~= '--quiet' then self:show_fan_feedback(enabled) end
    return true
end

function GeneralTrustCommands:show_fan_feedback(enabled, detail)
    require('chat')
    local label = enabled and 'ON' or 'OFF'
    local suffix = detail and ' - '..detail or ''
    windower.add_to_chat(0, '[Trust] ':color(200)..'Fan Out ':color(167)
        ..label:color(enabled and 158 or 167)..suffix:color(0))
end

function GeneralTrustCommands:handle_fan_all(_, value, ...)
    if select('#', ...) > 0 or (value ~= nil and
            (type(value) ~= 'string' or not ({on=true,off=true})[value:lower()])) then
        return false, 'Usage: //trust fanall [on|off]'
    end
    local enabled = value == nil and addon_settings:getSettings().follow.fan_out == false or
        (type(value) == 'string' and value:lower() == 'on')
    local setting = enabled and 'on' or 'off'
    local success, message = self:handle_fan(_, setting, '--quiet')
    if not success then return success, message end
    if state.IpcMode.value ~= 'All' and state.IpcMode.value ~= 'Send' then
        self:show_fan_feedback(enabled, 'Local only. IPC sending unavailable.')
        return true
    end
    -- Relay the issuer's chosen state so clients with different settings agree.
    IpcRelay.shared():send_message(CommandMessage.new('trust fan '..setting..' --quiet'))
    self:show_fan_feedback(enabled, 'Requested on all clients.')
    return true
end

function GeneralTrustCommands:handle_combat(_, mode)
    if not state.CombatMode then return false,'CombatMode is unavailable' end
    if mode==nil then return true,'Combat positioning: '..state.CombatMode.value end
    local selected=type(mode)=='string' and ({auto='Auto',mirror='Mirror',off='Off'})[mode:lower()]
    if not selected then return false,'Usage: //trust combat [auto|mirror|off]' end
    handle_set('CombatMode',selected)
    return true,'Combat positioning: '..state.CombatMode.value
end

function GeneralTrustCommands:get_command_name()
    return 'default'
end

function GeneralTrustCommands:get_all_commands()
    local result = L{}
    for command_name, command in pairs(self.commands) do
        result:append('// trust '..command_name)
    end
    return result
end

-- // trust version
function GeneralTrustCommands:handle_version()
    local success = true
    local message

    addon_system_message("Trust v".._addon.version..(_addon.build and (" ".._addon.build) or "")..".")

    return success, message
end

-- // trust help
function GeneralTrustCommands:handle_help()
    local success = true
    local message

    local jobNameShort = self.trust:get_job().jobNameShort
    if jobNameShort then
        local job = res.jobs:with('ens', jobNameShort)
        local url_suffix = job.en:gsub(" ", "-")
        windower.open_url(addon_settings:getSettings().help.wiki_base_url..'/'..url_suffix)
    else
        windower.open_url(addon_settings:getSettings().help.wiki_base_url)
    end

    return success, message
end

-- // trust version
function GeneralTrustCommands:handle_command_list()
    local success = true
    local message

    hud:openMenu(hud:getMainMenuItem():getChildMenuItem('Commands'))

    return success, message
end

-- // trust status
function GeneralTrustCommands:handle_status()
    local success = true
    local message

    addon_message(207, 'Control: '..(self.action_queue.control_state or (self.addon_enabled:getValue() and 'Active' or 'Paused')))
    if windower.trust.autohide then
        addon_message(207, 'Widget autohide: '..windower.trust.autohide:status())
    end
    local statuses = L{}
    for key,var in pairs(state) do
        statuses:append(key..': '..var.value)
    end
    statuses:sort()

    for status in statuses:it() do
        addon_message(207, status)
    end

    if player.party:get_assist_target() then
        addon_message(209, 'Assisting: '..player.party:get_assist_target():get_name())
    end

    return success, message
end

-- // trust widget [full|compact|toggle] [all|trust|party|target]
-- The visual mode is independent of automation; Target.expanded still controls
-- debuff rows in Full mode, so use compactMode for all three widgets.
function GeneralTrustCommands:handle_widget(_, mode, scope, extra)
    -- A: alignment and compact-look options share the widget command.
    local first = type(mode) == 'string' and mode:lower() or nil
    if first == 'align' then
        first, scope = type(scope) == 'string' and scope:lower() or nil, extra
        if first ~= 'left' and first ~= 'right' then
            return false, 'Usage: // trust widget left|right'
        end
    end
    if first == 'left' or first == 'right' then
        local alignment = first == 'left' and 'Left' or 'Right'
        local ok, why = require('ui/WidgetLayout').arrange(alignment)
        if not ok then return false, why end
        return true, 'Widgets aligned '..first
    end
    if first == 'song' then
        local Song = require('ui/widgets/CompactSongTimer')
        local x, y = tonumber(scope), tonumber(extra)
        if not x or not y or x < 0 or x > 40 or y < 0 or y > 40 then
            return false, string.format('Usage: // trust widget song <x 0-40> <y 0-40> (now %d %d)', Song.tunables.x, Song.tunables.y)
        end
        Song.tunables.x, Song.tunables.y = math.floor(x), math.floor(y)
        local widget = windower.trust.ui.get_widget('trust')
        if widget and widget.placeCompactSong then
            widget:placeCompactSong()
            widget:refreshCompactSong(true)
        end
        return true, string.format('Song note at %d %d (resets on reload)', Song.tunables.x, Song.tunables.y)
    end
    if first == 'look' or first == 'fade' then
        return self:handle_widget_look(first, scope, extra)
    end
    mode = mode or 'toggle'
    scope = scope or 'all'
    if type(mode) ~= 'string' or type(scope) ~= 'string' then
        return false, 'Usage: // trust widget [full|compact|toggle] [all|trust|party|target]'
    end
    mode, scope = mode:lower(), scope:lower()
    if not S{ 'full', 'compact', 'toggle' }:contains(mode)
            or not S{ 'all', 'trust', 'party', 'target' }:contains(scope) then
        return false, 'Usage: // trust widget [full|compact|toggle] [all|trust|party|target]'
    end

    local names = scope == 'all' and L{ 'trust', 'party', 'target' } or L{ scope }
    -- All-mode toggle follows Trust's current presentation so it reunifies
    -- widgets even if individual icon clicks expanded just one of them.
    local reference = windower.trust.ui.get_widget(scope == 'all' and 'trust' or scope)
    local compact = mode == 'compact' or (mode == 'toggle' and reference and not reference.compactMode)
    for name in names:it() do
        local widget = windower.trust.ui.get_widget(name)
        if not widget or not widget.setCompactMode then
            return false, name..' widget is unavailable'
        end
        widget:setCompactMode(compact)
    end
    return true, 'Widget appearance: '..mode..' ('..scope..')'
end

-- // trust widget look [stop|pause|act|start|off] [acting]  (preview; off = live state)
-- // trust widget fade <ms>                                 (0 = instant changes)
function GeneralTrustCommands:handle_widget_look(option, value, extra)
    local Look = require('ui/widgets/CompactTrustLook')
    if option == 'fade' then
        local ms = tonumber(value)
        if not ms or ms < 0 or ms > 2000 then
            return false, 'Usage: // trust widget fade <0-2000 ms> (now '..math.floor(Look.tunables.fade * 1000 + 0.5)..')'
        end
        Look.tunables.fade = ms / 1000
        return true, ms == 0 and 'Widget fade off (instant)' or ('Widget fade '..math.floor(ms)..' ms')
    end
    local widget = windower.trust.ui.get_widget('trust')
    if not widget or not widget.setCompactLookPreview then
        return false, 'trust widget is unavailable'
    end
    local name = type(value) == 'string' and value:lower() or nil
    if name == nil or name == 'off' then
        widget:setCompactLookPreview(nil)
        return true, 'Widget look: live ('..widget:getCompactState()..')'
    end
    if not S{ 'stop', 'pause', 'act', 'start' }:contains(name) then
        return false, 'Usage: // trust widget look [stop|pause|act|start|off] [acting]'
    end
    local acting = type(extra) == 'string' and extra:lower() == 'acting'
    widget:setCompactLookPreview(name, acting)
    return true, 'Widget look preview: '..name..(acting and ' acting' or '')..' (// trust widget look off to return)'
end

-- // trust autohide [on|off|engaged|<seconds>]
-- Bare command toggles; engaged = stay visible while engaged; on/off/<seconds> are idempotent, and a duration also
-- turns autohide on. The controller owns the behavior (ui/WidgetAutohide.lua).
function GeneralTrustCommands:handle_autohide(_, value, ...)
    local autohide = windower.trust.autohide
    if not autohide then
        return false, 'Widget autohide is unavailable'
    end
    if select('#', ...) > 0 or (value ~= nil and type(value) ~= 'string' and type(value) ~= 'number') then
        return false, 'Usage: //trust autohide [on|off|engaged|<seconds>]'
    end
    return autohide:command(value)
end

-- Fork (Queue1, A 2026-12-11): // trust queue [on|off|status|next <n>]
-- Bare command or status prints the queue in chat; on/off shows or hides the Queue
-- window (saved); next sets how many waiting actions it lists (saved, 0-8).
function GeneralTrustCommands:handle_queue(_, option, value, ...)
    local usage = 'Usage: //trust queue [on|off|status|next <0-8>|view full|compact|debug on|off]'
    if select('#', ...) > 0 then return false, usage end
    option = option and tostring(option):lower() or 'status'
    local QueueViewModel = require('cylibs/actions/queue_view_model')
    local widget = windower.trust and windower.trust.ui and windower.trust.ui.get_widget
        and windower.trust.ui.get_widget('queue')
    local widgetSettings = addon_settings:getSettings().widgets
    if option == 'status' then
        if value ~= nil then return false, usage end
        for line in L(QueueViewModel.lines(QueueViewModel.snapshot(self.action_queue))):it() do
            addon_system_message('Queue | '..line)
        end
        addon_system_message('Queue | window '..((widget and widget:isEnabled()) and 'on' or 'off')
            ..', listing '..QueueViewModel.MaxNext..' next')
        -- Queue5: recorded action packets (//trust queue debug on).
        local trace = require('cylibs/actions/action_trace')
        if trace.enabled then
            local packets = trace.lines()
            if #packets == 0 then addon_system_message('Queue | debug: no packets yet') end
            for _, line in ipairs(packets) do addon_system_message('Queue | debug '..line) end
        end
        -- Queue4: after a stick takeover Trust drops only its own movement actions.
        if self.action_queue and self.action_queue.movement_suspended then
            addon_system_message('Queue | Trust movement off since your stick took over (a follow request turns it back on); spells and abilities still run')
        end
        -- Queue3: who this character hears from, and whether it shows the party view.
        local share = windower.trust and windower.trust.queue_share
        if share then
            local followers = share:followers()
            addon_system_message('Queue | party view '..(#followers > 0 and ('on (assisted by '..table.concat(followers, ', ')..')')
                or 'off (nobody assists this character)'))
            for _, block in ipairs(share:blocks()) do
                local peer = share.peers[block.name]
                addon_system_message(string.format('Queue | %s assists %s, %.0fs ago%s', block.name,
                    peer.assist or '?', share.options.clock() - peer.at, block.stale and ' (no update)' or ''))
            end
        end
        return true
    elseif option == 'on' or option == 'off' then
        if value ~= nil then return false, usage end
        local enabled = option == 'on'
        if widget then widget:setEnabled(enabled) end
        if widgetSettings.queue ~= enabled then
            widgetSettings.queue = enabled
            local success, message = addon_settings:saveSettings(true)
            if success == false then return false, message or 'Unable to save widget settings.' end
        end
        return true, 'Queue window '..option
    elseif option == 'next' then
        local count = tonumber(value)
        if not count or count < 0 or count > 8 or count ~= math.floor(count) then return false, usage end
        QueueViewModel.MaxNext = count
        if widget then widget:refresh(true) end
        if widgetSettings.queue_next ~= count then
            widgetSettings.queue_next = count
            local success, message = addon_settings:saveSettings(true)
            if success == false then return false, message or 'Unable to save widget settings.' end
        end
        return true, 'Queue window lists '..count..' next'
    elseif option == 'view' then
        -- Queue5: party blocks on the leader: compact (Now/Holding) or full (every row).
        local view = value and tostring(value):lower()
        if view ~= 'full' and view ~= 'compact' then return false, usage end
        require('ui/widgets/QueueWidget').PartyView = view
        if widget then widget:refresh(true) end
        if widgetSettings.queue_view ~= view then
            widgetSettings.queue_view = view
            local success, message = addon_settings:saveSettings(true)
            if success == false then return false, message or 'Unable to save widget settings.' end
        end
        return true, 'Queue party view '..view
    elseif option == 'debug' then
        -- Queue5: record this character's and its pet's action packets (session only).
        local enabled = value and tostring(value):lower()
        if enabled ~= 'on' and enabled ~= 'off' then return false, usage end
        require('cylibs/actions/action_trace').set(enabled == 'on')
        return true, 'Queue debug '..enabled..(enabled == 'on' and ': //trust queue shows the last action packets' or '')
    end
    return false, usage
end

-- // trust menuperf [on|off]
-- Lightweight opt-in timing only. No work or chat output on ordinary opens.
-- os.clock() reports CPU time, not presentation latency; graphics stalls may
-- occur after this timing ends and should be tracked separately in live tests.
function GeneralTrustCommands:handle_menuperf(_, mode)
    if mode == nil then
        return true, 'Menu CPU timings: '..(windower.trust.menu_perf_enabled and 'ON' or 'OFF')
    end
    if type(mode) ~= 'string' then
        return false, 'Usage: //trust menuperf [on|off]'
    end
    mode = mode:lower()
    if mode ~= 'on' and mode ~= 'off' then
        return false, 'Usage: //trust menuperf [on|off]'
    end
    windower.trust.menu_perf_enabled = mode == 'on'
    return true, 'Menu CPU timings: '..(windower.trust.menu_perf_enabled and 'ON' or 'OFF')
end

-- Fork (Manual1): your own actions go first (cylibs/trust/manual_input.lua).
-- Fork (EngageWith1): engage together with the next action (cylibs/trust/engage_with_action.lua).
function GeneralTrustCommands:handle_engagewith(_, option)
    return require('cylibs/trust/engage_with_action').command(option)
end

function GeneralTrustCommands:handle_manual(_, option, value)
    return require('cylibs/trust/manual_input').command(option, value)
end

-- A: one receiver-side operation preserves handoff ordering on each client.
-- Failed target setup never starts a stopped client; normal command feedback
-- reports the reason on that receiver (subject to the existing quiet option).
function GeneralTrustCommands:handle_handoff(_, name)
    if type(name) ~= 'string' or not name:match('^%a+$') then
        return false, 'Usage: //trust handoff <party member name>'
    end
    if name:lower() == windower.ffxi.get_player().name:lower() then
        return false, 'Handoff must name another party member'
    end
    if self.action_queue and self.action_queue.control_state == 'Retreat' then self:handle_pause() end
    local ok,message=shortcuts.follow:handle_follow_party_member(name)
    if ok==false then return false,message end
    ok,message=shortcuts.assist:handle_assist_player(name)
    if ok==false then return false,message end
    return self:handle_start()
end

-- A: receivers apply one ordered operation locally, with no rebroadcast and
-- no success chatter. Errors still return through normal command feedback.
function GeneralTrustCommands:handle_party_request(_, operation, leader, ...)
    if select('#', ...) > 0 or (operation ~= 'ready' and operation ~= 'act' and operation ~= 'standdown' and operation ~= 'retreat' and operation ~= 'park')
            or type(leader) ~= 'string' or not leader:match('^%a+$') then
        return false, 'Invalid coordinated party request'
    end
    -- Like startall, these work without a party: Stop always parks, and
    -- Ready/Act/Stand Down still set the state. Only assisting/following the
    -- sender (and Retreat) need the sender in this client's party.
    if operation=='park' then return self:apply_park() end
    local member = self.trust:get_party():get_party_member_named(leader, true)
    if not member then
        if operation == 'retreat' then return false, 'Party leader '..leader..' is unavailable' end
        if self.action_queue.control_state == 'Retreat' then self:handle_pause() end
        if operation == 'ready' then self:handle_start()
        elseif operation == 'act' then self:handle_act()
        else self:handle_pause() end
        return true, leader..' is not in this party; state set, assist/follow skipped'
    end
    return require('cylibs/util/command_feedback').run(true, function()
        if operation == 'ready' then
            if self.action_queue.control_state == 'Retreat' then self:handle_pause() end
            local ok,message = shortcuts.assist:handle_assist_player(leader)
            if ok == false then return false,message end
            ok,message = shortcuts.follow:handle_follow_party_member(leader)
            if ok == false then return false,message end
            self:handle_start()
        elseif operation == 'act' then
            -- Follow is left to the stick and existing follow targets.
            if self.action_queue.control_state == 'Retreat' then self:handle_pause() end
            local ok,message = shortcuts.assist:handle_assist_player(leader)
            if ok == false then return false,message end
            self:handle_act()
        elseif operation == 'retreat' then
            return self:apply_retreat(leader)
        else
            -- Pause still applies if distance/zone prevents following.
            self:handle_pause()
            local ok,message = shortcuts.follow:handle_follow_party_member(leader)
            if ok == false then return false,'Trust paused; '..message end
        end
        return true
    end)
end

-- Fork (2026-11-21, live): sending to names from the in-game party list reached
-- nobody, while startall/pauseall broadcasts did. Coordinated requests now go to
-- every Trust client like startall; each receiver checks the sender is in its
-- party (handle_party_request) before acting.
function GeneralTrustCommands:broadcast_party_request(operation, leader)
    IpcRelay.shared():send_message(CommandMessage.new('trust partyrequest '..operation..' '..leader))
end

function GeneralTrustCommands:request_party_state(operation)
    if state.IpcMode.value ~= 'All' and state.IpcMode.value ~= 'Send' then
        return false, 'IpcMode must be All or Send to send party requests'
    end
    local leader = windower.ffxi.get_player().name
    local feedback = require('cylibs/util/command_feedback')
    local ok,message = feedback.run(true, function()
        if operation == 'ready' then
            -- Keep the initiator's Act/Pause state; only receivers Act.
            local assisted,reason = shortcuts.assist:handle_assist_player(leader)
            if assisted == false then return false,reason end
        elseif operation == 'act' then
            -- Actall includes the sender: assist self, then Act.
            local assisted,reason = shortcuts.assist:handle_assist_player(leader)
            if assisted == false then return false,reason end
            self:handle_act()
        else
            self:handle_pause()
            local follower = shortcuts.follow:get_follower()
            if follower:get_follow_target() then follower:set_follow_target(nil) end
        end
        return true
    end)
    if ok == false then return false,message end
    -- Last party-wide request from this client (read by xivcrossbar toggles).
    self.action_queue.party_intent = ({ready='start',act='act',standdown='pause'})[operation]
    -- The issuer is the anchor; do not let an old follow target create a loop.
    shortcuts.follow.pending_follow = nil
    local local_follower = shortcuts.follow:get_follower()
    if local_follower:get_follow_target() then local_follower:set_follow_target(nil) end
    self:broadcast_party_request(operation, leader)
    require('chat')
    local heading = operation == 'ready' and 'Stand ready!' or operation == 'act' and 'Act!' or 'Stand down!'
    local detail = (operation == 'ready' and 'assist, follow and Act requested on all clients'
            or operation == 'act' and 'assist me and Act requested on all clients'
            or 'Pause and follow requested on all clients')..'; remote state unconfirmed'
    windower.add_to_chat(0, '[Trust] ':color(200)..heading:color(167)
        ..' -> ':color(200)..detail:color(0))
    return true
end

function GeneralTrustCommands:handle_ready(_, ...)
    if select('#', ...) > 0 then return false, 'Usage: //trust ready' end
    return self:request_party_state('ready')
end

function GeneralTrustCommands:handle_act_all(_, ...)
    if select('#', ...) > 0 then return false, 'Usage: //trust actall' end
    return self:request_party_state('act')
end

function GeneralTrustCommands:handle_standdown(_, ...)
    if select('#', ...) > 0 then return false, 'Usage: //trust standdown' end
    return self:request_party_state('standdown')
end

-- Shared by Start (Active) and Act. Both are running states and both lift the
-- stick-takeover gate the same way.
function GeneralTrustCommands:resume_running(mode)
    Control.set(self.action_queue, self.addon_enabled, self.trust, mode)
    -- Fork (Flank3): Act also repeats this character's Auto Tank Mode to the others.
    -- Best effort: an announcement must never be able to break Act.
    local announced, flank_state = pcall(require, 'cylibs/movement/flank_state')
    if announced and type(flank_state) == 'table' and flank_state.announce_tank then
        flank_state.announce_tank()
    end
    -- Start/Act also lifts the stick-takeover gate: combat positioning, return to
    -- camp and following all resume (previously only a follow command did).
    if self.action_queue and self.action_queue.control_state == mode then
        self.action_queue.movement_suspended = false
        local follower = self.trust and self.trust:role_with_type('follower')
        if follower then
            require('cylibs/movement/recovery').reset()
            follower.manual_pause = false
            follower.recovery_paused = false
            follower:start_following()
        end
    end

end

-- // trust act
-- Act is Active behind the action queue's fight gate (cylibs/trust/act_gate.lua).
function GeneralTrustCommands:handle_act(_, ...)
    if select('#', ...) > 0 then return false, 'Usage: //trust act' end
    self:resume_running('Act')
    return true, 'Act - waiting for a fight'
end

-- // trust start
function GeneralTrustCommands:handle_start(_, include_party)
    local success = true
    local message

    self:resume_running('Active')

    if include_party then
        if state.IpcMode.value ~= 'All' and state.IpcMode.value ~= 'Send' then
            return true, 'Active - Local only. IPC sending unavailable.'
        end
        message = "Start - Requested on all clients."
        IpcRelay.shared():send_message(CommandMessage.new('trust start'))
    else
        message = "Active"
    end

    return success, message
end

-- // trust startall [party]
function GeneralTrustCommands:handle_start_all(_, ...)
    return self:handle_all(_, 'start', ...)
end

-- Pause is local unless an explicit all variant is used. It never disengages.
function GeneralTrustCommands:handle_pause(_, include_party)
    Control.set(self.action_queue, self.addon_enabled, self.trust, 'Paused')
    if include_party then
        if state.IpcMode.value ~= 'All' and state.IpcMode.value ~= 'Send' then
            return true, 'Paused - Local only. IPC sending unavailable.'
        end
        IpcRelay.shared():send_message(CommandMessage.new('trust pause'))
        return true, 'Pause - Requested on all clients.'
    end
    return true, 'Trust paused'
end

function GeneralTrustCommands:handle_pause_all(_, ...)
    return self:handle_all(_, 'pause', ...)
end

-- Apply once per receiving client; never rebroadcast from this operation.
function GeneralTrustCommands:apply_retreat(leader)
    shortcuts.follow.pending_follow = nil -- retire pre-retreat follow retries
    local follower = shortcuts.follow:get_follower()
    local repeated = self.action_queue.control_state == 'Retreat' and self.action_queue.retreat_leader == leader
    Control.set(self.action_queue, self.addon_enabled, self.trust, 'Retreat', not repeated)
    self.action_queue.retreat_leader = leader
    if not repeated then
        require('cylibs/movement/recovery').reset()
        -- Changing the follow destination also disposes any live path through Pather.
        if follower:get_follow_target() then follower:set_follow_target(nil) end
        windower.ffxi.follow()
        windower.ffxi.run(false)
    end
    local character = windower.ffxi.get_player()
    if character.status == 1 then windower.send_command('input /attack off') end
    local pet = windower.ffxi.get_mob_by_target('pet')
    if pet and (character.main_job_id == 15 or character.sub_job_id == 15) then
        windower.send_command('input /pet "Retreat" <me>')
    elseif pet and (character.main_job_id == 9 or character.sub_job_id == 9) then
        windower.send_command('input /pet "Heel" <me>')
    end
    -- The anchor itself must stay free to run; followers resume after disengage.
    if leader:lower() == character.name:lower() then
        if follower:get_follow_target() then follower:set_follow_target(nil) end
        follower.manual_pause = false
        return true
    end
    local ok,message = shortcuts.follow:handle_follow_party_member(leader)
    if ok == false then return false, 'Retreat active; unable to follow: '..message end
    return true
end

function GeneralTrustCommands:get_retreat_leader()
    local party = self.trust:get_party()
    for _, member in ipairs({party:get_assist_target() or false, party:get_party_leader() or false, party:get_player() or false}) do
        if member then
            local name, mob = member:get_name(), member:get_mob()
            -- Exclude synthetic target locks, alter egos and stale cross-zone members.
            if name and name:match('^%a+$') and not party_util.is_alter_ego(name)
                    and mob and mob.hpp > 0 and member:get_zone_id() == windower.ffxi.get_info().zone then
                return name
            end
        end
    end
    return windower.ffxi.get_player().name
end

-- Bare Stop is intentionally party-wide. Only partyrequest retreat is local.
function GeneralTrustCommands:handle_stop(_, ...)
    if select('#', ...) > 0 then return false, 'Usage: //trust stop' end
    local leader=windower.ffxi.get_player().name
    local ok,message=self:apply_park()
    self.action_queue.party_intent='stop'
    local sent = state.IpcMode.value == 'All' or state.IpcMode.value == 'Send'
    if sent then self:broadcast_party_request('park', leader) end
    require('chat')
    addon_system_message(sent and 'Stopped - Parked locally; requested on all clients.'
        or 'Stopped - Parked locally; IPC sending unavailable.')
    return ok,message
end

function GeneralTrustCommands:handle_stop_all(_, scope, ...)
    if select('#', ...) > 0 or (scope ~= nil and (type(scope) ~= 'string' or scope:lower() ~= 'party')) then
        return false, 'Usage: //trust stopall [party]'
    end
    return self:handle_stop()
end

function GeneralTrustCommands:handle_all(_, command, ...)
    local scope = select(1, ...)
    local argument_count = select('#', ...)
    if argument_count > 1 or (argument_count == 1 and (type(scope) ~= 'string' or scope:lower() ~= 'party')) then
        return false, 'Usage: // trust '..command..'all [party]'
    end

    local handler = self['handle_'..command]
    local intent = ({pause='pause',start='start'})[command]
    if intent then self.action_queue.party_intent = intent end
    if argument_count == 0 then
        return handler(self, _, true)
    end

    local success, message = handler(self, _)
    if state.IpcMode.value ~= 'All' and state.IpcMode.value ~= 'Send' then
        return success, message..'; local only (IPC sending unavailable)'
    end
    local player_name = windower.ffxi.get_player().name:lower()
    local seen = {}
    for name in party_util.get_party_member_names(false):it() do
        if type(name) == 'string' and name:match('^%a+$') and name:lower() ~= player_name
                and not seen[name:lower()] and not party_util.is_alter_ego(name) then
            seen[name:lower()] = true
            IpcRelay.shared():send_message(CommandMessage.new('trust '..command, name))
        end
    end

    return success, message..' - Requested on party members.'
end

-- // trust toggle
function GeneralTrustCommands:handle_toggle(_)
    local success = true
    local message = "Paused"

    if self.addon_enabled:getValue() then
        success, message = self:handle_pause(_)
    else
        success, message = self:handle_start(_)
    end

    return success, message
end

-- // trust reload
function GeneralTrustCommands:handle_reload(_)
    local success = true
    local message

    self.main_trust_settings:loadSettings()
    self.sub_trust_settings:loadSettings()

    return success, message
end

-- // trust set mode_name mode_value
function GeneralTrustCommands:handle_set_mode(_, mode_name, mode_value)
    local success = true
    local message

    handle_set(mode_name, mode_value)

    return success, message
end

-- // trust cycle mode_name
function GeneralTrustCommands:handle_cycle_mode(_, mode_name)
    local success = true
    local message

    handle_cycle(mode_name)

    return success, message
end

-- // trust load mode_set_name
function GeneralTrustCommands:handle_load_set(_, mode_set_name)
    local success
    local message

    if not mode_set_name then
        success = false
        message = "Invalid mode set name"
    else
        success = true

        state.TrustMode:set(mode_set_name)
    end

    return success, message
end

-- // trust save or // trust save mode_set_name
function GeneralTrustCommands:handle_save_set(_, mode_set_name)
    local success = true
    local message

    trust_mode_settings:saveSettings(mode_set_name or state.TrustMode.value)

    addon_system_message(string.format("Saved profile %s.", mode_set_name or state.TrustMode.value))

    return success, message
end

-- // trust timeout num_minutes or // trust timeout clear
function GeneralTrustCommands:handle_timeout(_, num_minutes)
    local success
    local message

    if num_minutes == nil then
        success = false
        message = string.format("Valid options are clear or number of minutes")
    else
        success = true
        if num_minutes == 'clear' then
            _addon.timeout = nil
            message = "Unload timer: OFF"
        else
            _addon.timeout = tonumber(num_minutes)
            message = string.format("Trust will unload after %d minutes", num_minutes)
        end
    end

    return success, message
end

-- // trust item item_name
function GeneralTrustCommands:handle_use_item(_, ...)
    local item_name = table.concat({...}, " ") or ""
    item_name = windower.convert_auto_trans(item_name)
    if item_name == nil then
        return false, "Invalid item name"
    end

    local CommandAction = require('cylibs/actions/command')
    self.action_queue:push_action(CommandAction.new(0, 0, 0, '/item "' .. item_name .. '" <me>'), true)

    return true, "Using " .. item_name
end

-- Read-only: mode selection remains the standard set command / Modes menu.
function GeneralTrustCommands:handle_aggro_status()
    local target = player.party and player.party.party_target
    local evidence_count = 0
    for _ in pairs(target and target.aggro and target.aggro.evidence or {}) do evidence_count = evidence_count + 1 end
    local mob = target and target:get_target_index() and windower.ffxi.get_mob_by_index(target:get_target_index())
    local detail = string.format('Test 1; mode=%s; decision=%s; target=%s (%s); event memories=%d; range=30y; memory=8s',
            state.AutoEngageMode.value, target and target.aggro_decision or 'inactive',
            mob and mob.name or 'none', mob and tostring(mob.id) or 'nil', evidence_count)
    local rejected = target and target.aggro and target.aggro.rejected
    if rejected then
        detail = detail .. string.format('; rejected foreign=%d invalid=%d unrelated=%d', rejected.foreign, rejected.invalid, rejected.unrelated)
    end
    windower.add_to_chat(0, ('[Trust] '):color(200)..('Aggro '):color(167)..('-> '):color(200)..detail:color(0))
    return true, nil
end

-- // trust debug
function GeneralTrustCommands:handle_debug()
    local mob = windower.ffxi.get_mob_by_name("Pulse Martello")
    print(mob.name, mob.is_npc, mob.entity_type, mob.in_party, mob.in_alliance, mob.valid_target)



    --local EquipSetAction = require('cylibs/actions/equip_set')
    --local EquipSet = require('cylibs/inventory/equipment/equip_set')
    --local EquipSet = require('cylibs/battle/equip_set')
    --local EquipSets = require('settings/settings').EquipSet

    --local equipSet = EquipSet.new('test_set')
    --if Condition.check_conditions(equipSet:get_conditions(), windower.ffxi.get_player().index) then
    --print('is valid')
    --local action_queue = ActionQueue.new(nil, false, 5)
    --action_queue:push_action(equipSet:to_action(windower.ffxi.get_player().index), true)
    --else
    --print('is not valid')
    --end

    --[[local Inventory = require('cylibs/inventory/inventory')
    local inventory = Inventory.new()

    local bag, index = inventory:find(22062)

    print(res.bags:with('api', bag.name).id, index)]]

    --print(inventory:find(22062))
    --print(inventory:find(23691))

    return true, nil
end

return GeneralTrustCommands
