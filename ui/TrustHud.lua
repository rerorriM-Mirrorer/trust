local GambitSettingsMenuItem = require('ui/settings/menus/gambits/GambitSettingsMenuItem')
local JobGambitSettingsMenuItem = require('ui/settings/menus/gambits/JobGambitSettingsMenuItem')
local BackgroundView = require('cylibs/ui/views/background/background_view')
local ButtonItem = require('cylibs/ui/collection_view/items/button_item')
local ConfigSettingsMenuItem = require('ui/settings/menus/ConfigSettingsMenuItem')
local FFXIPickerView = require('ui/themes/ffxi/FFXIPickerView')
local FFXIWindow = require('ui/themes/ffxi/FFXIWindow')
local Frame = require('cylibs/ui/views/frame')
local GameInfo = require('cylibs/util/ffxi/game_info')
local MenuItem = require('cylibs/ui/menu/menu_item')
local ModesMenuItem = require('ui/settings/menus/ModesMenuItem')
local ReactionSettingsMenuItem = require('ui/settings/menus/gambits/react/ReactSettingsMenuItem')
local TrustInfoBar = require('ui/TrustInfoBar')
local Menu = require('cylibs/ui/menu/menu')
local ViewStack = require('cylibs/ui/views/view_stack')
local View = require('cylibs/ui/views/view')
local MenuPreferences = require('cylibs/ui/menu/menu_preferences')
local MenuLayout = require('cylibs/ui/menu/menu_layout')
local Keyboard = require('cylibs/ui/input/keyboard')

local TrustHud = setmetatable({}, {__index = View })
TrustHud.__index = TrustHud

function TrustHud:onEnabledClick()
    return self.enabledClick
end

function TrustHud.new(player, action_queue, addon_settings, trustModeSettings, addon_enabled, menu_width, menu_height, mediaPlayer, soundTheme)
    local self = setmetatable(View.new(), TrustHud)

    FFXIWindow.setDefaultMediaPlayer(mediaPlayer)
    FFXIWindow.setDefaultSoundTheme(soundTheme)
    FFXIPickerView.setDefaultMediaPlayer(mediaPlayer)
    FFXIPickerView.setDefaultSoundTheme(soundTheme)

    self.mediaPlayer = mediaPlayer
    self.soundTheme = soundTheme
    self.menuSize = Frame.new(0, 0, menu_width, menu_height)
    self.viewStack = ViewStack.new(Frame.new(16, 48, 0, 0))
    self.actionQueue = action_queue
    self.addon_settings = addon_settings
    self.trustModeSettings = trustModeSettings
    self.player = player
    self.party = player.party
    self.gameInfo = GameInfo.new()
    self.menuViewStack = ViewStack.new(Frame.new(windower.get_windower_settings().ui_x_res - 128, 52, 0, 0))
    self.menuViewStack.name = "menu stack"
    --self.mainMenuItem = self:getMainMenuItem()

    self.infoViewContainer = View.new(Frame.new(17, 17, windower.get_windower_settings().ui_x_res - 18, 27))
    self.infoBar = TrustInfoBar.new(Frame.new(0, 0, windower.get_windower_settings().ui_x_res - 18, 27))
    self.infoBar:setVisible(false)

    FFXIPickerView.setDefaultInfoView(self.infoBar)

    self.infoViewContainer:addSubview(self.infoBar)

    self.infoViewContainer:setNeedsLayout()
    self.infoViewContainer:layoutIfNeeded()

    self.trustMenu = Menu.new(self.viewStack, self.menuViewStack, self.infoBar, self.mediaPlayer, self.soundTheme)

    MenuPreferences.configure(addon_settings, function()
        self.infoBar:setDescription('Saved.')
        -- Navigation immediately replaces the info-bar description. Keep a
        -- quiet, durable acknowledgement for actual changed-option saves.
        addon_system_message('Saved menu options.')
    end)
    self.menuViewStack.positionResolver = function()
        return math.max(8, windower.get_windower_settings().ui_x_res - 128), 52
    end
    self.viewStack.positionResolver = function(view)
        local screen = windower.get_windower_settings()
        local size = view:getSize()
        return MenuLayout.positions(screen.ui_x_res, screen.ui_y_res,
            size.width, size.height, MenuPreferences.get('adjacent'))
    end
    self:getDisposeBag():add(addon_settings:onSettingsChanged():addAction(function()
        Keyboard.input():refreshMenuBindings()
        local view = self.viewStack:getCurrentView()
        if view then
            local x, y = self.viewStack.positionResolver(view)
            view:setPosition(x, y)
            view:layoutIfNeeded()
        end
    end), addon_settings:onSettingsChanged())

    self.backgroundImageView = self:getBackgroundImageView()

    for mode in L{ state.MainTrustSettingsMode, state.SubTrustSettingsMode }:it() do
        self:getDisposeBag():add(mode:on_state_change():addAction(function(m, new_value, old_value)
            if old_value == new_value then
                return
            end
            self:reloadJobMenuItems()
        end), mode:on_state_change())
    end

    self:getDisposeBag():add(i18n.onLocaleChanged():addAction(function(_)
        self:reloadMainMenuItem()
    end), i18n.onLocaleChanged())

    -- To initialize it
    local Mouse = require('cylibs/ui/input/mouse')
    Mouse.input()

    return self
