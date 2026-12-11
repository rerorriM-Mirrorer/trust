local AssetManager = require('ui/themes/ffxi/FFXIAssetManager')
local BooleanConfigItem = require('ui/settings/editors/config/BooleanConfigItem')
local ButtonItem = require('cylibs/ui/collection_view/items/button_item')
local ConfigEditor = require('ui/settings/editors/config/ConfigEditor')
local ConfigItem = require('ui/settings/editors/config/ConfigItem')
local DisposeBag = require('cylibs/events/dispose_bag')
local FFXIPickerView = require('ui/themes/ffxi/FFXIPickerView')
local IndexPath = require('cylibs/ui/collection_view/index_path')
local MenuItem = require('cylibs/ui/menu/menu_item')
local MenuPreferences = require('cylibs/ui/menu/menu_preferences')
local ModesMenuItem = require('ui/settings/menus/ModesMenuItem')
local PickerConfigItem = require('ui/settings/editors/config/PickerConfigItem')
local MultiPickerConfigItem = require('ui/settings/editors/config/MultiPickerConfigItem')
local TextInputConfigItem = require('ui/settings/editors/config/TextInputConfigItem')
local ValueRelay = require('cylibs/events/value_relay')

local SongSetsMenuItem = setmetatable({}, {__index = MenuItem })
SongSetsMenuItem.__index = SongSetsMenuItem

-- Fork (Bard1, A 2026-12-11): Bard modes now sit at the bottom of the Config page
-- (the separate Modes button is gone). Song Set is chosen from the list itself.
SongSetsMenuItem.ConfigModes = { 'AutoSongMode', 'AutoClarionCallMode', 'AutoNitroMode', 'AutoPianissimoMode' }

-- Enter (DIK 28) on a song set opens its editor.
SongSetsMenuItem.ConfirmKey = 28

function SongSetsMenuItem.new(trustSettings, trustSettingsMode, trustModeSettings, trust)
    -- Fork (Bard1, A 2026-12-11): the list opens on the current set, moving the cursor
    -- makes that set current, and Confirm on a set opens its editor, so the Edit and
    -- Modes buttons are gone.
    local self = setmetatable(MenuItem.new(L{
        ButtonItem.default('Create', 18),
        ButtonItem.default('Delete', 18),
        ButtonItem.default('Config', 18),
        ButtonItem.default('Preview', 18),
        ButtonItem.localized("Gambits", i18n.translate("Button_Gambits"))
    }, {}, nil, "Song Sets", "Move to a set to use it. Confirm edits it."), SongSetsMenuItem)

    self.trust = trust
    self.trustSettings = trustSettings
    self.trustSettingsMode = trustSettingsMode
    self.trustModeSettings = trustModeSettings
    self.selectedSetName = ValueRelay.new(state.SongSet.value)
    self.disposeBag = DisposeBag.new()

    local SongSettingsMenuItem = require('ui/settings/menus/songs/SongSettingsMenuItem')
    self.editSetMenuItem = SongSettingsMenuItem.new(trustSettings, trustSettingsMode, trustModeSettings, state.SongSet.value, trust)

    self.selectedSetName:onValueChanged():addAction(function(_, newValue)
        self.editSetMenuItem:setSongSetName(newValue)
    end)

    -- Not a button any more (no setChildMenuItem, which would add one back): Confirm on
    -- a set in the list opens it.

    self.contentViewConstructor = function(_, _, showMenu)
        local songSets = trustSettings:getSettings()[trustSettingsMode.value].SongSettings.SongSets
        local songSetNames = L(T(songSets):keyset()):sort()

        local configItem = MultiPickerConfigItem.new("SongSets", L{ state.SongSet.value }, songSetNames, function(value)
            return tostring(value)
        end, "Song Sets", nil, function(_)
            return AssetManager.imageItemForSpell("Mage's Ballad")
        end)

        local songListEditor = FFXIPickerView.withConfig(configItem)
        songListEditor:setAllowsCursorSelection(false)

        songListEditor:setNeedsLayout()
        songListEditor:layoutIfNeeded()

        -- True while this code moves the check mark, so that isn't taken as a Confirm.
        local syncing = false
        local warned = false

        -- Make the set under the cursor the current song set (quietly) and move the
        -- check mark to it.
        local function useSet(indexPath, name)
            if state.SongSet.value ~= name then
                -- The old warning, once per visit to the list rather than on every move.
                if not warned then
                    addon_system_error("---== WARNING ==---- switching song sets with existing songs may cause a sing loop.")
                    warned = true
                end
                state.SongSet:set(name, true)
            end
            local delegate = songListEditor:getDelegate()
            if delegate.selectItemAtIndexPath and delegate.getSelectedIndexPaths then
                local selected = L(delegate:getSelectedIndexPaths())
                local already = false
                for path in selected:it() do
                    if path.section == indexPath.section and path.row == indexPath.row then already = true end
                end
                if not already then
                    syncing = true
                    local ok, err = pcall(function() delegate:selectItemAtIndexPath(indexPath) end)
                    syncing = false
                    if not ok then error(err) end
                end
            end
        end

        local function openEditor()
            local name = self.selectedSetName:getValue()
            if name and songSets[name] and showMenu then
                self.editSetMenuItem:setSongSetName(name)
                showMenu(self.editSetMenuItem)
                return true
            end
            return false
        end

        self.disposeBag:add(songListEditor:getDelegate():didMoveCursorToItemAtIndexPath():addAction(function(indexPath)
            local item = songListEditor:getDataSource():itemAtIndexPath(indexPath)
            if item then
                local name = item:getText() or 'Default'
                self.selectedSetName:setValue(name)
                if self.followCursor then
                    useSet(indexPath, name)
                end
            end
        end), songListEditor:getDelegate():didMoveCursorToItemAtIndexPath())

        -- A selection that this code didn't make (e.g. a mouse click) also opens the editor.
        self.disposeBag:add(songListEditor:getDelegate():didSelectItemAtIndexPath():addAction(function(indexPath)
            if syncing then return end
            local item = songListEditor:getDataSource():itemAtIndexPath(indexPath)
            if item then
                local name = item:getText() or 'Default'
                self.selectedSetName:setValue(name)
                useSet(indexPath, name)
                openEditor()
            end
        end), songListEditor:getDelegate():didSelectItemAtIndexPath())

        -- Confirm on the row under the cursor opens that set's editor. The picker would
        -- otherwise ignore Confirm on a row that is already checked.
        local baseKeyboardEvent = songListEditor.onKeyboardEvent
        songListEditor.onKeyboardEvent = function(view, key, pressed, flags, blocked)
            if pressed and not blocked and key == SongSetsMenuItem.ConfirmKey
                    and (not view.isVisible or view:isVisible()) then
                if openEditor() then return true end
            end
            return baseKeyboardEvent(view, key, pressed, flags, blocked)
        end

        -- Open on the current song set.
        self.followCursor = false
        for index, name in ipairs(songSetNames) do
            if name == state.SongSet.value then
                self.selectedSetName:setValue(name)
                songListEditor:getDelegate():setCursorIndexPath(IndexPath.new(1, index))
                break
            end
        end
        self.followCursor = true

        -- Fork (Bard2, A 2026-12-11): the cursor starts in the list (on the current set),
        -- not on the Create button, both when opening Songs and when coming back to it.
        songListEditor.focusOnOpen = true
        songListEditor.focusOnReturn = true

        self.songListEditor = songListEditor

        return songListEditor
    end

    self:reloadSettings()

    return self
