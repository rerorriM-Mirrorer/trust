-- Page1: ModesPage builds one editor (settings rows, then modes); saving sets only
-- changed modes and writes only changed settings. Following uses it.
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end
L=function(t) t=t or {}; t.append=function(self,v) self[#self+1]=v end; return t end
i18n={translate=function(k) return k end}
local function mode(value, options, description) return {value=value, description=description, options=function() return options end,
    get_description=function(_,v) return v=='Always' and 'Follow the party leader.' or nil end} end
state={AutoFollowMode=mode('Off',{'Off','Always','Path'},'Follow'), AutoZoneMode=mode('Auto',{'Auto','Off'},'Auto Zone')}
local sets={}; handle_set=function(name,value) sets[#sets+1]=name..'='..value; state[name].value=value end
local save_on_exit=true
package.loaded['cylibs/ui/menu/menu_preferences']={get=function(k) if k=='save_on_exit' then return save_on_exit end end}
package.loaded['cylibs/ui/collection_view/items/button_item']={default=function(n) return n end, localized=function(n) return n end}
local captured
package.loaded['ui/settings/editors/config/ConfigEditor']={new=function(owner,view,items)
    captured={owner=owner,view=view,items=items}
    return {getDisposeBag=function() return {add=function() end} end,
        getDelegate=function() return {didMoveCursorToItemAtIndexPath=function() return {addAction=function(_,f) captured.move=f; return f end} end} end}
end}
package.loaded['ui/settings/editors/config/ConfigItem']={new=function(key) return {getKey=function() return key end} end}
package.loaded['ui/settings/editors/config/BooleanConfigItem']={new=function(key) return {getKey=function() return key end} end}
package.loaded['ui/settings/editors/config/PickerConfigItem']={new=function(key) return {getKey=function() return key end,picker=true} end}
local MenuItem={}; MenuItem.__index=MenuItem
function MenuItem.new(buttons,children,ctor,title) return setmetatable({buttons=buttons,children={},title=title},MenuItem) end
package.loaded['cylibs/ui/menu/menu_item']=MenuItem

local Follow=require('ui/settings/menus/FollowSettingsMenuItem')
local follow={distance=1,fan_out=true,auto_pause=false}
local saved=0
local addon={getSettings=function() return {follow=follow} end, saveSettings=function() saved=saved+1; return true end}
local item=Follow.new(nil,{},addon)
check(#item.buttons==0 and item.children.Modes==nil,'save-on-exit on: no Confirm, no Modes')
local help
item.contentViewConstructor(nil,{setDescription=function(_,d) help=d end})
local keys={}; for i,c in ipairs(captured.items) do keys[i]=c:getKey() end
check(table.concat(keys,',')=='distance,fan_out,auto_pause,AutoFollowMode,AutoZoneMode','row order: settings then modes')
check(captured.items[4].picker,'modes are pickers')
captured.move({section=4,row=1}); check(help=='Follow.','mode help without value text')
state.AutoFollowMode.value='Always'; captured.move({section=4,row=1}); check(help=='Follow: Follow the party leader.','mode help with value text')
state.AutoFollowMode.value='Off'
captured.move({section=1,row=1}); check(help:find('close',1,true)~=nil,'setting help')
captured.view.distance=2.5; captured.view.AutoFollowMode='Always'
check(captured.owner.saveSettings(captured.owner,true)==true,'save ok')
check(follow.distance==2.5 and saved==1,'changed setting written once')
check(#sets==1 and sets[1]=='AutoFollowMode=Always','only changed mode set')
captured.owner.saveSettings(captured.owner,true)
check(saved==1 and #sets==1,'unchanged -> no writes')
save_on_exit=false
check(Follow.new(nil,{},addon).buttons[1]=='Confirm','save-on-exit off: Confirm')
print('PASS: modes_page_test '..checks..' checks')
