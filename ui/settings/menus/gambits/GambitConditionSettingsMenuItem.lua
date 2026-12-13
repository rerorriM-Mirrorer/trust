local ButtonItem = require('cylibs/ui/collection_view/items/button_item')
local ConfigEditor = require('ui/settings/editors/config/ConfigEditor')
local DisposeBag = require('cylibs/events/dispose_bag')
local EditorValues = require('cylibs/ui/menu/editor_values')
local MenuPreferences = require('cylibs/ui/menu/menu_preferences')
local FFXIFastPickerView = require('ui/themes/ffxi/FFXIFastPickerView')
local IndexPath = require('cylibs/ui/collection_view/index_path')
local FFXIClassicStyle = require('ui/themes/FFXI/FFXIClassicStyle')
local FFXIPickerView = require('ui/themes/ffxi/FFXIPickerView')
local Frame = require('cylibs/ui/views/frame')
local MenuItem = require('cylibs/ui/menu/menu_item')
local MultiPickerConfigItem = require('ui/settings/editors/config/MultiPickerConfigItem')
local TextStyle = require('cylibs/ui/style/text_style')

local GambitConditionSettingsMenuItem = setmetatable({}, {__index = MenuItem })
GambitConditionSettingsMenuItem.__index = GambitConditionSettingsMenuItem

-- Enter / controller Confirm (DIK 28) on a listed condition opens its edit screen (List4).
GambitConditionSettingsMenuItem.ConfirmKey = 28
-- Escape / controller Circle (DIK 1) in a condition's options returns to the list (List5).
GambitConditionSettingsMenuItem.EscapeKey = 1