end

function SongSetsMenuItem:destroy()
    MenuItem.destroy(self)

    self.disposeBag:destroy()
end

function SongSetsMenuItem:reloadSettings()
    self:setChildMenuItem("Create", self:getCreateSetMenuItem())
    self:setChildMenuItem("Delete", self:getDeleteSetMenuItem())
    self:setChildMenuItem("Preview", self:getPreviewSetMenuItem())
    self:setChildMenuItem("Config", self:getConfigMenuItem())
    self:setChildMenuItem("Gambits", self:getGambitsMenuItem())
end

function SongSetsMenuItem:getGambitsMenuItem()
    local gambitsMenuItem = MenuItem.new(L{
        ButtonItem.default("Confirm")
    }, {}, function(_, infoView)
        local FFXIClassicStyle = require('ui/themes/FFXI/FFXIClassicStyle')
        local FFXIPickerView = require('ui/themes/ffxi/FFXIPickerView')
        local GambitEditorStyle = require('ui/settings/menus/gambits/GambitEditorStyle')
        local IndexedItem = require('cylibs/ui/collection_view/indexed_item')

        local editorConfig = GambitEditorStyle.new(function(gambits)
            local configItem = MultiPickerConfigItem.new("Gambits", L{}, gambits, function(gambit)
                return gambit:tostring()
            end)
            return configItem
        end, FFXIClassicStyle.WindowSize.Editor.ConfigEditorExtraLarge, "Gambit", "Gambits")

        local currentGambits = singer_gambits

        local configItem = editorConfig:getConfigItem(currentGambits)

        local gambitSettingsEditor = FFXIPickerView.new(L{ configItem }, false, editorConfig:getViewSize())
        gambitSettingsEditor:setAllowsCursorSelection(true)

        gambitSettingsEditor:setNeedsLayout()
        gambitSettingsEditor:layoutIfNeeded()

        local itemsToUpdate = L{}
        for rowIndex = 1, gambitSettingsEditor:getDataSource():numberOfItemsInSection(1) do
            local indexPath = IndexPath.new(1, rowIndex)
            local item = gambitSettingsEditor:getDataSource():itemAtIndexPath(indexPath)
            item:setEnabled(currentGambits[rowIndex]:isEnabled() and currentGambits[rowIndex]:isValid())
            itemsToUpdate:append(IndexedItem.new(item, indexPath))
        end

        gambitSettingsEditor:getDataSource():updateItems(itemsToUpdate)

        gambitSettingsEditor:setNeedsLayout()
        gambitSettingsEditor:layoutIfNeeded()

        self.disposeBag:add(gambitSettingsEditor:getDelegate():didMoveCursorToItemAtIndexPath():addAction(function(indexPath)
            local selectedGambit = currentGambits[indexPath.row]
            if selectedGambit then
                infoView:setDescription(selectedGambit:tostring())
            end
        end), gambitSettingsEditor:getDelegate():didMoveCursorToItemAtIndexPath())

        self.disposeBag:add(gambitSettingsEditor:on_pick_items():addAction(function(_, selectedGambits)
            local singer = self.trust:role_with_type("singer")
            for gambit in selectedGambits:it() do
                local is_satisfied, target = singer:is_gambit_satisfied(gambit)
                if is_satisfied then
                    addon_system_message(string.format("%s satisified for %s.", gambit:tostring(), target:get_name()))
                else
                    addon_system_error(string.format("%s not satisified.", gambit:tostring()))
                    logger.error(string.format("%s not satisified.", gambit:tostring()))
                end
            end
        end), gambitSettingsEditor:on_pick_items())

        return gambitSettingsEditor
    end, "Gambits", "See gambits controlling singing behavior.")
    return gambitsMenuItem
