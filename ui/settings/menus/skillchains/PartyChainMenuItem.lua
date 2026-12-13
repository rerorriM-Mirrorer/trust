---------------------------
-- Fork (Chain2): main menu > Skillchains. The party skillchain closer list (ordered,
-- toggleable, like the buff lists) and its settings. Backed by cylibs/trust/chain
-- (data/chain_settings.xml, shared with every client over IPC).
--   Add       -> pick from what the party can use right now (each client's weapon skills and
--                the pacts of its current avatar, shared every few seconds)
--   Toggle    -> on/off without removing (off entries stay on the list)
--   Remove / Move Up / Move Down
--   Settings  -> Party Skillchains on/off, Fallback, Hold for 3-step, AoE weapon skills, Window hold
-- Rows (Chain3, A 2026-12-13): ability icon, name, then who uses it. Off and unavailable
-- closers are greyed like toggled-off buffs; the info line says On/Off and ready/available.
local BooleanConfigItem = require('ui/settings/editors/config/BooleanConfigItem')
local AssetManager = require('ui/themes/ffxi/FFXIAssetManager')
local ButtonItem = require('cylibs/ui/collection_view/items/button_item')
local ConfigEditor = require('ui/settings/editors/config/ConfigEditor')
local DisposeBag = require('cylibs/events/dispose_bag')
local FFXIClassicStyle = require('ui/themes/FFXI/FFXIClassicStyle')
local FFXIPickerView = require('ui/themes/ffxi/FFXIPickerView')
local IndexPath = require('cylibs/ui/collection_view/index_path')
local MenuItem = require('cylibs/ui/menu/menu_item')
local MultiPickerConfigItem = require('ui/settings/editors/config/MultiPickerConfigItem')
local PickerConfigItem = require('ui/settings/editors/config/PickerConfigItem')

local PartyChainMenuItem = setmetatable({}, {__index = MenuItem })
PartyChainMenuItem.__index = PartyChainMenuItem

local DESCRIPTION = "Closers, best first. The party plans chains that end with the highest closer it can reach; "
    .. "others open into it. Off entries stay on the list. Needs Party Skillchains on (Settings)."

local function party_chain()
    local PartyChain = require('cylibs/trust/chain/party_chain')
    local c = PartyChain.current()
    if c and c.sc then return c end
    return nil
end

local function say(text)
    addon_message(260, '(' .. windower.ffxi.get_player().name .. ') ' .. text)
end

function PartyChainMenuItem.new()
    local self = setmetatable(MenuItem.new(L{
        ButtonItem.default('Add', 18),
        ButtonItem.default('Toggle', 18),
        ButtonItem.default('Remove', 18),
        ButtonItem.default('Move Up', 18),
        ButtonItem.default('Move Down', 18),
        ButtonItem.default('Settings', 18),
    }, {}, nil, 'Skillchains', DESCRIPTION), PartyChainMenuItem)

    self.dispose_bag = DisposeBag.new()
    self.closersEditor = nil
    self.pendingRow = nil

    self:setChildMenuItem('Add', self:getAddMenuItem())
    self:setChildMenuItem('Toggle', self:getToggleMenuItem())
    self:setChildMenuItem('Remove', self:getRemoveMenuItem())
    self:setChildMenuItem('Move Up', self:getMoveMenuItem(-1))
    self:setChildMenuItem('Move Down', self:getMoveMenuItem(1))
    self:setChildMenuItem('Settings', self:getSettingsMenuItem())

    self.contentViewConstructor = function()
        local c = party_chain()
        local closers = L(c and c:closers() or {})
        local configItem = MultiPickerConfigItem.new('Closers', L{}, closers, function(entry)
            return PartyChainMenuItem.rowText(entry, c)
        end, nil, nil, function(entry)
            return AssetManager.imageItemForAbility(entry.ability)
        end, function(entry)
            return PartyChainMenuItem.rowDescription(entry, c)
        end)
        self.closersEditor = FFXIPickerView.new(L{ configItem }, false, FFXIClassicStyle.WindowSize.Editor.ConfigEditor)
        self.closersEditor:setAllowsCursorSelection(true)
        if self.pendingRow and closers:length() > 0 then
            local row = math.max(1, math.min(self.pendingRow, closers:length()))
            self.closersEditor:getDelegate():selectItemAtIndexPath(IndexPath.new(1, row))
        end
        self.pendingRow = nil
        return self.closersEditor
    end

    return self
