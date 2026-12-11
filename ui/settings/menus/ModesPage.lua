---------------------------
-- One settings page with Trust modes at the bottom (the Combat page pattern).
-- Fork (Page1, A 2026-12-11): Following and Pulling open one page instead of a
-- Config / Modes pair. The page edits one flat table; saving sets only the modes that
-- changed (handle_set) and hands changed settings to the menu's own writer.
--
-- ModesPage.editor{
--     rows = L{ ConfigItem/BooleanConfigItem/... },  -- settings rows, top of the page
--     read = function() return { key = value, ... } end,  -- current values for `rows`
--     write = function(changed) ... return true end,     -- changed settings only
--     modes = { 'AutoFollowMode', ... },                  -- picker rows at the bottom
--     help = { [key] = "text" or function() return "text" end },
--     infoView = infoView,
-- }
local ConfigEditor = require('ui/settings/editors/config/ConfigEditor')
local PickerConfigItem = require('ui/settings/editors/config/PickerConfigItem')

local ModesPage = {}

-- Help text for a mode row: "<mode description>: <description of its value>".
function ModesPage.modeHelp(name)
    local mode = state[name]
    if not mode then return nil end
    local label = mode.description or name
    local text = mode.get_description and mode.value and mode:get_description(mode.value)
    return label..(text and (": "..text) or ".")
end

function ModesPage.editor(opts)
    local values = opts.read() or {}
    local view = {}
    local keys = {}
    -- ipairs/plain tables here so any list type works (Windower lists keep their items
    -- at numeric indices too).
    for _, configItem in ipairs(opts.rows) do
        local key = configItem:getKey()
        keys[#keys + 1] = key
        view[key] = values[key]
    end
    local modes = {}
    for _, name in ipairs(opts.modes or {}) do
        if state[name] then
            modes[#modes + 1] = name
            view[name] = state[name].value
        end
    end

    local owner = {
        getSettings = function() return view end,
        saveSettings = function(_, ...)
            for _, name in ipairs(modes) do
                if view[name] ~= nil and state[name].value ~= view[name] then
                    handle_set(name, view[name])
                end
            end
            local current = opts.read() or {}
            local changed, any = {}, false
            for _, key in ipairs(keys) do
                if current[key] ~= view[key] then changed[key] = view[key]; any = true end
            end
            if any then return opts.write(changed) end
            return true
        end,
    }

    local items = {}
    for _, configItem in ipairs(opts.rows) do items[#items + 1] = configItem end
    for _, name in ipairs(modes) do
        local mode = state[name]
        items[#items + 1] = PickerConfigItem.new(name, mode.value, L(mode:options()), nil, mode.description or name)
    end
    local configItems = L(items)

    local editor = ConfigEditor.new(owner, view, configItems, opts.infoView, opts.validator)

    if opts.infoView then
        local help = opts.help or {}
        editor:getDisposeBag():add(editor:getDelegate():didMoveCursorToItemAtIndexPath():addAction(function(indexPath)
            local configItem = configItems[indexPath.section]
            if not configItem then return end
            local key = configItem:getKey()
            local text = help[key]
            if type(text) == 'function' then text = text() end
            if text == nil and state[key] then text = ModesPage.modeHelp(key) end
            if text then opts.infoView:setDescription(text) end
        end), editor:getDelegate():didMoveCursorToItemAtIndexPath())
    end

    return editor, view, owner
end

return ModesPage