function GambitConditionSettingsMenuItem.new(trustSettings, parentMenuItem, enabled, conditionTypeFilter)
    conditionTypeFilter = conditionTypeFilter or function(_)
        return true
    end

    local self = setmetatable(MenuItem.new(L{
        ButtonItem.default('Add', 18),
        ButtonItem.default('Remove', 18),
        ButtonItem.default('Invert', 18),
        -- Fork (List4, A 2026-12-11): no Edit button; Confirm on a condition edits it.
    }, {}, nil, "Conditions", "Edit conditions.", true, enabled), GambitConditionSettingsMenuItem)

    self.trustSettings = trustSettings
    self.targetTypes = Condition.TargetType.AllTargets
    self.editableConditionClasses = self:getEditableConditionClasses()
    for key, value in pairs(self.editableConditionClasses) do
        if not conditionTypeFilter(key) then
            self.editableConditionClasses:delete(value)
        end
    end

    self.dispose_bag = DisposeBag.new()

    self.contentViewConstructor = function(_, infoView, showMenu)
        self.conditionPickerItems = L(self.editableConditionClasses:keyset()):filter(function(c)
            local conditionClass = self:getFileForCondition(c)
            return L(self.targetTypes:intersection(conditionClass.valid_targets())):length() > 0
        end):sort(function(c1, c2)
            c1 = self:getFileForCondition(c1).description()
            c2 = self:getFileForCondition(c2).description()
            return c1 < c2
        end)

        local conditions = self:getConditions()
        local configItem = MultiPickerConfigItem.new("Conditions", conditions:length() > 0 and L{ conditions[1] } or L{}, conditions, function(condition)
            local description = string.format("%s: %s", condition:getTargetType(), condition:tostring())
            return description, condition:is_editable()
        end, "Conditions", nil, nil, function(condition)
            local description = condition:tostring()
            return description, condition:is_editable()
        end)

        -- Fork (Edit2, A 2026-12-11): opened from a gambit list, the box carries an
        -- "Ability -> Target" label. (List4: the cursor now starts in the list.)
        local boxTitle = self.boxTitle and self.boxTitle() or nil
        local editConditionsView
        if boxTitle then
            local viewSize = FFXIClassicStyle.WindowSize.Editor.ConfigEditor
            editConditionsView = FFXIPickerView.new(L{ configItem }, false, viewSize, "", nil, nil, TextStyle.Default.TextSmall)
            local background = editConditionsView:getBackgroundImageView()
            if background and background.setTitle then
                background:setTitle(boxTitle, Frame.new(0, 0, viewSize.width, 0))
                background:setNeedsLayout()
                background:layoutIfNeeded()
            end
        else
            editConditionsView = FFXIPickerView.withConfig(L{ configItem }, false, FFXIClassicStyle.WindowSize.Editor.ConfigEditor, TextStyle.Default.TextSmall)
        end
        editConditionsView:setShouldRequestFocus(conditions:length() > 0)
        editConditionsView:setAllowsCursorSelection(true)

        -- Fork (List2, A 2026-12-11: "the Conditions list doesn't fill its box"): lay the
        -- list out once now that it has its full size, as the Gambits and Song Sets lists
        -- do. ScrollView decides which rows are clipped from the row positions of the
        -- previous layout, so without this pass rows below the first layout's height
        -- stayed hidden until the list was scrolled.
        editConditionsView:setNeedsLayout()
        editConditionsView:layoutIfNeeded()

        self.editConditionsView = editConditionsView

        -- Fork (List4, A 2026-12-11): the cursor starts on the first condition (Test28
        -- left it nowhere, so Edit had no condition to work on). Coming back from a
        -- condition's edit screen lands on that condition again. An empty list leaves
        -- the cursor on Add. Menu:showMenu and the Escape path read these flags.
        if conditions:length() > 0 then
            local row = self.returnRow
            self.returnRow = nil
            if not row or row < 1 or row > conditions:length() then row = 1 end
            editConditionsView:getDelegate():setCursorIndexPath(IndexPath.new(1, row))
            if row > 1 and editConditionsView.scrollRowIntoView then
                editConditionsView:scrollRowIntoView(row)
            end
            editConditionsView.focusOnOpen = true
            editConditionsView.focusOnReturn = true
        end

        -- Fork (List4): Confirm on a condition opens its edit screen (the Edit button is
        -- gone). A condition Trust made, or one with nothing to set, says why instead.
        local baseKeyboardEvent = editConditionsView.onKeyboardEvent
        editConditionsView.onKeyboardEvent = function(view, key, pressed, flags, blocked)
            if pressed and not blocked and key == GambitConditionSettingsMenuItem.ConfirmKey and showMenu
                    and (not view.isVisible or view:isVisible()) then
                local cursor = view:getDelegate():getCursorIndexPath()
                if cursor and self:getConditions()[cursor.row] then
                    local editItem = self.editConditionMenuItem
                    local enabled, reason = editItem:isEnabled()
                    if enabled then
                        self.returnRow = cursor.row
                        showMenu(editItem)
                    else
                        addon_system_message(reason or "This condition can't be edited.")
                    end
                    return true
                end
            end
            return baseKeyboardEvent(view, key, pressed, flags, blocked)
        end

        if self.addedConditionRow then
            local indexPath = IndexPath.new(1, self.addedConditionRow)
            self.addedConditionRow = nil
            editConditionsView:layoutIfNeeded()
            local bottom = editConditionsView:getContentSize().height + editConditionsView:getPadding().bottom
                - editConditionsView:getSize().height
            editConditionsView:setContentOffset(editConditionsView:getContentOffset().x, math.min(0, -bottom))
            editConditionsView:getDelegate():setCursorIndexPath(indexPath)
            editConditionsView:getDelegate():selectItemAtIndexPath(indexPath)
        end

        return editConditionsView
    end

    self:reloadSettings(parentMenuItem or self)

    return self
end

function GambitConditionSettingsMenuItem:destroy()
    MenuItem.destroy(self)

    self.dispose_bag:destroy()
end

function GambitConditionSettingsMenuItem:reloadSettings(parentMenuItem)
    self:setChildMenuItem("Add", self:getAddConditionMenuItem(parentMenuItem))
    self:setChildMenuItem("Remove", self:getRemoveConditionMenuItem())
    -- Fork (List4): the edit screen is reached by Confirm on a condition, not a button.
    self.editConditionMenuItem = self:getEditConditionMenuItem()
    self:setChildMenuItem("Invert", self:getInvertConditionMenuItem())
end