end

function TrustHud:destroy()
    if self.events then
        for _,event in pairs(self.action_events) do
            windower.unregister_event(event)
        end
    end
    self.viewStack:dismissAll()
    self.viewStack:destroy()
    self.click:removeAllEvents()
    self.layout:destroy()

    for _, itemView in pairs(self.itemViews) do
        itemView:destroy()
    end
end

function TrustHud:getMenuItem(configKey)
    if configKey then
        if self.mainMenuItem == nil then
            self.mainMenuItem = self:getMainMenuItem()
        end
        local stack = L{ self.mainMenuItem:getChildMenuItem(player.main_job_name) }
        while stack:length() > 0 do
            local menuItem = stack:remove(1)
            if menuItem:getConfigKey() == configKey then
                return menuItem
            end
            stack = stack + menuItem:getChildMenuItems()
        end
    end
    return nil
end

function TrustHud:layoutIfNeeded()
    View.layoutIfNeeded(self)

    self.infoBar:setNeedsLayout()
    self.infoBar:layoutIfNeeded()
end

function TrustHud:getViewStack()
    return self.viewStack
end

function TrustHud:toggleMenu()
    -- Measure only when explicitly enabled by //trust menuperf on.
    -- Break out the lazy menu-tree construction from the view recreation
    -- so we can distinguish a first-open hitch from every-open rendering.
    local profiling = windower.trust and windower.trust.menu_perf_enabled
    local started = profiling and os.clock()
    if self.trustMenu:closeAll() == false then return end
    local closed = profiling and os.clock()

    local coldOpen = self.mainMenuItem == nil
    if coldOpen then
        self.mainMenuItem = self:getMainMenuItem()
    end
    local built = profiling and os.clock()

    self.trustMenu:showMenu(self.mainMenuItem)

    if profiling then
        local shown = os.clock()
        addon_system_message(string.format(
            "Trust menu CPU (%s): close %.1fms | build %.1fms | show %.1fms | total %.1fms",
            coldOpen and 'first' or 'cached',
            (closed - started) * 1000, (built - closed) * 1000,
            (shown - built) * 1000, (shown - started) * 1000))
    end
end

function TrustHud:closeAllMenus()
    return self.trustMenu:closeAll()
end

function TrustHud:openMenu(menuItem)
    if not self.trustMenu:isVisible() and menuItem then
        self.trustMenu:closeAll()
        self.trustMenu:showMenu(menuItem)
    end
end

function TrustHud:getBackgroundImageView()
    return BackgroundView.new(Frame.new(0, 0, self.menuSize.width, self.menuSize.height),
            windower.addon_path..'assets/backgrounds/menu_bg_top.png',
            windower.addon_path..'assets/backgrounds/menu_bg_mid.png',
            windower.addon_path..'assets/backgrounds/menu_bg_bottom.png')
end