end

-- "Predator Claws (Cioara)", and whether it is drawn normally (on and someone has it)
-- or greyed (off, or nobody in the party has it right now).
function PartyChainMenuItem.rowText(entry, c)
    local state = c and c.sc:closer_state(entry) or 'unavailable'
    return string.format('%s (%s)', entry.ability, entry.member or 'anyone'),
        entry.enabled == true and state ~= 'unavailable'
end

-- Info line for the closer under the cursor.
function PartyChainMenuItem.rowDescription(entry, c)
    local state = c and c.sc:closer_state(entry) or 'unavailable'
    local states = { ready = 'ready now', available = 'available', unavailable = 'nobody has it right now' }
    return string.format('%s: %s, %s.', entry.ability, entry.enabled and 'On' or 'Off', states[state] or state)
end

function PartyChainMenuItem:destroy()
    MenuItem.destroy(self)
    self.dispose_bag:destroy()
    self.closersEditor = nil
end

function PartyChainMenuItem:cursorRow()
    if not self.closersEditor then return nil end
    local indexPath = self.closersEditor:getDelegate():getCursorIndexPath()
    return indexPath and indexPath.row or nil
end

-- Save a changed list everywhere and redraw with the cursor on `row`.
function PartyChainMenuItem:store(list, menu, row)
    local c = party_chain()
    if not c then return end
    c:set_closers(list)
    self.pendingRow = row
    if menu then menu:showMenu(self) end
end