function GambitConditionSettingsMenuItem:getAddConditionMenuItem(parentMenuItem)
    local targetTypes = L(self.targetTypes)

    local targetButtonItems = targetTypes:map(function(targetType)
        return ButtonItem.default(targetType, 18)
    end)

    local getAddConditionMenuItem = function(targetType)
        local addConditionsMenuItem = MenuItem.new(L{
            ButtonItem.localized('Filter', i18n.translate('Button_Filter')),
        }, {}, function(_, _, showMenu)
            local configItem = MultiPickerConfigItem.new("Conditions", L{}, self:getConditionItemsForTarget(targetType), function(conditionType)
                return self:getFileForCondition(conditionType).description()
            end)
            configItem:setNumItemsRequired(1, 1)

            local chooseConditionView = FFXIFastPickerView.new(configItem, FFXIClassicStyle.WindowSize.Editor.ConfigEditor)
            chooseConditionView:setPickOnSelect(true)
            chooseConditionView:getDisposeBag():add(chooseConditionView:on_pick_items():addAction(function(_, selected)
                if not selected[1] then return end
                local conditionClass = self:getFileForCondition(selected[1])
                local condition = GambitCondition.new(conditionClass.new(), targetType)
                local conditions = self:getConditions()
                conditions:append(condition)

                local saved, err = self.trustSettings:saveSettings(true)
                if saved == false then
                    conditions:remove(conditions:length())
                    addon_system_error(err or "Unable to save condition.")
                    return
                end

                for row, current in ipairs(self:getConditions()) do
                    if rawequal(current, condition) then
                        self.addedConditionRow = row
                        break
                    end
                end
                showMenu(parentMenuItem)
            end), chooseConditionView:on_pick_items())
            return chooseConditionView
        end, "Conditions", string.format("Add a new condition for %s.", targetType))
        return addConditionsMenuItem
    end

    if targetTypes:length() > 1 then
        local targetsMenuItem = MenuItem.new(targetButtonItems, {}, nil, "Conditions", "Add a new condition.")
        for targetType in targetTypes:it() do
            targetsMenuItem:setChildMenuItem(targetType, getAddConditionMenuItem(targetType))
        end
        return targetsMenuItem
    else
        return getAddConditionMenuItem(targetTypes[1])
    end
end

function GambitConditionSettingsMenuItem:getEditConditionMenuItem()
    local editConditionMenuItem = MenuItem.new(L{
        ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')),
    }, L{}, function(_, infoView, showMenu)
        local selectedCondition = self:getSelectedCondition():getCondition()
        if selectedCondition.__type == NotCondition.__type then
            selectedCondition = selectedCondition.conditions[1]
        end
        local conditionConfigEditor = ConfigEditor.new(self.trustSettings, selectedCondition, selectedCondition:get_config_items(), infoView, nil, showMenu)
        conditionConfigEditor:setSaveOnExit(false)
        conditionConfigEditor.focusOnOpen = true
        -- Fork (List5, A 2026-12-13): Escape/Circle in the condition's options goes straight
        -- back to the Conditions list (one press, not via the Confirm button). With "Save
        -- options on exit" on, a changed condition is saved first; if it doesn't validate,
        -- you stay to fix it. With it off, changes are left unsaved, as before.
        local baseKeyboardEvent = conditionConfigEditor.onKeyboardEvent
        conditionConfigEditor.onKeyboardEvent = function(editor, key, pressed, flags, blocked, keyName)
            if pressed and not blocked and key == GambitConditionSettingsMenuItem.EscapeKey and showMenu then
                if MenuPreferences.get('save_on_exit')
                        and not EditorValues.equal(editor:readDraft(), editor.exitBaseline)
                        and not editor:onConfirmClick() then
                    return true
                end
                editor:resignFocus()
                showMenu(self)
                return true
            end
            return baseKeyboardEvent(editor, key, pressed, flags, blocked, keyName)
        end
        return conditionConfigEditor
    end, "Conditions", "Edit the selected condition.", false, function()
        -- Fork (List4): say why a condition can't be edited.
        local selected = self:getSelectedCondition()
        local selectedCondition = selected and selected:getCondition()
        if not selectedCondition then
            return false, "No condition selected."
        end
        if not selectedCondition:is_editable() then
            return false, "Trust sets this condition for this list; it can't be edited."
        end
        local inner = selectedCondition
        if inner.__type == NotCondition.__type and inner.conditions then
            inner = inner.conditions[1]
        end
        if inner:get_config_items():length() == 0 then
            return false, "This condition has no settings to edit. Invert or Remove still work."
        end
        return true
    end)
    return editConditionMenuItem