function TrustHud:reloadJobMenuItems()
    if self.mainMenuItem == nil then
        return
    end

    local oldMainJobItem = self.mainMenuItem:getChildMenuItem(player.main_job_name)
    if oldMainJobItem then
        oldMainJobItem:destroy()
    end

    local oldSubJobItem = self.mainMenuItem:getChildMenuItem(player.sub_job_name)
    if oldSubJobItem then
        oldSubJobItem:destroy()
    end

    -- Open job settings directly; each retains its own settings owner/mode.
    local full=MenuPreferences.layout()=='Full'
    local build=full and self.getMenuItems or self.getSettingsMenuItem
    local mainJobItem = build(self,player.trust.main_job, main_trust_settings, state.MainTrustSettingsMode, weapon_skill_settings, state.WeaponSkillSettingsMode, trust_mode_settings, player.main_job_name_short,player.main_job_name)
    local subJobItem = build(self,player.trust.sub_job, sub_trust_settings, state.SubTrustSettingsMode, nil, nil, trust_mode_settings, player.sub_job_name_short,player.sub_job_name)
    if full then
        local status=self:getStatusMenuItem(player.trust.main_job)
        mainJobItem:setChildMenuItem('Status',status)
        subJobItem:setChildMenuItem('Status',status)
    end

    self.mainMenuItem:setChildMenuItem(player.main_job_name, mainJobItem)

    if player.sub_job_name ~= 'None' then
        self.mainMenuItem:setChildMenuItem(player.sub_job_name, subJobItem)
    end
    -- Rebuild character tools along with job roles so no menu keeps a retired
    -- follower, pather or truster after a job change.
    self.mainMenuItem:setChildMenuItem('Pulling',require('ui/settings/menus/pulling/SharedPullSettingsMenuItem').new(self.addon_settings,player.trust.main_job,main_trust_settings,state.MainTrustSettingsMode,self.trustModeSettings))
    if not full then
    self.mainMenuItem:setChildMenuItem('Alter Egos', self:getTrusterMenuItem(player.trust.main_job:role_with_type('truster')))
    end
    -- Fork (Move2, A 2026-12-11): Following, Recovery and Paths live under Movement in
    -- both layouts, rebuilt here with the job roles they use.
    self.mainMenuItem:setChildMenuItem('Movement', self:getMovementMenuItem())
end

function TrustHud:getMovementMenuItem()
    local follower = player.trust.main_job:role_with_type('follower')
    local pather = player.trust.main_job:role_with_type('pather')
    return require('ui/settings/menus/MovementSettingsMenuItem').new(self.addon_settings, {
        Following = self:getFollowerMenuItem(follower, self.trustModeSettings),
        Recovery = require('ui/settings/menus/RecoverySettingsMenuItem').new(self.addon_settings),
        Paths = self:getPatherMenuItem(pather, follower),
    })
end

function TrustHud:setCommands(commands)
    self.commands = commands
end

function TrustHud:getMainMenuItem()
    local layout=MenuPreferences.layout()
    local sharedPulling=require('settings/shared_preferences').enabled()
    -- Apply layout only after leaving the current editor/menu stack, so a
    -- preference save cannot destroy its own view during exit validation.
    if self.mainMenuItem and (self.menuLayout~=layout or self.sharedPulling~=sharedPulling) and not self.trustMenu:isVisible() then
        self.mainMenuItem:destroy()
        self.mainMenuItem=nil
    end
    if self.mainMenuItem then
        return self.mainMenuItem
    end

    local LoadSettingsMenuItem = require('ui/settings/menus/loading/LoadSettingsMenuItem')

    local mainMenuItem = MenuItem.new(L{
        ButtonItem.localized(player.main_job_name, i18n.resource('jobs', 'en', player.main_job_name)),
        ButtonItem.localized(player.sub_job_name, i18n.resource('jobs', 'en', player.sub_job_name)),
        ButtonItem.default('Skillchains',18), -- Fork (Chain2): party skillchains, above Pulling (A 2026-12-09)
        ButtonItem.default('Pulling',18),
        ButtonItem.localized('Alter Egos', i18n.translate('Button_Alter_Egos')),
        ButtonItem.default('Movement',18), -- Fork (Move2): Following, Recovery, Paths inside
        ButtonItem.default('Config', 18),
    }, {
        Config = ConfigSettingsMenuItem.new(self.addon_settings, main_trust_settings, state.MainTrustSettingsMode, self.mediaPlayer),
    }, nil, "Jobs")

    self.mainMenuItem = mainMenuItem
    self.menuLayout=layout
    self.sharedPulling=sharedPulling
    if layout=='Full' then
        mainMenuItem:setChildMenuItem('Profiles',LoadSettingsMenuItem.new(self.addon_settings,self.trustModeSettings,main_trust_settings,weapon_skill_settings,sub_trust_settings))
        mainMenuItem.buttonItems=L{
            ButtonItem.localized(player.main_job_name,i18n.resource('jobs','en',player.main_job_name)),
            ButtonItem.localized(player.sub_job_name,i18n.resource('jobs','en',player.sub_job_name)),
            ButtonItem.default('Skillchains',18),
            ButtonItem.localized('Profiles',i18n.translate('Button_Profiles')),
            ButtonItem.default('Commands',18),
            ButtonItem.default('Movement',18),
            ButtonItem.default('Config',18),
        }
        mainMenuItem:setChildMenuItem('Commands',require('ui/settings/menus/commands/CommandsMenuItem').new(self.commands))
    end

    self:reloadJobMenuItems()

    -- Movement (with Following, Recovery, Paths) is set in reloadJobMenuItems (Move2).
    mainMenuItem:setChildMenuItem('Skillchains',require('ui/settings/menus/skillchains/PartyChainMenuItem').new())

    return self.mainMenuItem
