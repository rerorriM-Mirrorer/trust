-- Movement options. Order and wording follow the user's requested layout.
local MenuItem=require('cylibs/ui/menu/menu_item')
local ButtonItem=require('cylibs/ui/collection_view/items/button_item')
local ConfigEditor=require('ui/settings/editors/config/ConfigEditor')
local BooleanConfigItem=require('ui/settings/editors/config/BooleanConfigItem')
local PickerConfigItem=require('ui/settings/editors/config/PickerConfigItem')
local movement_settings=require('cylibs/movement/movement_settings')
local M={}
-- Fork (Move2, A 2026-12-11): Movement is the one home for Following, Recovery and
-- Paths (they left the main menu's top level). It opens on its options; the button
-- column starts on Movement (Move3), which shows the options again. Save and Status are gone: options save on exit, and the
-- receiver status moved to //trust movement status.
-- children: optional {Following=MenuItem, Recovery=MenuItem, Paths=MenuItem}.
M.ChildOrder={'Following','Recovery','Paths'}
M.Description='Following, Recovery and Paths are on the right. What happens when you take over with the stick. Client/Neutral arming is selected in XIVCrossbar. Follow, Assist and Act are independent requests to your other characters.'

local function makeEditor(owner,infoView)
    -- Fork (Move1): older settings files have no edge/priority keys yet.
    local movement=owner:getSettings().movement
    for key,value in pairs(movement_settings.Defaults) do
        if movement[key]==nil then movement[key]=value end
    end
    return ConfigEditor.new(owner,movement,L{
        BooleanConfigItem.new('stop_on_movement','Pause on movement'),
        BooleanConfigItem.new('enabled','Request follow'),
        BooleanConfigItem.new('assist_others','Request assist'),
        BooleanConfigItem.new('start_others','Request others act'),
        BooleanConfigItem.new('feedback','Request feedback'),
        BooleanConfigItem.new('auto_lockon','Automatic lock-on when engaging'),
        BooleanConfigItem.new('keep_autorun','Keep autorun on stick movement'),
        BooleanConfigItem.new('autorun_messages','Autorun on/off messages'),
        -- Fork (Move1, A 2026-12-11): following, Mirror and Combat Distance between bodies.
        BooleanConfigItem.new('edge_distance','Measure from body edges'),
        -- Fork (Move1): queue rank of combat positioning moves (Auto, Mirror, Flank).
        PickerConfigItem.new('move_priority',movement.move_priority,L(movement_settings.PriorityOptions),nil,'Move Priority'),
        -- Fork (Move5, A 2026-12-13): positioning comes back after the stick once engaged and still.
        BooleanConfigItem.new('resume_positioning','Resume positioning after stick'),
    },infoView)
end
M.makeEditor=makeEditor

function M.new(owner,children)
    children=children or {}
    -- Fork (Move3, A 2026-12-11): a Movement button on top brings the Movement options
    -- back after Following (which opens in place, under this same column) or another page.
    local buttons,childItems=L{ButtonItem.default('Movement',18)},{}
    childItems.Movement=MenuItem.new(L{},{},function(_,infoView)
        return makeEditor(owner,infoView)
    end,'Movement',M.Description)
    for _,name in ipairs(M.ChildOrder) do
        if children[name] then
            buttons:append(ButtonItem.default(name,18))
            childItems[name]=children[name]
        end
    end
    return MenuItem.new(buttons,childItems,function(_,infoView)
        return makeEditor(owner,infoView)
    end,'Movement',M.Description)
end
return M
