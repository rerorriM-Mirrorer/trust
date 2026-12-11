local SongSlots = require('cylibs/entity/jobs/bard/song_slots')
local AssetManager = require('ui/themes/ffxi/FFXIAssetManager')
local ButtonItem = require('cylibs/ui/collection_view/items/button_item')
local ConfigEditor = require('ui/settings/editors/config/ConfigEditor')
local DisposeBag = require('cylibs/events/dispose_bag')
local FFXIFastPickerView = require('ui/themes/ffxi/FFXIFastPickerView')
local FFXIPickerView = require('ui/themes/ffxi/FFXIFastPickerView')
local IndexPath = require('cylibs/ui/collection_view/index_path')
local MenuItem = require('cylibs/ui/menu/menu_item')
local MenuPreferences = require('cylibs/ui/menu/menu_preferences')
local MultiPickerConfigItem = require('ui/settings/editors/config/MultiPickerConfigItem')
local PickerConfigItem = require('ui/settings/editors/config/PickerConfigItem')
local SongListView = require('ui/views/SongListView')
local SongValidator = require('cylibs/entity/jobs/bard/song_validator')

local SongSettingsMenuItem = setmetatable({}, {__index = MenuItem })
SongSettingsMenuItem.__index = SongSettingsMenuItem

-- Fork (Bard1, A 2026-12-11): rows are Song 1-5 first, then Dummy Songs at the bottom.
-- Before, Dummy Songs was row 1 and every song row was shifted down by one.
SongSettingsMenuItem.NumSongSlots = 5
SongSettingsMenuItem.DummySection = 6

-- Song slot (1-5) for a row of the editor, or nil for the Dummy Songs row.
function SongSettingsMenuItem.slotForSection(section)
    if section and section >= 1 and section <= SongSettingsMenuItem.NumSongSlots then
        return section
    end
    return nil
end