end

function SongSetsMenuItem:getCreateSetMenuItem()
    local createSetMenuItem = MenuItem.new(L{
        ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')),
    }, {
        Confirm = MenuItem.action(function(menu)
            menu:showMenu(self)
        end)
    }, function(_)
        local configItems = L{
            TextInputConfigItem.new('SetName', 'NewSet', 'Set Name', function(_) return true  end)
        }

        local songSetConfigEditor = ConfigEditor.new(self.trustSettings, { SetName = '' }, configItems, nil, function(newSettings)
            local setName = newSettings.SetName
            if setName and setName:length() > 3 and setName:match("^[a-zA-Z]+$") ~= nil and not setName:find("%s") then
                return true
            end
            return false
        end)
        songSetConfigEditor:setShouldRequestFocus(true)

        self.disposeBag:add(songSetConfigEditor:onConfigChanged():addAction(function(newSettings, _)
            local newSet = T(self.trustSettings:getDefaultSettings().Default):clone().SongSettings.SongSets.Default
            if newSet then
                local songSets = self.trustSettings:getSettings()[self.trustSettingsMode.value].SongSettings.SongSets
                songSets[newSettings.SetName] = newSet

                self.trustSettings:saveSettings(true)

                addon_system_message("Created new song set named "..newSettings.SetName..".")
            end
        end), songSetConfigEditor:onConfigChanged())

        self.disposeBag:add(songSetConfigEditor:onConfigValidationError():addAction(function()
            addon_system_error("Song set names cannot contain spaces and must be at least 3 characters.")
        end), songSetConfigEditor:onConfigValidationError())

        return songSetConfigEditor
    end, "Song Sets", "Create a new song set.")
    return createSetMenuItem
end

