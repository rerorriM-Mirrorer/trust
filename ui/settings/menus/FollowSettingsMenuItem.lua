---------------------------
-- Following settings page.
-- Fork (Page1, A 2026-12-11): "Following" opens one page, like Combat: Follow Distance,
-- Fan Out, Pause for Spells and Abilities, then the Follow and Auto Zone modes at the
-- bottom. Changes save when you leave the page (menu save-on-exit, on by default);
-- Confirm only appears when save-on-exit is off. The separate Modes page is gone.
local BooleanConfigItem = require('ui/settings/editors/config/BooleanConfigItem')
local ButtonItem = require('cylibs/ui/collection_view/items/button_item')
local ConfigItem = require('ui/settings/editors/config/ConfigItem')
local MenuItem = require('cylibs/ui/menu/menu_item')
local MenuPreferences = require('cylibs/ui/menu/menu_preferences')
local ModesPage = require('ui/settings/menus/ModesPage')

local FollowSettingsMenuItem = setmetatable({}, {__index = MenuItem })
FollowSettingsMenuItem.__index = FollowSettingsMenuItem

FollowSettingsMenuItem.Modes = { 'AutoFollowMode', 'AutoZoneMode' }

local HELP = {
    distance = "How close to stay to the character you follow.",
    fan_out = "Spread out around the character you follow instead of lining up behind them.",
    auto_pause = "Stop following while casting spells or using abilities.",
}

function FollowSettingsMenuItem.rows()
    return L{
        ConfigItem.new('distance', 0.1, 18, 0.1, function(value) return string.format('%.1f yalms',value) end, "Follow Distance"),
        BooleanConfigItem.new('fan_out', 'Fan Out'),
        BooleanConfigItem.new('auto_pause', "Pause for Spells and Abilities")
    }
end

function FollowSettingsMenuItem.new(follower, trustModeSettings, addonSettings)
    local buttons = L{}
    if not MenuPreferences.get('save_on_exit') then
        buttons:append(ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')))
    end
    local self = setmetatable(MenuItem.new(buttons, {}, nil, "Following", "Follow settings and modes. Changes save when you leave."), FollowSettingsMenuItem)

    self.trustModeSettings = trustModeSettings
    self.addonSettings = addonSettings
    self.follower = follower

    self.contentViewConstructor = function(_, infoView, _)
        return self:makeEditor(infoView)
    end

    return self
end

-- Kept for callers that reloaded the old Modes child.
function FollowSettingsMenuItem:reloadSettings()
end

function FollowSettingsMenuItem:makeEditor(infoView)
    local addonSettings = self.addonSettings
    local rows = FollowSettingsMenuItem.rows()
    return ModesPage.editor({
        rows = rows,
        read = function()
            local follow = addonSettings:getSettings().follow
            return { distance = follow.distance, fan_out = follow.fan_out, auto_pause = follow.auto_pause }
        end,
        write = function(changed)
            local follow = addonSettings:getSettings().follow
            for key, value in pairs(changed) do follow[key] = value end
            return addonSettings:saveSettings(true)
        end,
        modes = FollowSettingsMenuItem.Modes,
        help = HELP,
        infoView = infoView,
    })
end

return FollowSettingsMenuItem
