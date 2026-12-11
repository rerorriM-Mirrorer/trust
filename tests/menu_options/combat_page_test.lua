-- Combat1: Combat opens one page (Auto Engage, Combat Positioning, three distances);
-- saving sets changed modes through handle_set and changed distances into CombatSettings.
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end
local function list(t) t=t or {}
    t.compact_map=function(self) local o={}; for i=1,#self do if self[i]~=nil then o[#o+1]=self[i] end end; return list(o) end
    t.insert=function(self,i,v) table.insert(self,i,v) end
    t.it=function(self) local i=0; return function() i=i+1; return self[i] end end
    return t end
L=function(t) return list(t) end
T=function(t) return t end
i18n={translate=function(k) return k end}
windower={ffxi={get_player=function() return {name='Cioara'} end}}
local messages={}; addon_message=function(_,m) messages[#messages+1]=m end
local function mode(value, options, description) return {value=value, description=description, options=function() return options end} end
state={AutoEngageMode=mode('Always',{'Always','Off','Mirror'},'Auto Engage Mode'), CombatMode=mode('Auto',{'Off','Auto','Mirror','Flank'},'Combat Positioning Mode')}
local sets={}; handle_set=function(name,value) sets[#sets+1]=name..'='..value; state[name].value=value end
local save_on_exit=true
package.loaded['cylibs/ui/menu/menu_preferences']={get=function(k) if k=='save_on_exit' then return save_on_exit end end}
package.loaded['cylibs/ui/collection_view/items/button_item']={default=function(n) return n end, localized=function(n) return n end}
package.loaded['cylibs/events/dispose_bag']={new=function() return {add=function() end,destroy=function() end} end}
local captured
package.loaded['ui/settings/editors/config/ConfigEditor']={new=function(owner,view,items,info)
    captured={owner=owner,view=view,items=items}
    return {getDelegate=function() return {didMoveCursorToItemAtIndexPath=function() return {addAction=function() end} end} end}
end}
package.loaded['ui/settings/editors/config/ConfigItem']={new=function(key,...) return {key=key,kind='slider',args={...}} end}
package.loaded['ui/settings/editors/config/PickerConfigItem']={new=function(key,value,options,fmt,label) return {key=key,kind='picker',label=label} end}
local MenuItem={}; MenuItem.__index=MenuItem
function MenuItem.new(buttons,children,ctor,title,desc) return setmetatable({buttons=buttons,children={},title=title},MenuItem) end
function MenuItem:setChildMenuItem(n,c) self.children[n]=c end
function MenuItem.action(fn) return {fn=fn} end
function MenuItem:destroy() end
package.loaded['cylibs/ui/menu/menu_item']=MenuItem

local Combat=require('ui/settings/menus/CombatModeSettingsMenuItem')
local saved=0
local profile={Default={CombatSettings={Distance=2,MirrorDistance=0.5,EngageDistance=30}}}
local trustSettings={getSettings=function() return profile end, saveSettings=function() saved=saved+1; return true end}
local item=Combat.new(trustSettings,{value='Default'},{},nil)
check(#item.buttons==1 and item.buttons[1]=='Reset','save-on-exit on: only Reset')
item:makeEditor(nil)
local keys={}; for i,c in ipairs(captured.items) do keys[i]=c.key end
check(table.concat(keys,',')=='AutoEngageMode,CombatMode,Distance,MirrorDistance,EngageDistance','row order')
check(captured.items[2].label=='Combat Positioning Mode','renamed label')
captured.view.CombatMode='Mirror'; captured.view.Distance=0.5
check(captured.owner.saveSettings(captured.owner,true)==true,'save ok')
check(sets[1]=='CombatMode=Mirror' and #sets==1,'only the changed mode is set')
check(profile.Default.CombatSettings.Distance==0.5 and saved==1,'distance saved once')
captured.owner.saveSettings(captured.owner,true)
check(#sets==1 and saved==1,'nothing changed -> no writes')
item.children.Reset.fn({showMenu=function() end})
check(profile.Default.CombatSettings.Distance==0 and profile.Default.CombatSettings.EngageDistance==30 and saved==2,'Reset distances')
save_on_exit=false
local item2=Combat.new(trustSettings,{value='Default'},{},nil)
check(item2.buttons[1]=='Confirm' and item2.buttons[2]=='Reset','save-on-exit off: Confirm + Reset')
print('PASS: combat_page_test '..checks..' checks')
