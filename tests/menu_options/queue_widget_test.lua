-- Queue1 (A 2026-12-11): the Queue widget adds, updates and removes rows only when the
-- text changes, cuts long rows, and On/Off hides it and stops its timer.
local list_mt = { __index = { it = function(self) local i = 0; return function() i = i + 1; return self[i] end end,
    length = function(self) return #self end } }
function L(t) return setmetatable(t or {}, list_mt) end

local file = assert(io.open('ui/widgets/QueueWidget.lua')); local source = file:read('*a'); file:close()
for name in source:gmatch("require%('([^']+)'%)") do package.loaded[name] = package.loaded[name] or {} end
package.loaded['cylibs/ui/views/color'] = { white = 'white', lightGrey = 'grey', yellow = 'yellow', red = 'red', clear = 'clear', new = function() return 'blue' end }
package.loaded['cylibs/ui/style/text_style'].new = function(_, _, _, _, color) return { color = color } end
package.loaded['cylibs/ui/collection_view/index_path'].new = function(s, r) return { section = s, row = r } end
package.loaded['cylibs/ui/collection_view/items/text_item'].new = function(text, style) return { text = text, style = style } end
package.loaded['cylibs/ui/collection_view/collection_view_data_source'].new = function() return {} end
package.loaded['cylibs/ui/collection_view/layouts/vertical_flow_layout'].new = function() return {} end
package.loaded['cylibs/ui/style/padding'].new = function() return {} end
local running = false
package.loaded['cylibs/util/timers/timer'].scheduledTimer = function()
    return { onTimeChange = function() return { addAction = function() end } end,
        start = function() running = true end, cancel = function() running = false end,
        isRunning = function() return running end }
end
local rows, ops = {}, {}
local dataSource = {
    -- Like the real data source: indexing before any row exists throws (Test29 crash).
    itemAtIndexPath = function(_, p) assert(next(rows), 'no section yet'); return rows[p.row] end,
    addItem = function(_, item, p) rows[p.row] = item; ops[#ops + 1] = 'add'..p.row end,
    updateItem = function(_, item, p) rows[p.row] = item; ops[#ops + 1] = 'update'..p.row end,
    removeItem = function(_, p) rows[p.row] = nil; ops[#ops + 1] = 'remove'..p.row end,
}
local visible
local Widget = { setVisible = function(self, v) visible = v end }
Widget.new = function()
    return setmetatable({ getDataSource = function() return dataSource end,
        getDisposeBag = function() return { add = function() end, addAny = function() end } end,
        setNeedsLayout = function() end, layoutIfNeeded = function() end }, { __index = Widget })
end
package.loaded['ui/widgets/Widget'] = Widget
local lines = { 'Now: -' }
package.loaded['cylibs/actions/queue_view_model'] = { snapshot = function() return {} end, lines = function() return lines end }

local QueueWidget = dofile('ui/widgets/QueueWidget.lua')
local function event() return { addAction = function() end } end
local queue = { on_action_start = event, on_action_end = event, on_action_queued = event }
local widget = QueueWidget.new({}, queue, true)
assert(rows[1].text == 'Idle' and rows[1].style.color == 'grey' and running, 'first draw and timer')

ops = {}
lines = { 'Now: Cure IV > Myrr (1s)', 'Next: Protect', 'Holding: silenced', 'Last: Dia > Crab (skipped)' }
widget:refresh()
assert(table.concat(ops, ',') == 'update1,add2,add3,add4', table.concat(ops, ','))
assert(rows[1].text == 'Cure IV > Myrr (1s)' and rows[1].style.color == 'yellow', 'Queue5: Now without label, soft yellow')
assert(rows[2].text == 'Protect' and rows[2].style.color == 'white', 'Queue5: Next without label, white')
assert(rows[3].style.color == 'yellow' and rows[4].style.color == 'grey', 'Queue6: Holding soft yellow, Last grey')
ops = {}; widget:refresh()
assert(#ops == 0, 'unchanged text draws nothing')
lines = { 'Now: Cure IV > Myrr (2s)', 'Next: Protect' }
ops = {}; widget:refresh()
assert(table.concat(ops, ',') == 'update1,remove4,remove3', table.concat(ops, ','))
lines = { 'Now: '..string.rep('x', 60) }
widget:refresh()
assert(#rows[1].text == QueueWidget.MaxChars and rows[1].text:sub(-2) == '..', 'long rows are cut')
-- Same text, new colour (Next -> Now) is still redrawn.
lines = { 'Now: Dia', 'Next: Haste' }; widget:refresh()
lines = { 'Now: Haste' }; ops = {}; widget:refresh()
assert(rows[1].text == 'Haste' and rows[1].style.color == 'yellow' and table.concat(ops, ',') == 'update1,remove2', table.concat(ops, ','))

widget:setEnabled(false)
assert(visible == false and not running, 'off hides and stops')
ops = {}; widget:refresh(); assert(#ops == 0, 'off draws nothing')
widget:setVisible(true); assert(visible == false, 'WidgetManager cannot show an Off window')
widget:setEnabled(true)
assert(visible == true and running, 'on shows and restarts')
-- Queue3: the party share's rows are drawn; names blue, stale names grey.
windower = { trust = { queue_share = { rows = function(_, own)
    return { 'Cioara', own[1], 'Myrr', 'Now: Haste', 'Clairvaux (no update)', '  +2 more' } end } } }
lines = { 'Now: Dia > Crab' }
widget:refresh()
assert(rows[1].text == 'Cioara' and rows[1].style.color == 'blue', 'own name row')
assert(rows[2].text == 'Dia > Crab' and rows[2].style.color == 'yellow')
assert(rows[3].style.color == 'blue' and rows[5].style.color == 'grey' and rows[6].style.color == 'grey', 'name / stale / more colours')
-- A share that errors leaves the window on its own rows.
windower.trust.queue_share = { rows = function() error('boom') end }
widget:refresh()
assert(rows[1].text == 'Dia > Crab' and rows[2] == nil, 'share error ignored')
windower = nil
print('PASS queue_widget_test 18')
