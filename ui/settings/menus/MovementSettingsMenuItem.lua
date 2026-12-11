-- Movement options. Order and wording follow the user's requested layout.
local MenuItem=require('cylibs/ui/menu/menu_item')
local ButtonItem=require('cylibs/ui/collection_view/items/button_item')
local ConfigEditor=require('ui/settings/editors/config/ConfigEditor')
local BooleanConfigItem=require('ui/settings/editors/config/BooleanConfigItem')
local PickerConfigItem=require('ui/settings/editors/config/PickerConfigItem')
local movement_settings=require('cylibs/movement/movement_settings')
local M={}
function M.new(owner)
    return MenuItem.new(L{ButtonItem.default('Save'),ButtonItem.default('Status')},{
        Status=MenuItem.action(function()
            local receiver=windower.trust.movement
            addon_system_message('Movement | '..(receiver and receiver:status() or 'initializing'))
        end,'Movement','Show received, accepted and ignored signals.'),

    },function(_,infoView)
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
        },infoView)
    end,'Movement','What happens when you take over with the stick. Client/Neutral arming is selected in XIVCrossbar. Follow, Assist and Act are independent requests to your other characters.')
end
return M
