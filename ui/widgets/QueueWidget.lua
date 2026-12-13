---------------------------
-- Fork (Queue1, A 2026-12-11): a small window that shows Trust's action queue on this
-- character: what is running now, what runs next, why nothing new is starting
-- (Holding), and what just ended (Last: done / failed / skipped).
--
-- Read-only. Words come from cylibs/actions/queue_view_model.lua; this file only draws
-- them. Queue3: on the character the others assist, their Now/Holding rows follow,
-- under each character's name (cylibs/trust/queue_share.lua). Drag the title to move it (saved per character, like the other widgets).
-- On/off: //trust queue [on|off] (saved, default on). Rows: //trust queue next <n>.
-- @class module
-- @name QueueWidget

local CollectionViewDataSource = require('cylibs/ui/collection_view/collection_view_data_source')
local Color = require('cylibs/ui/views/color')
local IndexPath = require('cylibs/ui/collection_view/index_path')
local Padding = require('cylibs/ui/style/padding')
local QueueViewModel = require('cylibs/actions/queue_view_model')
local TextCollectionViewCell = require('cylibs/ui/collection_view/cells/text_collection_view_cell')
local TextItem = require('cylibs/ui/collection_view/items/text_item')
local TextStyle = require('cylibs/ui/style/text_style')
local Timer = require('cylibs/util/timers/timer')
local VerticalFlowLayout = require('cylibs/ui/collection_view/layouts/vertical_flow_layout')
local Widget = require('ui/widgets/Widget')

local QueueWidget = setmetatable({}, {__index = Widget })
QueueWidget.__index = QueueWidget

-- Tunables (E6)
QueueWidget.RefreshSeconds = 0.25   -- s between redraw checks (rows redraw only when text changes)
QueueWidget.RowHeight = 14          -- px per row
QueueWidget.MaxChars = 40           -- longer rows are cut with ".." so they stay inside the box
QueueWidget.Width = 210             -- px (Queue5: was 180)
QueueWidget.PartyView = 'compact'   -- 'compact' (Now/Holding) or 'full' (every row); //trust queue view

local function style(color)
    return TextStyle.new(Color.clear, Color.clear, "Arial", 8, color, Color.lightGrey,
        0, 0, Color.clear, false, Color.yellow, false)
end
-- Queue5 (A 2026-12-13): running action in the menu's soft yellow-white (its "selected"
-- colour), queued actions and Holding white, Last and Idle grey.
QueueWidget.Text = style(Color.yellow)
QueueWidget.NextText = style(Color.white)
QueueWidget.HoldText = style(Color.yellow)   -- Queue6: soft yellow again (A 2026-12-13)
QueueWidget.DimText = style(Color.lightGrey)
-- Queue3: character names in the party view.
QueueWidget.NameText = style(Color.new(255, 120, 200, 255))

local function cut(line)
    if #line > QueueWidget.MaxChars then
        return line:sub(1, QueueWidget.MaxChars - 2)..'..'
    end
    return line
end

-- Queue4: a view-model line as shown in the window: Now:/Next: labels become colours.
local function display(line)
    if line == 'Now: -' then return 'Idle', QueueWidget.DimText end
    local now = line:match('^Now: (.*)$')
    if now then return now, QueueWidget.Text end
    local nextLabel = line:match('^Next: (.*)$')
    if nextLabel then return nextLabel, QueueWidget.NextText end
    if line:find('^Holding') then return line, QueueWidget.HoldText end
    if line:find('^Last:') or line:find('^  %+') or line:find(' %(no update%)$') then return line, QueueWidget.DimText end
    -- Queue3: a party-view name row has no "Label:" in it.
    if not line:find(':', 1, true) then return line, QueueWidget.NameText end
    return line, QueueWidget.Text
end
QueueWidget.display = display

-- Queue3: the party share (windower.trust.queue_share), when Trust has one.
local function share()
    return windower and windower.trust and windower.trust.queue_share
