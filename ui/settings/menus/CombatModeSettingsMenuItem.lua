---------------------------
-- Combat settings page.
-- Fork (Combat1, A 2026-12-11): "Combat" opens one page straight away instead of a
-- Config / Modes pair: Auto Engage Mode, Combat Positioning Mode, Combat Distance,
-- Mirror Distance, Engage Distance. Changes save when you leave the page (menu
-- save-on-exit, on by default); Confirm only appears when save-on-exit is off.
-- "Measure from body edges" and Move Priority live in the Movement menu (Move1).
local ButtonItem = require('cylibs/ui/collection_view/items/button_item')
local ConfigEditor = require('ui/settings/editors/config/ConfigEditor')
local ConfigItem = require('ui/settings/editors/config/ConfigItem')
local DisposeBag = require('cylibs/events/dispose_bag')
local MenuItem = require('cylibs/ui/menu/menu_item')
local MenuPreferences = require('cylibs/ui/menu/menu_preferences')
local PickerConfigItem = require('ui/settings/editors/config/PickerConfigItem')

local CombatModeSettingsMenuItem = setmetatable({}, {__index = MenuItem })
CombatModeSettingsMenuItem.__index = CombatModeSettingsMenuItem

-- Reset values (A 2026-12-11: Combat Distance 0, Engage Distance 30).
CombatModeSettingsMenuItem.Defaults = { Distance = 0, MirrorDistance = 0.5, EngageDistance = 30 }

local MODES = { 'AutoEngageMode', 'CombatMode' }
local DISTANCES = { 'Distance', 'MirrorDistance', 'EngageDistance' }

local ROW_HELP = {
    "Auto Engage Mode: when to engage on your own.",
    "Combat Positioning Mode: Auto keeps Combat Distance from the enemy; Mirror stays near the party member you assist; Flank goes opposite whoever the enemy is attacking.",
    "Distance from the enemy when engaged and positioning is Auto or Flank (body edge to body edge unless that is off in Movement).",
    "Distance from the party member you assist when positioning is Mirror (body edge to body edge unless that is off in Movement).",
    "Farthest enemy to engage when Auto Engage Mode is Always.",
}

function CombatModeSettingsMenuItem.new(trustSettings, trustSettingsMode, trustModeSettings, combat_mode)
    local buttons = L{ ButtonItem.default('Reset', 18) }
    if not MenuPreferences.get('save_on_exit') then
        buttons:insert(1, ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')))
    end
    local self = setmetatable(MenuItem.new(buttons, {}, nil, "Combat", "Engaging and where to stand in battle. Changes save when you leave."), CombatModeSettingsMenuItem)

    self.disposeBag = DisposeBag.new()
    self.trustSettings = trustSettings
    self.trustSettingsMode = trustSettingsMode
    self.trustModeSettings = trustModeSettings
    self.combat_mode = combat_mode
    self.editor = nil

    self.contentViewConstructor = function(_, infoView)
        return self:makeEditor(infoView)
    end

    self:setChildMenuItem('Reset', MenuItem.action(function(menu)
        local combatSettings = self:getCombatSettings()
        for key, value in pairs(CombatModeSettingsMenuItem.Defaults) do combatSettings[key] = value end
        self.trustSettings:saveSettings(true)
        addon_message(260, '('..windower.ffxi.get_player().name..') '.."Combat distances reset.")
        menu:showMenu(self)
    end, "Combat", "Reset Combat Distance 0, Mirror Distance 0.5 and Engage Distance 30. Modes stay as they are."))

    return self
end

function CombatModeSettingsMenuItem:destroy()
    MenuItem.destroy(self)
    self.disposeBag:destroy()
end

function CombatModeSettingsMenuItem:getCombatSettings()
    return T(self.trustSettings:getSettings())[self.trustSettingsMode.value].CombatSettings
end

-- Kept for callers that reloaded the old Config/Modes children.
function CombatModeSettingsMenuItem:reloadSettings()
end

function CombatModeSettingsMenuItem:makeEditor(infoView)
    local combatSettings = self:getCombatSettings()
    for key, value in pairs(CombatModeSettingsMenuItem.Defaults) do
        if combatSettings[key] == nil then combatSettings[key] = value end
    end

    -- One table for the page: two modes plus three distances.
    local view = {}
    for _, name in ipairs(MODES) do view[name] = state[name] and state[name].value end
    for _, key in ipairs(DISTANCES) do view[key] = combatSettings[key] end

    local trustSettings = self.trustSettings
    local owner = {
        getSettings = function() return view end,
        saveSettings = function(_, ...)
            for _, name in ipairs(MODES) do
                if state[name] and view[name] ~= nil and state[name].value ~= view[name] then
                    handle_set(name, view[name])
                end
            end
            local changed = false
            for _, key in ipairs(DISTANCES) do
                if combatSettings[key] ~= view[key] then combatSettings[key] = view[key]; changed = true end
            end
            if changed then return trustSettings:saveSettings(true) end
            return true
        end,
    }

    local function picker(name)
        local mode = state[name]
        if not mode then return nil end
        local label = name == 'CombatMode' and 'Combat Positioning Mode' or (mode.description or name)
        return PickerConfigItem.new(name, mode.value, L(mode:options()), nil, label)
    end

    local configItems = L{
        picker('AutoEngageMode'),
        picker('CombatMode'),
        ConfigItem.new('Distance', 0, 30.0, 0.1, function(value) return value.." yalms" end, "Combat Distance"),
        ConfigItem.new('MirrorDistance', 0.2, 10, 0.1, function(value) return value.." yalms" end, "Mirror Distance"),
        ConfigItem.new('EngageDistance', 5, 30, 1, function(value) return value.." yalms" end, "Engage Distance"),
    }:compact_map()

    local editor = ConfigEditor.new(owner, view, configItems, infoView)
    self.editor = editor

    self.disposeBag:add(editor:getDelegate():didMoveCursorToItemAtIndexPath():addAction(function(indexPath)
        if infoView and ROW_HELP[indexPath.section] then
            infoView:setDescription(ROW_HELP[indexPath.section])
        end
    end), editor:getDelegate():didMoveCursorToItemAtIndexPath())

    return editor
end

return CombatModeSettingsMenuItem