function SongSetsMenuItem:getDeleteSetMenuItem()
    return MenuItem.action(function(menu)
        local songSets = self.trustSettings:getSettings()[self.trustSettingsMode.value].SongSettings.SongSets
        if L(T(songSets):keyset()):length() <= 1 then
            addon_system_error("Unable to delete the last set.")
            return
        end

        local deleted = self.selectedSetName:getValue()
        -- Fork (Bard1): the list's cursor is always on the current set now, so move the
        -- current set off the one being deleted first (Default when it's still there).
        if state.SongSet.value == deleted then
            local remaining = L(T(songSets):keyset()):filter(function(name) return name ~= deleted end):sort()
            local nextSet = remaining:contains('Default') and 'Default' or remaining[1]
            state.SongSet:set(nextSet, true)
            self.selectedSetName:setValue(nextSet)
        end
        songSets[deleted] = nil

        addon_system_message("Deleted song set named "..deleted..".")

        self.trustSettings:saveSettings(true)

        menu:showMenu(self)
    end, "Song Sets", "Delete the selected song set.", false, function()
        return self.selectedSetName:getValue() ~= nil and self.selectedSetName:getValue() ~= 'Default'
    end)
end

function SongSetsMenuItem:getPreviewSetMenuItem()
    local previewMenuItem = MenuItem.new(L{
        ButtonItem.default('Help', 18),
    }, {
        Help = MenuItem.action(function()
            windower.open_url(windower.trust.settings.get_addon_settings():getSettings().help.wiki_base_url..'/Singer')
        end)
    }, function(_, _)
        local SongListView = require('ui/views/SongListView')
        local singer = self.trust:role_with_type("singer")
        local songListView = SongListView.new(singer)
        return songListView
    end, "Songs", "View the merged list of songs for each job. May vary depending upon song duration.")
    return previewMenuItem
end

function SongSetsMenuItem:getConfigMenuItem()
    -- Fork (Bard1, A 2026-12-11): one page, like Combat: the song settings, then the Bard
    -- modes at the bottom. Changes save when you leave (menu save-on-exit, on by
    -- default); Confirm only appears when save-on-exit is off.
    local buttons = L{}
    if not MenuPreferences.get('save_on_exit') then
        buttons:append(ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')))
    end
    local songConfigMenuItem = MenuItem.new(buttons, {},
            function(_, infoView)
                return self:makeConfigEditor(infoView)
            end, "Config", "Song settings and Bard modes. Changes save when you leave.")
    return songConfigMenuItem
end

-- Builds the Config page. The editor edits one flat table (`view`); an owner adapter
-- writes song settings to the profile and changes only the modes that changed.
function SongSetsMenuItem:makeConfigEditor(infoView)
    local allSettings = T(self.trustSettings:getSettings())[self.trustSettingsMode.value]
    local songSettings = allSettings.SongSettings

    local SETTINGS = { 'ResingDuration', 'ResingMissingSongs', 'DummySongThreshold' }
    local view = {
        ResingDuration = songSettings.ResingDuration or 75,
        ResingMissingSongs = songSettings.ResingMissingSongs or false,
        DummySongThreshold = songSettings.DummySongThreshold or 2,
    }
    for _, name in ipairs(SongSetsMenuItem.ConfigModes) do
        view[name] = state[name] and state[name].value
    end

    local trustSettings = self.trustSettings
    local owner = {
        getSettings = function() return view end,
        saveSettings = function(_, ...)
            for _, name in ipairs(SongSetsMenuItem.ConfigModes) do
                if state[name] and view[name] ~= nil and state[name].value ~= view[name] then
                    handle_set(name, view[name])
                end
            end
            local changed = false
            for _, key in ipairs(SETTINGS) do
                if songSettings[key] ~= view[key] then
                    if key == 'DummySongThreshold' then
                        addon_system_error("---== WARNING ==---- changing the dummy song threshold can completely break singing if you don't know what you are doing.")
                    end
                    songSettings[key] = view[key]
                    changed = true
                end
            end
            if changed then return trustSettings:saveSettings(true) end
            return true
        end,
    }

    local configItems = L{
        ConfigItem.new('ResingDuration', 1, 180, 1, function(value) return value.."s" end, "Resing Threshold"),
        BooleanConfigItem.new('ResingMissingSongs', "Resing Missing Songs"),
        ConfigItem.new('DummySongThreshold', 2, 4, 1, function(value) return value end, "Dummy Song Threshold"),
    }
    local rowHelp = {
        function() return "Resing all songs when any song has less than "..view.ResingDuration.."s remaining." end,
        function() return "Resing missing songs onto party members using Pianissimo. May cause extra singing." end,
        function() return string.format("Sing dummy songs after the target has %d songs (without Clarion Call).", view.DummySongThreshold) end,
    }
    for _, name in ipairs(SongSetsMenuItem.ConfigModes) do
        local mode = state[name]
        if mode then
            configItems:append(PickerConfigItem.new(name, mode.value, L(mode:options()), nil, mode.description or name))
            rowHelp[#rowHelp + 1] = function()
                local value = state[name] and state[name].value
                local text = mode.get_description and value and mode:get_description(value)
                return (mode.description or name)..(text and (": "..text) or ".")
            end
        end
    end

    local songConfigEditor = ConfigEditor.new(owner, view, configItems, infoView, function(_)
        return true
    end)

    self.disposeBag:add(songConfigEditor:getDelegate():didMoveCursorToItemAtIndexPath():addAction(function(indexPath)
        if infoView then
            local help = rowHelp[indexPath.section]
            infoView:setDescription(help and help() or "Song settings and Bard modes.")
        end
    end), songConfigEditor:getDelegate():didMoveCursorToItemAtIndexPath())

    return songConfigEditor
end

function SongSetsMenuItem:getModesMenuItem()
    return ModesMenuItem.new(self.trustModeSettings, "Set modes for singing.",
            L{'AutoSongMode', 'AutoClarionCallMode', 'AutoNitroMode', 'AutoPianissimoMode', 'SongSet'})
end

function SongSetsMenuItem:getSelectedSetName()
    return self.songListEditor
end

return SongSetsMenuItem