end

function GambitConditionSettingsMenuItem:getRemoveConditionMenuItem()
    return MenuItem.action(function()
        local selectedIndexPath = self.editConditionsView:getDelegate():getCursorIndexPath()
        if selectedIndexPath then
            local item = self.editConditionsView:getDataSource():itemAtIndexPath(selectedIndexPath)
            if item then
                self:getConditions():remove(selectedIndexPath.row)

                self.editConditionsView:getDataSource():removeItem(selectedIndexPath)

                --addon_system_message("You have unsaved changes.")

                self.trustSettings:saveSettings(true)

                --if self.gambitSettingsEditor:getDataSource():numberOfItemsInSection(1) > 0 then
                --    self.selectedGambit = currentGambits[1]
                --    self.gambitSettingsEditor:getDelegate():selectItemAtIndexPath(IndexPath.new(1, 1))
                --end
            end
        end
    end, "Conditions", "Remove the selected condition.", false, function()
        local selectedCondition = self:getSelectedCondition()
        return selectedCondition and selectedCondition:is_editable()
    end)
end

function GambitConditionSettingsMenuItem:getInvertConditionMenuItem()
    local invertConditionMenuItem = MenuItem.new(L{}, L{}, function(menuArgs, _)
        local selected = self:getSelectedCondition()
        local selectedCondition = selected and selected:getCondition()
        if selectedCondition then
            local editedCondition
            if selectedCondition.__type == NotCondition.__type then
                editedCondition = selectedCondition.conditions[1]
            else
                editedCondition = NotCondition.new(L{ selectedCondition })
            end
            self:getSelectedCondition().condition = editedCondition
            --self:getSelectedCondition().targetType = self:getS
            --self.conditions[self.editConditionsView:getDelegate():getCursorIndexPath().row] = GambitCondition.new(editedCondition, self:getSelectedCondition():getTargetType())

            -- Fork (List1): keep the inverted condition in view.
            if self.editConditionsView.reloadKeepingPosition then
                self.editConditionsView:reloadKeepingPosition()
            else
                self.editConditionsView:reload()
            end

            self.trustSettings:saveSettings(true)
        end
    end, "Conditions", "Invert the selected condition logic.", false, function()
        local selectedCondition = self:getSelectedCondition()
        return selectedCondition and selectedCondition:is_editable()
    end)
    return invertConditionMenuItem
end

function GambitConditionSettingsMenuItem:getSelectedCondition()
    if not self.editConditionsView then return nil end
    local cursorIndexPath = self.editConditionsView:getDelegate():getCursorIndexPath()
    if cursorIndexPath then
        return self:getConditions()[cursorIndexPath.row]
    end
    return nil
end

---
-- Gets the list of conditions. Always returns the live list when a getter has
-- been supplied via setConditions, so callers and internal mutations operate
-- on the gambit's current conditions reference.
--
-- @treturn list List of conditions.
--
function GambitConditionSettingsMenuItem:getConditions()
    if self._conditionsGetter then
        return self._conditionsGetter()
    end
    return self.conditions
end

---
-- Sets the list of target types.
--
-- @tparam list List of target types.
--
function GambitConditionSettingsMenuItem:setTargetTypes(targetTypes)
    self.targetTypes = targetTypes or Condition.TargetType.AllTargets
    self:setChildMenuItem("Add", self:getAddConditionMenuItem(self))
end

---
-- Fork (Edit2): sets a function returning the label drawn on the Conditions box
-- (e.g. "Cure IV -> Ally"), or nil for no label.
--
function GambitConditionSettingsMenuItem:setBoxTitle(boxTitle)
    self.boxTitle = boxTitle
end

---
-- Gets the list of target types.
--
-- @treturn list List of target types.
--
function GambitConditionSettingsMenuItem:getTargetTypes()
    return self.targetTypes
end

---
-- Sets the list of conditions, or a getter function that returns the live list.
-- Passing a function lets the menu re-read the list on every operation, so it
-- stays in sync if the owning gambit's conditions field is reassigned (e.g. by
-- a role's set_gambit_settings reload after a save).
--
-- @tparam list|function List of conditions, or a function returning one.
--
function GambitConditionSettingsMenuItem:setConditions(conditions)
    if type(conditions) == 'function' then
        self._conditionsGetter = conditions
    else
        self._conditionsGetter = nil
        self.conditions = conditions
    end