function SongSettingsMenuItem.new(trustSettings, trustSettingsMode, trustModeSettings, songSetName, trust)
    -- Fork (Bard1, A 2026-12-11): the page saves when you leave it (menu save-on-exit,
    -- on by default), so Confirm only appears when save-on-exit is off.
    -- Order (A 2026-12-11): Pianissimo, Marcato, Clear.
    local buttons = L{
        ButtonItem.default('Pianissimo'),
        ButtonItem.default('Marcato'),
        ButtonItem.default('Clear')
    }
    if not MenuPreferences.get('save_on_exit') then
        buttons:insert(1, ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')))
    end
    local self = setmetatable(MenuItem.new(buttons, {},
    nil, "Songs - "..songSetName, "Edit songs in this set. Changes save when you leave."), SongSettingsMenuItem)

    self.songSetName = songSetName
    self.selectedSongIndex = 1
    self.disposeBag = DisposeBag.new()

    self.contentViewConstructor = function(_, infoView, showMenu)
        local editedSetName = self.songSetName
        local songs = T(trustSettings:getSettings())[trustSettingsMode.value].SongSettings.SongSets[editedSetName].Songs
        local dummySongs = T(trustSettings:getSettings())[trustSettingsMode.value].SongSettings.DummySongs

        local allSongs = trust:get_job():get_spells(function(spell_id)
            local spell = res.spells[spell_id]
            return spell and spell.type == 'BardSong' and S{'Self'}:intersection(S(spell.targets)):length() > 0
        end):map(function(spell_id)
            return res.spells[spell_id].en
        end):sort()

        local songSettings = {
            DummySongs = L{} + SongSlots.active(dummySongs),
            Song1 = SongSlots.name(songs[1]),
            Song2 = SongSlots.name(songs[2]),
            Song3 = SongSlots.name(songs[3]),
            Song4 = SongSlots.name(songs[4]),
            Song5 = SongSlots.name(songs[5])
        }

        local getDescription = function(songNum, song)
            if song and type(song) == 'table' and song:get_job_abilities():contains('Marcato') then
                return string.format("Song %d (Marcato)", songNum)
            end
            return string.format("Song %d", songNum)
        end

        local dummySongsConfigItem = MultiPickerConfigItem.new('DummySongs', songSettings.DummySongs, allSongs:map(function(song_name) return Spell.new(song_name) end), function(dummySongs)
            if dummySongs:length() == 0 then return 'None' end
            return localization_util.commas(dummySongs:map(function(dummySong) return dummySong:get_name() end))
        end, "Dummy Songs")
        dummySongsConfigItem:setPickerTextFormat(function(song) return song:get_name() end)
        dummySongsConfigItem:setPickerTitle("Dummy Songs (shared across sets)")
        dummySongsConfigItem:setPickerDescription("Choose zero or more dummy songs. Clear all selections to skip dummy songs.")
        dummySongsConfigItem:setPickerValidator(function(newValue)
            local is_valid, error_message = trust:get_job():validate_songs(SongSlots.names(songs), newValue:map(function(s) return s:get_name() end))
            return is_valid, error_message
        end)
        dummySongsConfigItem:setNumItemsRequired(0, 3)
        local songChoices = L{'None'} + allSongs

        local configItems = L{
            PickerConfigItem.new('Song1', songSettings.Song1, songChoices, nil, getDescription(1, songs[1])),
            PickerConfigItem.new('Song2', songSettings.Song2, songChoices, nil, getDescription(2, songs[2])),
            PickerConfigItem.new('Song3', songSettings.Song3, songChoices, nil, getDescription(3, songs[3])),
            PickerConfigItem.new('Song4', songSettings.Song4, songChoices, nil, getDescription(4, songs[4])),
            PickerConfigItem.new('Song5', songSettings.Song5, songChoices, nil, getDescription(5, songs[5])),
            dummySongsConfigItem,
        }

        local songConfigEditor = ConfigEditor.new(self.trustSettings, songSettings, configItems, infoView, function(newSettings)
            local newSongNames = L{}
            for i = 1, SongSettingsMenuItem.NumSongSlots do
                newSongNames:append(newSettings['Song'..i] or 'None')
            end
            -- Fork (Bard1): check against the saved dummy list. The Dummy Songs picker
            -- writes that list itself (Dummy1), so the page copy can be older.
            local storedDummySongs = T(trustSettings:getSettings())[trustSettingsMode.value].SongSettings.DummySongs
            local dummyNames = L(SongSlots.active(storedDummySongs)):map(function(song) return SongSlots.name(song) end)
            local is_valid, error_message = trust:get_job():validate_songs(newSongNames, dummyNames)
            return is_valid, error_message
        end, showMenu, nil, "Songs - "..editedSetName)
        songConfigEditor:setTitle("Songs - "..editedSetName, songConfigEditor:getSize().width)
        songConfigEditor:setShouldRequestFocus(true)
        -- Fork (Bard1, A 2026-12-11): save when leaving instead of "explicit save required".
        -- Song picks already save as you make them (saveChoice below) and dummy songs save
        -- from their own picker, so leaving only re-applies the same song list once.
        if songConfigEditor.setSaveOnExit then
            songConfigEditor:setSaveOnExit(true, function() end)
        end

        self.disposeBag:add(songConfigEditor:getDelegate():didMoveCursorToItemAtIndexPath():addAction(function(indexPath)
            self.selectedSongIndex = indexPath.section
            local song
            local slot = SongSettingsMenuItem.slotForSection(self.selectedSongIndex)
            if slot then
                song = songs[slot]
            else
                song = dummySongs[1]
            end
            if type(song) == 'table' then
                if song:get_job_names():length() > 0 then
                    if song:get_job_names():equals(job_util.all_jobs()) then
                        infoView:setDescription("Use when: Ally job is any job")
                    else
                        infoView:setDescription("Use when: Ally job is "..localization_util.commas(song:get_job_names():sort(), "or"))
                    end
                else
                    infoView:setDescription("Use when: Never (no jobs selected)")
                end
            end
        end), songConfigEditor:getDelegate():didMoveCursorToItemAtIndexPath())

        self.disposeBag:add(songConfigEditor:onConfigChanged():addAction(function(newSettings, oldSettings)
            local songs = T(trustSettings:getSettings())[trustSettingsMode.value].SongSettings.SongSets[editedSetName].Songs
            for i = 1, 5 do
                local newSongName = newSettings["Song"..i]
                if SongSlots.name(songs[i]) ~= newSongName or songs[i] == nil then
                    local abilities = type(songs[i]) == 'table' and songs[i]:get_job_abilities() or L{}
                    songs[i] = newSongName == 'None' and 'None' or Spell.new(newSongName, abilities, job_util.all_jobs())
                end
            end
            -- Fork (Dummy1): dummy songs are written only by the Dummy Songs picker
            -- (writeDummySongs); the page save no longer touches them, so it can't
            -- put back an older list.
            trustSettings:saveSettings(true)
        end), songConfigEditor:onConfigChanged())

        self.disposeBag:add(songConfigEditor:onConfigValidationError():addAction(function(errorMessage)
            errorMessage = errorMessage or "Choose distinct non-empty songs. Dummy songs must give different buffs."
            addon_system_error(errorMessage)
        end), songConfigEditor:onConfigValidationError())

        -- Fork (Dummy1, A 2026-12-11): the songs you confirm in the Dummy Songs picker are
        -- written to the settings directly. Before, this re-read the whole page and its
        -- save never reached the file; the page's own Confirm save then rewrote the old
        -- dummy list (A's save trace: one explicit "applying", two writes, no picker write).
        local function writeDummySongs(picked)
            local SaveTrace = require('cylibs/ui/menu/menu_save_trace')
            local stored = trustSettings:getSettings()[trustSettingsMode.value].SongSettings.DummySongs
            local names = L{}
            for song in L(picked):it() do
                if type(song) == 'table' and song.get_name then names:append(song:get_name()) end
            end
            local valid, message = trust:get_job():validate_songs(SongSlots.names(songs), names)
            if not valid then
                addon_system_error(message or "Dummy songs must give different buffs than your songs.")
                return false
            end
            stored:clear()
            for name in names:it() do stored:append(Spell.new(name, L{}, job_util.all_jobs())) end
            -- Keep the page's own copy in step, so its Confirm writes the same list.
            songSettings.DummySongs:clear()
            for song in stored:it() do songSettings.DummySongs:append(song) end
            if SaveTrace.record then
                local plain = {}
                for name in names:it() do plain[#plain + 1] = name end
                SaveTrace.record('dummy-songs-write', { songs = #plain > 0 and table.concat(plain, ', ') or 'none' })
            end
            trustSettings:saveSettings(true)
            return true
        end

        -- Confirmed picker choices save the entire current draft together.
        local saveChoice = function()
            local draft = songConfigEditor:readDraft()
            local valid, message = songConfigEditor.validator(draft)
            if valid then
                -- Keep editor focus while applying the same writer as Confirm.
                songConfigEditor:onConfigChanged():trigger(draft, songSettings)
            else
                songConfigEditor:onConfigValidationError():trigger(message)
            end
        end
        dummySongsConfigItem:setOnConfirm(function(picked) writeDummySongs(picked or L{}) end)
        self.disposeBag:add(songConfigEditor:onConfigItemChanged():addAction(saveChoice), songConfigEditor:onConfigItemChanged())

        self.songEditor = songConfigEditor
        self.selectedSongIndex = self.reopenSongIndex or 1
        if self.reopenSongIndex then
            songConfigEditor:getDelegate():setCursorIndexPath(IndexPath.new(self.reopenSongIndex, 1))
            self.reopenSongIndex = nil
        end

        return songConfigEditor
    end

    self.trustSettings = trustSettings
    self.trustSettingsMode = trustSettingsMode
    self.trustModeSettings = trustModeSettings
    self.trust = trust
    self.songSettings = T(trustSettings:getSettings())[trustSettingsMode.value].SongSettings
    self.songValidator = SongValidator.new(trust:role_with_type("singer"), action_queue)

    self:reloadSettings()

    return self
end

function SongSettingsMenuItem:destroy()
    MenuItem.destroy(self)

    self.disposeBag:destroy()
end

function SongSettingsMenuItem:reloadSettings()
    self:setChildMenuItem("Marcato", self:getMarcatoMenuItem())
    self:setChildMenuItem("Pianissimo", self:getPianissmoSongsMenuItem())
    self:setChildMenuItem("Clear", self:getClearSongMenuItem())
end

function SongSettingsMenuItem:getJobsMenuItem()
    local editJobsMenuItem = MenuItem.new(L{
        ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')),
        ButtonItem.default('Clear All'),
        ButtonItem.default('Select All'),
    }, {}, function(_, _)
        local songs = T(self.trustSettings:getSettings())[self.trustSettingsMode.value].SongSettings.SongSets[self.songSetName].Songs

        local configItem = MultiPickerConfigItem.new("Jobs", songs[SongSettingsMenuItem.slotForSection(self.selectedSongIndex)]:get_job_names(), job_util.all_jobs(), function(jobNameShort)
            return i18n.resource('jobs', 'ens', jobNameShort)
        end)

        local jobsPickerView = FFXIPickerView.new(configItem)

        self.disposeBag:add(jobsPickerView:on_pick_items():addAction(function(_, newJobNames)
            if newJobNames:length() > 0 then
                local song = songs[SongSettingsMenuItem.slotForSection(self.selectedSongIndex)]

                local jobNames = song:get_job_names()
                jobNames:clear()

                for jobName in newJobNames:it() do
                    jobNames:append(jobName)
                end

                self.trustSettings:saveSettings(true)
                addon_system_message("Updated jobs for "..song:get_localized_name()..".")
            else
                addon_system_error("Choose at least 1 job.")
            end
        end), jobsPickerView:on_pick_items())

        return jobsPickerView
    end, "Songs", "Choose jobs to maintain this song on.")

    editJobsMenuItem.enabled = function()
        local slot = SongSettingsMenuItem.slotForSection(self.selectedSongIndex)
        return slot ~= nil and type(self.trustSettings:getSettings()[self.trustSettingsMode.value].SongSettings.SongSets[self.songSetName].Songs[slot]) == 'table'
    end

    return editJobsMenuItem
end

function SongSettingsMenuItem:getPianissmoSongsMenuItem()
    local addPianissimoSongMenuItem = MenuItem.new(L{
        ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')),
    }, {}, function(_, _)
        local allSongs = self.trust:get_job():get_spells(function(spellId)
            local spell = res.spells[spellId]
            return spell and spell.type == 'BardSong' and S{'Self'}:intersection(S(spell.targets)):length() > 0
        end):map(function(spellId) return Spell.new(res.spells[spellId].en) end)

        local configItem = MultiPickerConfigItem.new("Pianissimo", L{}, allSongs, function(spell)
            return spell:get_localized_name()
        end, "Pianissimo", nil, function(spell)
            return AssetManager.imageItemForSpell(spell:get_name())
        end)
        configItem:setNumItemsRequired(1, 1)

        local chooseSongsView = FFXIFastPickerView.new(configItem)
        chooseSongsView:setAllowsCursorSelection(true)

        self.disposeBag:add(chooseSongsView:on_pick_items():addAction(function(_, selectedSongs)
            if selectedSongs:length() > 0 then
                local newSongs = selectedSongs:map(function(song)
                    return Spell.new(song:get_name(), L{ 'Pianissimo' }, L{})
                end):compact_map()

                local songs = T(self.trustSettings:getSettings())[self.trustSettingsMode.value].SongSettings.SongSets[self.songSetName].PianissimoSongs
                songs = songs:extend(newSongs)

                self.trustSettings:saveSettings(true)
                addon_message(260, '('..windower.ffxi.get_player().name..') '.."Alright, I've updated my songs!")

                local num_ballads = songs:filter(function(song)
                    return song:get_status().en == 'Ballad'
                end):length()
                if num_ballads >= 2 then
                    addon_system_error("Multiple ballads might result in a song loop due to its low duration. Consider adding ballad as a main song instead.")
                end
            end
        end), chooseSongsView:on_pick_items())

        return chooseSongsView
    end, "Pianissimo", "Add a new pianissimo song.")

    local editJobsMenuItem = MenuItem.new(L{
        ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')),
        ButtonItem.default('Clear All'),
    }, {}, function(_, _)
        local songs = T(self.trustSettings:getSettings())[self.trustSettingsMode.value].SongSettings.SongSets[self.songSetName].PianissimoSongs
        -- Fork (A 2026-12-11): Jobs with no Pianissimo song selected (or none at all) crashed
        -- here ("attempt to index field '?'"); the button is now disabled then, and this guards too.
        local selectedSong = self.selectedPianissimoSongIndex and songs[self.selectedPianissimoSongIndex]
        if type(selectedSong) ~= 'table' then
            addon_system_error("Add or select a Pianissimo song first.")
            return nil
        end

        local configItem = MultiPickerConfigItem.new("Jobs", selectedSong:get_job_names(), job_util.all_jobs(), function(jobNameShort)
            return i18n.resource('jobs', 'ens', jobNameShort)
        end)

        local jobsPickerView = FFXIPickerView.new(configItem)

        self.disposeBag:add(jobsPickerView:on_pick_items():addAction(function(_, newJobNames)
            if newJobNames:length() > 0 then
                local song = T(self.trustSettings:getSettings())[self.trustSettingsMode.value].SongSettings.SongSets[self.songSetName].PianissimoSongs[self.selectedPianissimoSongIndex]

                local jobNames = song:get_job_names()
                jobNames:clear()

                for jobName in newJobNames:it() do
                    jobNames:append(jobName)
                end

                self.trustSettings:saveSettings(true)
                addon_message(260, '('..windower.ffxi.get_player().name..') '.."Alright, I'll only pianissimo this song on these jobs!")
            end
        end), jobsPickerView:on_pick_items())

        return jobsPickerView
    end, "Pianissimo", "Choose jobs to pianissimo this song on.")

    editJobsMenuItem.enabled = function()
        local songs = T(self.trustSettings:getSettings())[self.trustSettingsMode.value].SongSettings.SongSets[self.songSetName].PianissimoSongs
        return self.selectedPianissimoSongIndex ~= nil and type(songs[self.selectedPianissimoSongIndex]) == 'table'
    end

    local editPianissimoSongsMenuItem = MenuItem.new(L{
        ButtonItem.default('Add'),
        ButtonItem.default('Remove'),
        ButtonItem.default('Jobs'),
    }, {
        Add = addPianissimoSongMenuItem,
        Jobs = editJobsMenuItem,
    }, function(_, infoView)
        local songs = T(self.trustSettings:getSettings())[self.trustSettingsMode.value].SongSettings.SongSets[self.songSetName].PianissimoSongs

        local configItem = MultiPickerConfigItem.new("Pianissimo", L{}, songs, function(spell)
            return spell:get_localized_name()
        end, "Pianissimo", nil, function(spell)
            return AssetManager.imageItemForSpell(spell:get_name())
        end, function(song)
            if song:get_job_names():length() > 0 then
                return "Use when: Ally job is "..localization_util.commas(song:get_job_names(), "or")
            else
                return "Use when: Never (no jobs selected)"
            end
        end)
        configItem:setNumItemsRequired(1, 1)

        local pianissimoSongsView = FFXIPickerView.new(configItem)
        pianissimoSongsView:setAllowsCursorSelection(true)

        self.disposeBag:add(pianissimoSongsView:getDelegate():didSelectItemAtIndexPath():addAction(function(indexPath)
            self.selectedPianissimoSongIndex = indexPath.row
        end), pianissimoSongsView:getDelegate():didSelectItemAtIndexPath())

        if pianissimoSongsView:getDataSource():numberOfItemsInSection(1) > 0 then
            pianissimoSongsView:getDelegate():selectItemAtIndexPath(IndexPath.new(1, 1))
        end

        return pianissimoSongsView
    end, "Pianissimo", "Choose pianissimo songs.")

    editPianissimoSongsMenuItem:setChildMenuItem("Remove", MenuItem.action(function(menu)
        if self.selectedPianissimoSongIndex then
            local songs = T(self.trustSettings:getSettings())[self.trustSettingsMode.value].SongSettings.SongSets[self.songSetName].PianissimoSongs
            songs:remove(self.selectedPianissimoSongIndex)

            self.trustSettings:saveSettings(true)
            addon_message(260, '('..windower.ffxi.get_player().name..') '.."Alright, I've updated my songs!")

            self.selectedPianissimoSongIndex = nil

            menu:showMenu(editPianissimoSongsMenuItem)
        end
    end))

    addPianissimoSongMenuItem:setChildMenuItem("Confirm", MenuItem.action(function(menu)
        menu:showMenu(editPianissimoSongsMenuItem)
    end))

    return editPianissimoSongsMenuItem
end

function SongSettingsMenuItem:getMarcatoMenuItem()
    return MenuItem.action(function(menu)
        local songs = T(self.trustSettings:getSettings())[self.trustSettingsMode.value].SongSettings.SongSets[self.songSetName].Songs
        local slot = SongSettingsMenuItem.slotForSection(self.selectedSongIndex)
        if slot and type(songs[slot]) == 'table' then
            for song in songs:it() do
                if type(song) == 'table' then song:set_job_abilities(L{}) end
            end
            songs[slot]:set_job_abilities(L{ "Marcato" })

            self.trustSettings:saveSettings(true)

            menu:showMenu(self)
        end
    end)
end

function SongSettingsMenuItem:getClearSongMenuItem()
    return MenuItem.action(function(menu)
        local index = SongSettingsMenuItem.slotForSection(self.selectedSongIndex)
        if not index or not self.songEditor then return end
        local draft = self.songEditor:readDraft()
        draft['Song'..index] = 'None'
        local valid, message = self.songEditor.validator(draft)
        if not valid then addon_system_error(message);return end
        self.songEditor:onConfigChanged():trigger(draft)
        self.reopenSongIndex = index
        menu:showMenu(self)
    end, "Songs", "Clear only the selected song slot.", false, function()
        return SongSettingsMenuItem.slotForSection(self.selectedSongIndex) ~= nil
    end)
end

function SongSettingsMenuItem:getDiagnosticsMenuItem()
    local debugMenuItem = MenuItem.action(function()
        if not addon_enabled:getValue() then
            addon_system_error("Trust must be enabled to perform this action.")
            return
        end
        self.songValidator:validate()
    end, "Songs", "Run diagnostics to debug issues with songs.")
    local diagnosticMenuItem = MenuItem.new(L{
        ButtonItem.default('Help', 18),
    }, {
        --Debug = debugMenuItem
        Help = MenuItem.action(function()
            windower.open_url(windower.trust.settings.get_addon_settings():getSettings().help.wiki_base_url..'/Singer')
        end)
    }, function(_, _)
        local singer = self.trust:role_with_type("singer")
        local songListView = SongListView.new(singer)
        return songListView
    end, "Songs", "View the merged list of songs for each job. May vary depending upon song duration.")
    return diagnosticMenuItem
end

function SongSettingsMenuItem:setSongSetName(songSetName)
    self.songSetName = songSetName
    self.titleText = "Songs - "..songSetName
end

return SongSettingsMenuItem