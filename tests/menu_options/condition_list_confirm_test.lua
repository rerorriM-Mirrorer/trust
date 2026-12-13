-- Host test for List4 (A 2026-12-11): the Conditions list opens with the cursor on the
-- first condition, has no Edit button, and Confirm on a condition opens its edit screen
-- (or says why it can't); coming back lands on the same condition.
local list_methods = {}
local list_mt = { __index = list_methods }
function L(values) return setmetatable(values or {}, list_mt) end
function S(values) return values or {} end
function T(values) return values or {} end
function list_methods:append(value) self[#self + 1] = value end
function list_methods:length() return #self end
function list_methods:it()
    local index = 0
    return function() index = index + 1; return self[index] end
end
function list_methods:map(f) local r = L{}; for v in self:it() do r:append(f(v)) end; return r end
function list_methods:filter(p) local r = L{}; for v in self:it() do if p(v) then r:append(v) end end; return r end
function list_methods:sort() return self end
function list_methods:firstWhere(p) for v in self:it() do if p(v) then return v end end end

local file = assert(io.open('ui/settings/menus/gambits/GambitConditionSettingsMenuItem.lua'))
local source = file:read('*a'); file:close()
for name in source:gmatch("require%('([^']+)'%)") do package.loaded[name] = package.loaded[name] or {} end

local function button(text) return { getTextItem = function() return { text = text, getText = function() return text end } end } end
package.loaded['cylibs/ui/collection_view/items/button_item'] = { default = button, localized = button }
package.loaded['cylibs/ui/menu/menu_item'] = nil
local MenuItem = dofile('cylibs/ui/menu/menu_item.lua')
package.loaded['cylibs/ui/menu/menu_item'] = MenuItem
package.loaded['cylibs/ui/collection_view/index_path'].new = function(section, row) return { section = section, row = row } end
package.loaded['cylibs/events/dispose_bag'].new = function() return { add = function() end, destroy = function() end } end
package.loaded['ui/settings/editors/config/MultiPickerConfigItem'].new = function() return {} end
package.loaded['ui/themes/FFXI/FFXIClassicStyle'].WindowSize = { Editor = { ConfigEditor = { width = 100 } } }
package.loaded['cylibs/ui/style/text_style'].Default = {}
Condition = { TargetType = { AllTargets = L{ 'Self' } } }
NotCondition = { __type = 'NotCondition' }
i18n = { translate = function(k) return k end }
local messages = {}
function addon_system_message(text) messages[#messages + 1] = text end

local cursor, focusRequested, scrolled
local view = {
    setShouldRequestFocus = function() end, setAllowsCursorSelection = function() end,
    setNeedsLayout = function() end, layoutIfNeeded = function() end,
    isVisible = function() return true end,
    scrollRowIntoView = function(_, row) scrolled = row end,
}
view.getDelegate = function() return {
    setCursorIndexPath = function(_, p) cursor = p end,
    getCursorIndexPath = function() return cursor end,
} end
view.onKeyboardEvent = function() return 'base' end
package.loaded['ui/themes/ffxi/FFXIPickerView'].withConfig = function() return view end

local function condition(editable, configCount)
    local c = { is_editable = function() return editable end,
        get_config_items = function() return L(configCount > 0 and { {} } or {}) end,
        tostring = function() return 'c' end }
    return { getCondition = function() return c end, is_editable = function() return editable end,
        getTargetType = function() return 'Self' end, tostring = function() return 'c' end }
end
local conditions = L{ condition(true, 1), condition(false, 0), condition(true, 0) }

local M = dofile('ui/settings/menus/gambits/GambitConditionSettingsMenuItem.lua')
M.getEditableConditionClasses = function() return { keyset = function() return {} end } end
local item = M.new({}, nil, function() return true end)
item:setConditions(function() return conditions end)

local buttons = {}
for b in item:getButtonItems():it() do buttons[#buttons + 1] = b:getTextItem().text end
assert(table.concat(buttons, ',') == 'Add,Remove,Invert', table.concat(buttons, ','))
assert(not item:getChildMenuItem('Edit') and item.editConditionMenuItem, 'edit screen kept off the buttons')

local shown
local function showMenu(menuItem) shown = menuItem end
assert(item.contentViewConstructor(nil, nil, showMenu) == view)
assert(cursor.row == 1 and view.focusOnOpen and view.focusOnReturn, 'cursor on the first condition')

-- Confirm on an editable condition opens its edit screen.
assert(view:onKeyboardEvent(M.ConfirmKey, true, 0, false) == true and shown == item.editConditionMenuItem)
-- A condition Trust made: no edit screen, a reason in chat.
shown = nil; cursor = { section = 1, row = 2 }
assert(view:onKeyboardEvent(28, true, 0, false) == true and shown == nil)
assert(messages[#messages]:find('Trust sets this condition'), messages[#messages])
-- Nothing to set: says so.
cursor = { section = 1, row = 3 }
assert(view:onKeyboardEvent(28, true, 0, false) == true and messages[#messages]:find('no settings'))
-- Other keys keep the list's own handling.
assert(view:onKeyboardEvent(200, true, 0, false) == 'base')

-- Back from condition 1's edit screen: on condition 1; then a fresh open is back on 1.
cursor = { section = 1, row = 1 }
view:onKeyboardEvent(28, true, 0, false)
conditions:append(condition(true, 1)); cursor = { section = 1, row = 4 }
view:onKeyboardEvent(28, true, 0, false)
item.contentViewConstructor(nil, nil, showMenu)
assert(cursor.row == 4 and scrolled == 4, 'returns to the edited condition')
item.contentViewConstructor(nil, nil, showMenu)
assert(cursor.row == 1)

-- An empty list leaves the cursor on Add (no focus flags).
conditions = L{}
view.focusOnOpen, view.focusOnReturn, cursor = nil, nil, nil
item.contentViewConstructor(nil, nil, showMenu)
assert(cursor == nil and not view.focusOnOpen)
assert(view:onKeyboardEvent(28, true, 0, false) == 'base')

print('PASS condition_list_confirm_test 14')

-- List5 (A 2026-12-13): Escape in a condition's options goes back to the list in one press;
-- with save-on-exit on, a changed condition is saved first (not when unchanged or off).
do
    local prefs = { save_on_exit = true }
    package.loaded['cylibs/ui/menu/menu_preferences'] = { get = function(k) return prefs[k] end }
    package.loaded['cylibs/ui/menu/editor_values'] = { equal = function(a, b) return a == b end }
    local confirmed, resigned, editor = 0, 0, nil
    package.loaded['ui/settings/editors/config/ConfigEditor'] = { new = function()
        editor = { setSaveOnExit = function() end, exitBaseline = 'same', draft = 'same', valid = true,
            readDraft = function(e) return e.draft end,
            onConfirmClick = function(e) confirmed = confirmed + 1; return e.valid end,
            resignFocus = function() resigned = resigned + 1 end,
            onKeyboardEvent = function() return 'base' end }
        return editor
    end }
    local M2 = dofile('ui/settings/menus/gambits/GambitConditionSettingsMenuItem.lua')
    M2.getEditableConditionClasses = function() return { keyset = function() return {} end } end
    local item2 = M2.new({}, nil, function() return true end)
    local conds = L{ condition(true, 1) }
    item2:setConditions(function() return conds end)
    item2.contentViewConstructor(nil, nil, function() end)
    cursor = { section = 1, row = 1 }
    local back
    local function show(m) back = m end
    item2.editConditionMenuItem.contentViewConstructor(nil, nil, show)
    assert(editor:onKeyboardEvent(M2.EscapeKey, true, 0, false) == true and back == item2 and confirmed == 0 and resigned == 1, 'unchanged: straight back')
    editor.draft = 'changed'; back = nil
    assert(editor:onKeyboardEvent(1, true, 0, false) == true and confirmed == 1 and back == item2, 'changed: saved, then back')
    editor.valid = false; back = nil
    assert(editor:onKeyboardEvent(1, true, 0, false) == true and back == nil, 'invalid: stays to fix it')
    prefs.save_on_exit = false; editor.valid = true
    assert(editor:onKeyboardEvent(1, true, 0, false) == true and confirmed == 2 and back == item2, 'save-on-exit off: back without saving')
    assert(editor:onKeyboardEvent(28, true, 0, false) == 'base', 'other keys unchanged')
    print('PASS condition_list_confirm_test List5 5')
end