function PartyChainMenuItem:getAddMenuItem()
    local addMenuItem = MenuItem.new(L{
        ButtonItem.localized('Confirm', i18n.translate('Button_Confirm')),
    }, {}, function()
        local c = party_chain()
        local existing = {}
        for _, e in ipairs(c and c:closers() or {}) do existing[(e.member or '') .. ':' .. e.ability] = true end
        local choices = L{}
        for _, a in ipairs(c and c.sc:party_catalog() or {}) do
            if not existing[a.member .. ':' .. a.name] then choices:append(a) end
        end
        local configItem = MultiPickerConfigItem.new('Closers', L{}, choices, function(a)
            return string.format('%s (%s)', a.name, a.member)
        end, nil, nil, function(a)
            return AssetManager.imageItemForAbility(a.name)
        end)
        local picker = FFXIPickerView.withConfig(configItem, true, FFXIClassicStyle.WindowSize.Editor.ConfigEditor)
        self.dispose_bag:add(picker:on_pick_items():addAction(function(_, picked)
            picker:getDelegate():deselectAllItems()
            if not c or picked:length() == 0 then return end
            local list = c:closers()
            for a in picked:it() do
                list[#list + 1] = { enabled = true, member = a.member, ability = a.name }
            end
            c:set_closers(list)
            say("Alright, I've updated the closers!")
        end), picker:on_pick_items())
        return picker
    end, 'Closers', "Pick closers from what the party can use right now: everyone's weapon skills and their current avatar's pacts. They go to the bottom; use Move Up.")

    addMenuItem:setChildMenuItem('Confirm', MenuItem.action(function(menu)
        menu:showMenu(self)
    end, 'Closers', 'Add the selected closers.'))
    return addMenuItem
end

function PartyChainMenuItem:getToggleMenuItem()
    return MenuItem.action(function(menu)
        local c, row = party_chain(), self:cursorRow()
        if not c or not row then return end
        local list = c:closers()
        if not list[row] then return end
        list[row].enabled = not list[row].enabled
        self:store(list, menu, row)
    end, 'Closers', 'Turn the selected closer on or off. Off closers stay on the list.', false, function()
        return self:cursorRow() ~= nil
    end)
end

function PartyChainMenuItem:getRemoveMenuItem()
    return MenuItem.action(function(menu)
        local c, row = party_chain(), self:cursorRow()
        if not c or not row then return end
        local list = c:closers()
        if not list[row] then return end
        table.remove(list, row)
        self:store(list, menu, row)
    end, 'Closers', 'Remove the selected closer from the list.', false, function()
        return self:cursorRow() ~= nil
    end)
end

function PartyChainMenuItem:getMoveMenuItem(offset)
    return MenuItem.action(function(menu)
        local c, row = party_chain(), self:cursorRow()
        if not c or not row then return end
        local list = c:closers()
        local other = row + offset
        if not list[row] or not list[other] then return end
        list[row], list[other] = list[other], list[row]
        self:store(list, menu, other)
    end, 'Closers', offset < 0 and 'Move the selected closer up (preferred sooner).' or 'Move the selected closer down.', false, function()
        local c, row = party_chain(), self:cursorRow()
        if not c or not row then return false end
        local other = row + offset
        return other >= 1 and other <= #c:closers()
    end)
end

-------
-- Settings: an editor over a small view of data/chain_settings.xml; saving sends each
-- changed value to every client (set_everywhere).
local KEYS = {
    { view = 'enabled', key = 'enabled' },
    { view = 'fallback', key = 'closers_only' },
    { view = 'hold3', key = 'hold_for_three' },
    { view = 'allow_aoe', key = 'allow_aoe' },
    { view = 'hold_queue', key = 'hold_queue' },
    -- Fork (Quiet2, A 2026-12-13): plan and "Skillchain stopped" chat lines.
    { view = 'announce', key = 'announce' },
}

-- Announce picker: menu wording <-> chain_settings value.
local ANNOUNCE = { Chat = 'local', Party = 'party', Off = 'off' }
local ANNOUNCE_NAME = { ['local'] = 'Chat', party = 'Party', off = 'Off' }

local function view_of(settings)
    return {
        enabled = settings.enabled == true,
        fallback = settings.closers_only ~= false and 'Hold for closers' or 'Any chain',
        hold3 = settings.hold_for_three == true,
        allow_aoe = settings.allow_aoe == true,
        hold_queue = settings.hold_queue ~= false,
        announce = ANNOUNCE_NAME[settings.announce or 'local'] or 'Chat',
    }
end

function PartyChainMenuItem:getSettingsMenuItem()
    return MenuItem.new(L{ ButtonItem.default('Save') }, {}, function(_, infoView)
        local c = party_chain()
        local view = view_of(c and c.settings or {})
        local owner = {
            getSettings = function() return view end,
            saveSettings = function()
                if not c then return false, 'Party skillchains are not loaded.' end
                for _, k in ipairs(KEYS) do
                    local value = view[k.view]
                    if k.view == 'fallback' then value = (value == 'Hold for closers') end
                    if k.view == 'announce' then value = ANNOUNCE[value] or 'local' end
                    local current = c.settings[k.key]
                    if k.key == 'announce' then current = current or 'local' end
                    if k.key == 'closers_only' or k.key == 'hold_queue' then current = current ~= false end
                    if value ~= current then c.sc:set_everywhere(k.key, tostring(value)) end
                end
                return true
            end,
        }
        return ConfigEditor.new(owner, view, L{
            BooleanConfigItem.new('enabled', 'Party Skillchains'),
            PickerConfigItem.new('fallback', view.fallback, L{ 'Hold for closers', 'Any chain' }, nil,
                'When no closer is ready'),
            BooleanConfigItem.new('hold3', 'Hold TP for 3-step chains'),
            BooleanConfigItem.new('allow_aoe', 'Allow AoE weapon skills'),
            BooleanConfigItem.new('hold_queue', 'Pause other actions before my step'),
            PickerConfigItem.new('announce', view.announce, L{ 'Chat', 'Party', 'Off' }, nil,
                'Skillchain messages'),
        }, infoView)
    end, 'Skillchains', "Party Skillchains: on for every client. Hold for closers: wait for a listed closer and make other chains only when none is available; Any chain: make the best other chain meanwhile. Turn off Trust's own skillchains and Boom's (//boom sc off); Boom keeps bursting.")
end

return PartyChainMenuItem