end

function QueueWidget.new(frame, actionQueue, enabled)
    local dataSource = CollectionViewDataSource.new(function(item, _)
        local cell = TextCollectionViewCell.new(item)
        cell:setItemSize(QueueWidget.RowHeight)
        cell:setUserInteractionEnabled(false)
        return cell
    end)

    local self = setmetatable(Widget.new(frame, "Queue", dataSource,
        VerticalFlowLayout.new(0, Padding.new(6, 4, 0, 0), 0), 40, true), QueueWidget)

    -- Clicking the title would toggle a Full/Compact state this widget doesn't have.
    self.disableTitleModeToggle = true
    self.actionQueue = actionQueue
    self.enabled = enabled ~= false
    self.lines = {}

    self.refreshTimer = Timer.scheduledTimer(QueueWidget.RefreshSeconds)
    self:getDisposeBag():addAny(L{ self.refreshTimer })
    self:getDisposeBag():add(self.refreshTimer:onTimeChange():addAction(function()
        self:refresh()
    end), self.refreshTimer:onTimeChange())

    -- Redraw at once when the queue changes, not only on the next tick.
    for event in L{ actionQueue:on_action_start(), actionQueue:on_action_end(), actionQueue:on_action_queued() }:it() do
        self:getDisposeBag():add(event:addAction(function()
            self:refresh()
        end), event)
    end

    self:refresh(true)
    self.refreshTimer:start()

    return self
end

-- Draws the current queue. Rows are only touched when their text changed.
function QueueWidget:refresh(force)
    if not self.enabled or self.destroyed then
        return
    end
    local snapshot = QueueViewModel.snapshot(self.actionQueue)
    local rows = QueueViewModel.lines(snapshot)
    -- Queue3: as the character the others assist, add their queues below ours.
    local party = share()
    if party then
        local ok, withParty = pcall(party.rows, party, rows, QueueWidget.PartyView == 'full')
        if ok and withParty then rows = withParty end
    end
    -- Rows are compared by their full line (label included), so a row whose colour
    -- changes with the same text is still redrawn.
    local lines = {}
    for i, line in ipairs(rows) do
        lines[i] = line
    end

    local dataSource = self:getDataSource()
    local changed = force or #lines ~= #self.lines
    for row, line in ipairs(lines) do
        if self.lines[row] ~= line then
            changed = true
            local text, lineStyle = display(line)
            local item = TextItem.new(cut(text), lineStyle)
            -- Test29 crash fix: ask our own row list, not the data source. Its
            -- itemAtIndexPath indexes a section that doesn't exist yet on the first draw
            -- (collection_view_data_source.lua:273).
            if row <= #self.lines then
                dataSource:updateItem(item, IndexPath.new(1, row))
            else
                dataSource:addItem(item, IndexPath.new(1, row))
            end
        end
    end
    for row = #self.lines, #lines + 1, -1 do
        dataSource:removeItem(IndexPath.new(1, row))
    end
    self.lines = lines

    if changed then
        self:setNeedsLayout()
        self:layoutIfNeeded()
    end
end

---
-- On/off from //trust queue. Off hides the window and stops its timer.
--
function QueueWidget:setEnabled(enabled)
    self.enabled = enabled and true or false
    Widget.setVisible(self, self.enabled)
    if self.enabled then
        if not self.refreshTimer:isRunning() then self.refreshTimer:start() end
        self:refresh(true)
    elseif self.refreshTimer:isRunning() then
        self.refreshTimer:cancel()
    end
    self:setNeedsLayout()
    self:layoutIfNeeded()
end

function QueueWidget:isEnabled()
    return self.enabled
end

-- WidgetManager shows every widget it adds; an Off queue window stays hidden.
function QueueWidget:setVisible(visible)
    Widget.setVisible(self, visible and self.enabled)
end

return QueueWidget