end

function GambitConditionSettingsMenuItem:getFileForCondition(conditionClass)
    return require('cylibs/conditions/'..self.editableConditionClasses[conditionClass])
end

function GambitConditionSettingsMenuItem:getEditableConditionClasses()
    return T{
        [IdleCondition.__type] = "idle",
        [InBattleCondition.__type] = "in_battle",
        [GainDebuffCondition.__type] = "gain_debuff",
        [HasBuffsCondition.__type] = "has_buffs",
        [HasDebuffCondition.__type] = "has_debuff",
        [MaxHitPointsPercentCondition.__type] = "max_hpp",
        [MinHitPointsPercentCondition.__type] = "min_hpp",
        [HitPointsPercentRangeCondition.__type] = "hpp_range",
        [MeleeAccuracyCondition.__type] = "melee_accuracy",
        [MinManaPointsCondition.__type] = "min_mp",
        [MaxManaPointsPercentCondition.__type] = "max_mpp",
        [MinManaPointsPercentCondition.__type] = "min_mpp",
        [MaxTacticalPointsCondition.__type] = "max_tp",
        [MinTacticalPointsCondition.__type] = "min_tp",
        [MaxDistanceCondition.__type] = "max_distance",
        [HasBuffCondition.__type] = "has_buff_condition",
        [ZoneCondition.__type] = "zone",
        [MainJobCondition.__type] = "main_job",
        [SubJobCondition.__type] = "sub_job",
        [JobCondition.__type] = "job",
        [ReadyAbilityCondition.__type] = "ready_ability",
        [FinishAbilityCondition.__type] = "finish_ability",
        [HasRunesCondition.__type] = "has_runes",
        [EnemiesNearbyCondition.__type] = "enemies_nearby",
        [ModeCondition.__type] = "mode",
        [PetHitPointsPercentCondition.__type] = "pet_hpp",
        [PetTacticalPointsCondition.__type] = "pet_tp",
        [HasPetCondition.__type] = "has_pet",
        [NumResistsCondition.__type] = "num_resists",
        [SkillchainPropertyCondition.__type] = "skillchain_property",
        [HasDazeCondition.__type] = "has_daze",
        [HasRaiseCondition.__type] = "has_raise",
        [TargetNameCondition.__type] = "target_name",
        [CombatSkillsCondition.__type] = "combat_skills",
        [StrategemCountCondition.__type] = "strategem_count",
        [IsAlterEgoCondition.__type] = "is_alter_ego",
        [ReadyChargesCondition.__type] = "ready_charges",
        [ItemCountCondition.__type] = "item_count",
        [SkillchainWindowCondition.__type] = "skillchain_window",
        [SkillchainStepCondition.__type] = "skillchain_step",
        [InTownCondition.__type] = "in_town",
        [BeginCastCondition.__type] = "begin_cast",
        [HasCumulativeMagicEffectCondition.__type] = "has_cumulative_magic_effect",
        [StatusCondition.__type] = "status",
        [ActionCondition.__type] = "action",
        [PetStatusCondition.__type] = "pet_status",
        [HasSongsCondition.__type] = "has_songs",
        [ClusterHitPointsPercentRangeCondition.__type] = "cluster_hpp_range",
        [PartyHasMainJobCondition.__type] = "party_has_main_job",
        [PartyHppRangeCondition.__type] = "party_hpp_range",
        [PartyMemberCountCondition.__type] = "party_member_count",
        [SkillchainAbilityCondition.__type] = "skillchain_ability",
        [HasKeyItemsCondition.__type] = "has_key_items"
    }
end

function GambitConditionSettingsMenuItem:getConditionItemsForTarget(targetType)
    local conditionPickerItems = L(self.editableConditionClasses:keyset()):filter(function(c)
        local conditionClass = self:getFileForCondition(c)
        return L(S{ targetType }:intersection(conditionClass.valid_targets())):length() > 0
    end):sort(function(c1, c2)
        c1 = self:getFileForCondition(c1).description()
        c2 = self:getFileForCondition(c2).description()
        return c1 < c2
    end)
    return conditionPickerItems
end

return GambitConditionSettingsMenuItem