end

function TrustHud:reloadMainMenuItem()
    local showMenu = self.trustMenu:isVisible()

    self.trustMenu:closeAll()
    if self.mainMenuItem then
        self.mainMenuItem:destroy()
        self.mainMenuItem = nil
    end

    if showMenu then
        self.trustMenu:showMenu(self:getMainMenuItem())
    end
end

function TrustHud:getSettingsMenuItem(trust, trustSettings, trustSettingsMode, weaponSkillSettings, weaponSkillSettingsMode, trustModeSettings, jobNameShort)
    local viewSize = Frame.new(0, 0, 500, 500)
    local isSubjob = trustSettingsMode == state.SubTrustSettingsMode

    local DebuffSettingsMenuItem = require('ui/settings/menus/debuffs/DebuffSettingsMenuItem')

    local debuffSettingsItem = DebuffSettingsMenuItem.new(trust, trustSettings, trustSettingsMode, trustModeSettings)

    debuffSettingsItem:enableDirectAdd('Enemy')

    -- Modes
    local modeNames=L(T(state):keyset()):sort():filter(function(name)
        return MenuPreferences.layout()=='Full' or not require('settings/character_modes').owns(name)
    end)
    local modesMenuItem = ModesMenuItem.new(self.trustModeSettings, "View and change Trust modes.", modeNames, true, "modes")

    -- Settings
    -- Fork (Siphon1): jobs listed here get a short, curated modes menu of their own at the
    -- top instead of the full Modes list (A, 2026-12-08: SMN first, more jobs later).
    local curatedModesJob = jobNameShort == 'SMN'
    local menuItems = L{}
    if not isSubjob and not curatedModesJob and MenuPreferences.layout()=='Full' then
        menuItems:append(ButtonItem.localized('Modes',i18n.translate('Button_Modes')))
    end
    local childMenuItems = {
        Modes = not isSubjob and not curatedModesJob and modesMenuItem or nil,
        Debuffs = debuffSettingsItem,
    }

    if jobNameShort == 'GEO' then
        menuItems:append(ButtonItem.default('Geomancy', 18))
        local GeomancySettingsMenuItem = require('ui/settings/menus/buffs/GeomancySettingsMenuItem')
        childMenuItems.Geomancy = GeomancySettingsMenuItem.new(trust, trustSettings, trustSettingsMode, self.trustModeSettings, trustSettings:getSettings()[trustSettingsMode.value].Geomancy, trustSettings:getSettings()[trustSettingsMode.value].PartyBuffs)
    end

    if jobNameShort == 'SMN' then
        -- Fork (Siphon1): 'Blood Pacts' (which only held a Modes page) is now 'Summoning' and
        -- opens the modes editor directly. ui/settings/menus/buffs/BloodPactSettingsMenuItem.lua
        -- is no longer used (kept for its dormant Blood Pact: Ward picker).
        menuItems:append(ButtonItem.default('Summoning', 18))
        childMenuItems['Summoning'] = ModesMenuItem.new(self.trustModeSettings,
            "Summoner: avatar, Blood Pact: Wards and Elemental Siphon.",
            L{ 'AutoAssaultMode', 'AutoBuffMode', 'AutoAvatarMode', 'AutoAvatarMinMPMode',
               'AutoAvatarReplaceMode', 'AutoAvatarWardWaitMode', 'AutoSiphonMode', 'AutoRestoreManaMode' })
    end

    if jobNameShort == 'COR' then
        menuItems:append(ButtonItem.default('Rolls', 18))
        local RollSettingsMenuItem = require('ui/settings/menus/rolls/RollSettingsMenuItem')
        childMenuItems['Rolls'] = RollSettingsMenuItem.new(trustSettings, trustSettingsMode, trustModeSettings, trust)
    end

    if jobNameShort == 'PUP' then
        menuItems:append(ButtonItem.default('Automaton', 18))
        local AutomatonSettingsMenuItem = require('ui/settings/menus/attachments/AutomatonSettingsMenuItem')
        childMenuItems['Automaton'] = AutomatonSettingsMenuItem.new(trustSettings, trustSettingsMode, self.trustModeSettings)
    end

    if jobNameShort == 'BLU' then
        menuItems:append(ButtonItem.default('Blue Magic', 18))
        local BlueMagicSettingsMenuItem = require('ui/settings/menus/bluemagic/BlueMagicSettingsMenuItem')
        childMenuItems['Blue Magic'] = BlueMagicSettingsMenuItem.new(trustSettings, trustSettingsMode, true)
    end

    -- Add menu items only if the Trust has the appropriate role
    if trust:role_with_type("buffer") then
        menuItems:append(ButtonItem.localized('Buffs', i18n.translate('Button_Buffs')))
        childMenuItems.Buffs = self:getMenuItemForRole(trust:role_with_type("buffer"), weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
    end

    local debuffer = trust:role_with_type("debuffer")
    if debuffer then
        menuItems:append(ButtonItem.localized('Debuffs', i18n.translate('Button_Debuffs')))
    end

    if trust:role_with_type("singer") then
        -- Fork (Bard1, A 2026-12-11): Songs is the first entry of the Bard menu.
        menuItems:insert(1, ButtonItem.default('Songs', 18))
        childMenuItems.Songs = self:getMenuItemForRole(trust:role_with_type("singer"), weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
    end

    if trust:role_with_type("healer") then
        menuItems:append(ButtonItem.default('Healing', 18))
        childMenuItems.Healing = self:getMenuItemForRole(trust:role_with_type("healer"), weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
    end

    if trust:role_with_type("statusremover") then
        menuItems:append(ButtonItem.default('Ailments', 18))
        childMenuItems["Ailments"] = self:getMenuItemForRole(trust:role_with_type("statusremover"), weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
    end

    if trust:role_with_type("combatmode") then
        menuItems:append(ButtonItem.default('Combat', 18))
        childMenuItems.Combat = self:getMenuItemForRole(trust:role_with_type("combatmode"), weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
    end

    if not isSubjob then
        menuItems:append(ButtonItem.localized('Pulling', i18n.translate('Button_Pulling')))
        if trust:role_with_type("puller") then
            childMenuItems.Pulling = self:getMenuItemForRole(trust:role_with_type("puller"), weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
        elseif player.trust.sub_job and player.trust.sub_job:role_with_type('puller') then
            -- The only pulling entry remains usable when its active role belongs
            -- to the subjob. Route edits to that role's existing owner/profile.
            childMenuItems.Pulling = self:getMenuItemForRole(player.trust.sub_job:role_with_type('puller'),nil,nil,player.trust.sub_job,player.sub_job_name_short,viewSize,sub_trust_settings,state.SubTrustSettingsMode,trustModeSettings)
        else
            local PullSettingsMenuItem = require('ui/settings/menus/pulling/PullSettingsMenuItem')
            childMenuItems.Pulling = PullSettingsMenuItem.disabled("Configure pull settings from the other job's menu.")
        end
    end

    if childMenuItems.Pulling then
        local actions = childMenuItems.Pulling:getChildMenuItem("Actions")
        if actions then
            actions:enableDirectAdd('Enemy')
            -- Fork (Page2, A 2026-12-11): with shared pulling on, the job's Pulling holds
            -- only Actions, so it opens straight into the pull Actions list. Targets,
            -- exclusions, distance and the pulling modes are in the main menu's Pulling.
            if require('settings/shared_preferences').enabled() then
                childMenuItems.Pulling = actions
            end
        end
    end

    if trust:role_with_type("shooter") then
        menuItems:append(ButtonItem.default('Shooting', 18))
        childMenuItems.Shooting = self:getMenuItemForRole(trust:role_with_type("shooter"), weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
    end

    if trust:role_with_type("nuker") or trust:role_with_type("magicburster") then
        childMenuItems.Nukes = self:getMenuItemForRole(trust:role_with_type("nuker") or trust:role_with_type("magicburster"), weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
        menuItems:append(ButtonItem.localized('Nukes', i18n.translate('Button_Nukes')))
    end

    if trust:role_with_type("skillchainer") then
        menuItems:append(ButtonItem.localized('Weaponskills', i18n.translate('Button_Weaponskills')))
        childMenuItems.Weaponskills = self:getMenuItemForRole(trust:role_with_type("skillchainer"), weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
    end


    if not isSubjob then
        menuItems:append(ButtonItem.localized('Food', i18n.translate('Button_Food')))
        local FoodSettingsMenuItem = require('ui/settings/menus/buffs/FoodSettingsMenuItem')
        childMenuItems.Food = FoodSettingsMenuItem.new(trustSettings, trustSettingsMode, trustModeSettings)
    end
    if MenuPreferences.layout()=='Full' then
        if trust:role_with_type('follower') then
            menuItems:append(ButtonItem.localized('Following',i18n.translate('Button_Following')))
            childMenuItems.Following=self:getFollowerMenuItem(trust:role_with_type('follower'),trustModeSettings)
        end
        if trust:role_with_type('truster') then
            menuItems:append(ButtonItem.localized('Alter Egos',i18n.translate('Button_Alter_Egos')))
            childMenuItems['Alter Egos']=self:getTrusterMenuItem(trust:role_with_type('truster'))
        end
        if trust:role_with_type('pather') then
            menuItems:append(ButtonItem.localized('Paths',i18n.translate('Button_Paths')))
            childMenuItems.Paths=self:getPatherMenuItem(trust:role_with_type('pather'),trust:role_with_type('follower'))
        end
    end


    local EquipSetMenuItem = require('ui/views/inventory/equipment/EquipSetMenuItem')
    local EquipSet = require('cylibs/inventory/equipment/equip_set')
    local EquipmentSettingsMenuItem = require('ui/views/inventory/equipment/EquipmentSettingsMenuItem')

    --menuItems:append(ButtonItem.default('Equipment', 18))
    --childMenuItems.Equipment = EquipSetMenuItem.new(EquipSet.named('test_set') or player.party:get_player():get_current_equip_set())
    --childMenuItems.Equipment = EquipmentSettingsMenuItem.new()

    local jobName = res.jobs:with('ens', jobNameShort).en

    menuItems:append(ButtonItem.localized('Gambits', i18n.translate('Button_Gambits')))

    local customGambitsMenuItem = GambitSettingsMenuItem.new(trust, trustSettings, trustSettingsMode, self.trustModeSettings, 'GambitSettings')
    customGambitsMenuItem:setConfigKey("gambits")
    customGambitsMenuItem.titleText='Custom (local)'
    customGambitsMenuItem.getDescriptionText=function()
        return 'Only '..(trustSettings.playerName or 'this character')..' / '..jobNameShort..' / profile '..tostring(trustSettingsMode.value)..'. Checked before shared Job rules.'
    end

    childMenuItems.Gambits = MenuItem.new(L{
        ButtonItem.default(jobName, 18),
        ButtonItem.default('Custom', 18),
        ButtonItem.default('Reactions', 18),
    }, {
        Custom = customGambitsMenuItem,
        [jobName] = JobGambitSettingsMenuItem.new(trust, trustSettings, trustSettingsMode, self.trustModeSettings),
        Reactions = ReactionSettingsMenuItem.new(trust, trustSettings, trustSettingsMode, self.trustModeSettings),
    }, nil, "Gambits", "Job: shared across this installation. Custom: this character/profile only.")

    if not isSubjob and not curatedModesJob and MenuPreferences.layout()~='Full' then
        menuItems:append(ButtonItem.localized('Modes', i18n.translate('Button_Modes')))
    end
    local settingsMenuItem = MenuItem.new(menuItems, childMenuItems, nil, "Settings", "Configure Trust settings for skillchains, buffs, debuffs and more.")
    return settingsMenuItem
end

function TrustHud:getMenuItemForRole(role, weaponSkillSettings, weaponSkillSettingsMode, trust, jobNameShort, viewSize, trustSettings, trustSettingsMode, trustModeSettings)
    if role == nil then
        return nil
    end
    if role:get_type() == "buffer" then
        return self:getBufferMenuItem(trust, jobNameShort, trustSettings, trustSettingsMode, trustModeSettings)
    end
    if role:get_type() == "healer" then
        return self:getHealerMenuItem(trust, trustSettings, trustSettingsMode, trustModeSettings, jobNameShort)
    end
    if role:get_type() == "statusremover" then
        return self:getStatusRemoverMenuItem(trust, trustSettings, trustSettingsMode, trustModeSettings, jobNameShort)
    end
    if role:get_type() == "skillchainer" then
        return self:getSkillchainerMenuItem(weaponSkillSettings, weaponSkillSettingsMode, trustModeSettings, trust)
    end
    if role:get_type() == "puller" then
        return self:getPullerMenuItem(trust, jobNameShort, trustSettings, trustSettingsMode, trustModeSettings)
    end
    if role:get_type() == "singer" then
        return self:getSingerMenuItem(trust, trustSettings, trustSettingsMode, viewSize)
    end
    if role:get_type() == "nuker" or role:get_type() == "magicburster" then
        return self:getNukerMenuItem(trust, trustSettings, trustSettingsMode, trustModeSettings, jobNameShort)
    end
    if role:get_type() == "combatmode" then
        return self:getCombatModeMenuItem(trust, trustSettings, trustSettingsMode)
    end
    if role:get_type() == "shooter" then
        return self:getShooterMenuItem(trust, trustSettings, trustSettingsMode)
    end
    if role:get_type() == "follower" then
        return self:getFollowerMenuItem(role, trustModeSettings)
    end
    if role:get_type() == "pather" then
        return self:getPatherMenuItem(role, trust:role_with_type("follower"), viewSize)
    end
    if role:get_type() == "truster" then
        return self:getTrusterMenuItem(role)
    end
    return nil
end

function TrustHud:getBufferMenuItem(trust, jobNameShort, trustSettings, trustSettingsMode, trustModeSettings)
    local BuffSettingsMenuItem = require('ui/settings/menus/buffs/BuffSettingsMenuItem')
    local bufferSettingsMenuItem = BuffSettingsMenuItem.new(trust, trustSettings, trustSettingsMode, trustModeSettings)
    bufferSettingsMenuItem:enableDirectAdd('Self', nil, true)
    return bufferSettingsMenuItem
end

function TrustHud:getHealerMenuItem(trust, trustSettings, trustSettingsMode, trustModeSettings, jobNameShort)
    local HealerSettingsMenuItem = require('ui/settings/menus/healing/HealerSettingsMenuItem')
    local healerSettingsMenuItem = HealerSettingsMenuItem.new(trust, trustSettings, trustSettingsMode, trustModeSettings)
    healerSettingsMenuItem:enableDirectAdd(nil, 'Heals')
    return healerSettingsMenuItem
end

function TrustHud:getStatusRemoverMenuItem(trust, trustSettings, trustSettingsMode, trustModeSettings, jobNameShort)
    local StatusRemovalSettingsMenuItem = require('ui/settings/menus/healing/StatusRemovalSettingsMenuItem')
    local statusRemoverSettingsMenuItem = StatusRemovalSettingsMenuItem.new(trust, trustSettings, trustSettingsMode, trustModeSettings)
    statusRemoverSettingsMenuItem:enableDirectAdd(nil, 'Ailments')
    return statusRemoverSettingsMenuItem
end

function TrustHud:getSkillchainerMenuItem(weaponSkillSettings, weaponSkillSettingsMode, trustModeSettings, trust)
    local WeaponSkillSettingsMenuItem = require('ui/settings/menus/WeaponSkillSettingsMenuItem')
    local weaponSkillsSettingsMenuItem = WeaponSkillSettingsMenuItem.new(weaponSkillSettings, weaponSkillSettingsMode, trustModeSettings, trust)
    return weaponSkillsSettingsMenuItem
end

function TrustHud:getPullerMenuItem(trust, jobNameShort, trustSettings, trustSettingsMode, trustModeSettings)
    local PullSettingsMenuItem = require('ui/settings/menus/pulling/PullSettingsMenuItem')
    local pullerSettingsMenuItem = PullSettingsMenuItem.new(L{}, trust, jobNameShort, trustSettings, trustSettingsMode, trustModeSettings)
    return pullerSettingsMenuItem
end

function TrustHud:getCombatModeMenuItem(trust, trustSettings, trustSettingsMode)
    local CombatModeSettingsMenuItem = require('ui/settings/menus/CombatModeSettingsMenuItem')
    local combatModeSettingsMenuItem = CombatModeSettingsMenuItem.new(trustSettings, trustSettingsMode, self.trustModeSettings, trust:role_with_type("combatmode"))
    return combatModeSettingsMenuItem
end

function TrustHud:getShooterMenuItem(trust, trustSettings, trustSettingsMode)
    local ShooterSettingsMenuItem = require('ui/settings/menus/ShooterSettingsMenuItem')
    local shooterSettingsMenuItem = ShooterSettingsMenuItem.new(trustSettings, trustSettingsMode, self.trustModeSettings, trust:role_with_type("shooter"))
    return shooterSettingsMenuItem
end

function TrustHud:getSingerMenuItem(trust, trustSettings, trustSettingsMode)
    local SongSetsMenuItem = require('ui/settings/menus/songs/SongSetsMenuItem')
    local singerSettingsMenuItem = SongSetsMenuItem.new(trustSettings, trustSettingsMode, self.trustModeSettings, trust)
    return singerSettingsMenuItem
end

function TrustHud:getNukerMenuItem(trust, trustSettings, trustSettingsMode, trustModeSettings, jobNameShort)
    local NukeSettingsMenuItem = require('ui/settings/menus/nukes/NukeSettingsMenuItem')
    local nukerSettingsMenuItem = NukeSettingsMenuItem.new(trust, trustSettings, trustSettingsMode, trustModeSettings, self.addon_settings, jobNameShort)
    nukerSettingsMenuItem:enableDirectAdd('Enemy')
    return nukerSettingsMenuItem
end

function TrustHud:getFollowerMenuItem(role, trustModeSettings)
    local FollowSettingsMenuItem = require('ui/settings/menus/FollowSettingsMenuItem')
    return FollowSettingsMenuItem.new(role, trustModeSettings, self.addon_settings)
end

function TrustHud:getPatherMenuItem(role, follower)
    local PathSettingsMenuItem = require('ui/settings/menus/misc/PathSettingsMenuItem')
    return PathSettingsMenuItem.new(role, follower)
end

function TrustHud:getTrusterMenuItem(role)
    local AlterEgoSettingsMenuItem = require('ui/settings/menus/AlterEgoSettingsMenuItem')
    return AlterEgoSettingsMenuItem.new(role, self.trustModeSettings, self.addon_settings)
end

function TrustHud:getStatusMenuItem(trust)
    local statusMenuButtons = L{
        ButtonItem.default('Alliance', 18),
        ButtonItem.default('Targets', 18)
    }

    local AllianceSettingsMenuItem = require('ui/settings/menus/party/AllianceSettingsMenuItem')
    local PartyTargetsMenuItem = require('ui/settings/menus/PartyTargetsMenuItem')
    local targetsMenuItem = PartyTargetsMenuItem.new(self.party, function(view)
        return view
    end)
    targetsMenuItem.enabled = function()
        return self.party:get_targets():length() > 0, "No targets found."
    end

    local statusMenuItem = MenuItem.new(statusMenuButtons, {
        Alliance = AllianceSettingsMenuItem.new(player.alliance, trust),
        Targets = targetsMenuItem,
    }, nil, "Status", "View status of party members and enemies.")

    if trust.job.jobNameShort == 'BRD' then
        -- Bard
        local singerMenuItem = MenuItem.new(L{}, {},
        function()
            local SongStatusView = require('ui/views/SongStatusView')
            local singer = trust:role_with_type("singer")
            local singerView = SongStatusView.new(singer)
            return singerView
        end, "Songs", "View current songs on the player and party.")
        statusMenuItem:setChildMenuItem("Songs", singerMenuItem)
    end

    return statusMenuItem
end

function TrustHud:getMenuItems(trust, trustSettings, trustSettingsMode, weaponSkillSettings, weaponSkillSettingsMode, trustModeSettings, jobNameShort, jobName)
    local settingsMenuItem = self:getSettingsMenuItem(trust, trustSettings, trustSettingsMode, weaponSkillSettings, weaponSkillSettingsMode, trustModeSettings, jobNameShort)

    -- Debug
    local debugMenuItem = MenuItem.new(L{
        ButtonItem.default('Clear', 18)
    }, {},
    function()
        local DebugView = require('cylibs/actions/ui/debug_view')
        local debugView = DebugView.new(self.actionQueue)
        debugView:setShouldRequestFocus(false)
        return debugView
    end, "Debug", "View debug info.")

    -- Help
    local helpMenuItem = MenuItem.new(L{
        ButtonItem.default('Wiki', 18),
        ButtonItem.default('Commands', 18),
        ButtonItem.default('Multi-Boxing', 18),
        ButtonItem.default('Support', 18),
        ButtonItem.default('Debug', 18),
    }, {
        Wiki = MenuItem.action(function()
            windower.open_url(self.addon_settings:getSettings().help.wiki_base_url)
        end, "Wiki", "Learn more about Trust."),
        Commands = MenuItem.action(function()
            windower.open_url(self.addon_settings:getSettings().help.wiki_base_url..'/Commands')
            windower.send_command('trust commands')
        end, "Commands", "See a list of Trust commands."),
        ['Multi-Boxing'] = MenuItem.action(function()
            windower.open_url(self.addon_settings:getSettings().help.wiki_base_url..'/Multi-Boxing')
        end, "Multi-Boxing", "Learn more about multi-boxing with Trust."),
        Support = MenuItem.action(function()
            windower.open_url(self.addon_settings:getSettings().discord.channels.support)
        end, "Support", "Get help on Discord."),
        Debug = debugMenuItem,
    },
    nil, "Help", "Get help using Trust.")

    -- Main
    local mainMenuItem = MenuItem.new(L{
        ButtonItem.default('Status', 18),
        ButtonItem.default('Settings', 18),
        ButtonItem.default('Help', 18),
        ButtonItem.default('Donate', 18),
        ButtonItem.default('Discord', 18),
    }, {
        Settings = settingsMenuItem,
        Help = helpMenuItem,
        Donate = MenuItem.action(function()
            windower.open_url(self.addon_settings:getSettings().donate.url)
        end, "Donate", "Enjoying Trust? Show your support!"),
        Discord = MenuItem.action(function()
            windower.open_url(self.addon_settings:getSettings().discord.url)
        end, "Discord", "Need help? Join the Discord!")
    }, nil, jobName, "Settings for "..jobName..". Use the up, down, left, right, enter and escape keys to navigate the menu.")

    return mainMenuItem
end

function TrustHud:hitTest(x, y)
    return true
end

return TrustHud
