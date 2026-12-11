-- Host test for List3/Edit2 (A 2026-12-11): gambit-style lists open with the cursor on
-- the first entry, have no Edit button, and Confirm on an entry opens its Conditions
-- window ("Ability -> Target" box, cursor on Add, Tags button for the full editor).
local list_methods = {}
local list_mt = { __index = list_methods }
function L(values) return setmetatable(values or {}, list_mt) end
function S(values) return values or {} end
function list_methods:append(value) self[#self + 1] = value end
function list_methods:length() return #self end
function list_methods:it()
    local index = 0
    return function() index = index + 1; return self[index] end
end
function list_methods:filter(predicate)
    local result = L{}
    for item in self:it() do if predicate(item) then result:append(item) end end
    return result
end
function list_methods:firstWhere(predicate)
    for item in self:it() do if predicate(item) then return item end end
end
function list_methods:contains(value)
    return self:firstWhere(function(item) return item == value end) ~= nil
end
function class(value) return getmetatable(value) == list_mt and 'List' or type(value) end

local function stub_dependencies(path)
    local file = assert(io.open(path))
    local source = file:read('*a')
    file:close()
    for name in source:gmatch("require%('([^']+)'%)") do
        package.loaded[name] = package.loaded[name] or {}
    end
end

local menu_path = 'ui/settings/menus/gambits/GambitSettingsMenuItem.lua'
stub_dependencies(menu_path)

-- Real MenuItem with a text-only ButtonItem.
local function button(text) return { getTextItem = function() return { text = text, getText = function() return text end } end } end
package.loaded['cylibs/ui/collection_view/items/button_item'] = { default = button, localized = button }
package.loaded['cylibs/ui/menu/menu_item'] = nil
local MenuItem = dofile('cylibs/ui/menu/menu_item.lua')
package.loaded['cylibs/ui/menu/menu_item'] = MenuItem
local function buttonTexts(item)
    local result = {}
    for b in item:getButtonItems():it() do result[#result + 1] = b:getTextItem().text end
    return table.concat(result, ',')
end

package.loaded['cylibs/gambits/gambit_target'].TargetType = { Self = 'Self', Ally = 'Ally', Enemy = 'Enemy' }
package.loaded['cylibs/ui/collection_view/index_path'].new = function(section, row) return { section = section, row = row } end
Condition = { TargetType = { Self = 'Self', Ally = 'Ally', Enemy = 'Enemy' } }
i18n = { translate = function(key) return key end }
local function event()
    return { addAction = function(self, action) self.action = action; return action end,
        trigger = function(self, ...) if self.action then return self.action(...) end end,
        removeAllActions = function() end }
end
package.loaded['cylibs/events/Luvent'].newEvent = event
package.loaded['cylibs/events/dispose_bag'].new = function() return { add = function() end, destroy = function() end } end
package.loaded['ui/settings/menus/gambits/GambitEditorStyle'].Permissions = { Conditions = 'Conditions', New = 'New' }
package.loaded['ui/settings/menus/gambits/GambitLibraryMenuItem'].new = function() return nil end
package.loaded['ui/settings/menus/ModesMenuItem'].new = function() return MenuItem.new(L{}, {}, nil, 'Modes') end

-- Conditions menu item: a real MenuItem with the setters GambitSettingsMenuItem uses.
local conditionsEnabled = true
local boxTitleFn
package.loaded['ui/settings/menus/gambits/GambitConditionSettingsMenuItem'].new = function(_, _, enabled)
    local item = MenuItem.new(L{ button('Add'), button('Remove'), button('Invert'), button('Edit') },
        { Add = MenuItem.new(L{}, {}, nil, 'Conditions') }, nil, 'Conditions', 'Edit conditions.', true,
        function() return conditionsEnabled and enabled() end)
    item.setTargetTypes = function() end
    item.setConditions = function(self, getter) self.conditionsGetter = getter end
    item.setBoxTitle = function(_, fn) boxTitleFn = fn end
    return item
end

-- Picker view stub that records cursor, focus flags and scroll.
local cursor, scrolled
local moveEvent = event()
local view = {
    setAllowsCursorSelection = function() end,
    setNeedsLayout = function() end, layoutIfNeeded = function() end,
    didMoveCursorToIndexPath = function() return moveEvent end,
    isVisible = function() return true end,
    scrollRowIntoView = function(_, row) scrolled = row end,
}
view.getDelegate = function() return {
    setCursorIndexPath = function(_, path) cursor = path end,
    getCursorIndexPath = function() return cursor end,
} end
view.onKeyboardEvent = function() return 'base' end
package.loaded['ui/themes/ffxi/FFXIPickerView'].new = function() return view end

local function ability(name) return { get_localized_name = function() return name end, get_name = function() return name end } end
local function gambit(name, target)
    return { conditions = L{}, target = target, getAbility = function() return ability(name) end,
        getAbilityTarget = function() return target end, isEnabled = function() return true end,
        isValid = function() return true end }
end
local gambits = L{ gambit('Cure IV', 'Ally'), gambit('Protect', 'Self'), gambit('Dia', 'Enemy') }
local allowed = { Edit = true }
local editorStyle = {
    getDescription = function() return 'Gambits' end,
    getConfigItem = function() return L{ {} } end,
    getViewSize = function() return {} end,
    hasEditPermission = function() return true end,
    allowsAction = function(_, name) return name ~= 'Edit' or allowed.Edit end,
}
local trustSettings = { getSettings = function() return { Default = { Gambits = { Gambits = gambits } } } end }
local GambitSettingsMenuItem = dofile(menu_path)
local menu = GambitSettingsMenuItem.new(nil, trustSettings, { value = 'Default' }, nil, 'Gambits', nil, nil, nil, editorStyle)
local conditions = menu.conditionSettingsMenuItem

-- The list has no Edit button; Conditions gains Tags after Edit; Tags has no Conditions.
assert(not menu:getChildMenuItem('Edit'), 'list Edit child removed')
assert(not buttonTexts(menu):find('Edit'), 'list Edit button removed: '..buttonTexts(menu))
assert(buttonTexts(conditions) == 'Add,Remove,Invert,Edit,Tags', buttonTexts(conditions))
local tags = conditions:getChildMenuItem('Tags')
assert(tags and buttonTexts(tags) == 'Confirm,Edit', buttonTexts(tags))
assert(not tags:getChildMenuItem('Conditions'))

-- Opening: cursor on the first entry, focus flags for Menu:showMenu.
local shown
local function showMenu(item) shown = item end
local built = menu.contentViewConstructor(nil, nil, showMenu)
assert(built == view and cursor.row == 1 and view.focusOnOpen and view.focusOnReturn)
assert(menu.selectedGambit == gambits[1])
assert(boxTitleFn() == 'Cure IV -> Ally', boxTitleFn())

-- Confirm on entry 2 opens Conditions, with the menu cursor reset to Add.
cursor = { section = 1, row = 2 }
conditions:setMenuIndex(3)
assert(view:onKeyboardEvent(GambitSettingsMenuItem.ConfirmKey, true, 0, false) == true)
assert(shown == conditions and conditions:getMenuIndex() == nil)
assert(menu.selectedGambit == gambits[2] and boxTitleFn() == 'Protect -> Self')

-- Coming back lands on entry 2 again (scrolled into view); a later open is back on 1.
menu.contentViewConstructor(nil, nil, showMenu)
assert(cursor.row == 2 and scrolled == 2 and menu.selectedGambit == gambits[2])
menu.contentViewConstructor(nil, nil, showMenu)
assert(cursor.row == 1)

-- Conditions not editable for this entry: Confirm opens the full editor (Tags).
conditionsEnabled = false
shown = nil
assert(view:onKeyboardEvent(28, true, 0, false) == true and shown == tags)
conditionsEnabled = true

-- Other keys and lists without an Edit screen keep the old behaviour.
assert(view:onKeyboardEvent(200, true, 0, false) == 'base')
allowed.Edit = false
shown = nil
assert(view:onKeyboardEvent(28, true, 0, false) == 'base' and shown == nil)

print('PASS gambit_entry_conditions_test 18')
