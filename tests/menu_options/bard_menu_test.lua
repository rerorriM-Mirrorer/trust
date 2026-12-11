-- Bard1: Song Sets buttons (no Edit/Modes), Config page = song settings + Bard modes at the
-- bottom, saved through an owner adapter (changed modes via handle_set, settings once);
-- Songs is the first entry of the job menu.
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end
local function list(t) t=t or {}
    t.append=function(self,v) self[#self+1]=v end
    t.insert=function(self,i,v) table.insert(self,i,v) end
    t.it=function(self) local i=0; return function() i=i+1; return self[i] end end
    t.length=function(self) return #self end
    t.sort=function(self) table.sort(self); return self end
    t.filter=function(self,f) local o=list(); for _,v in ipairs(self) do if f(v) then o:append(v) end end; return o end
    t.contains=function(self,x) for _,v in ipairs(self) do if v==x then return true end end; return false end
    return t end
L=function(t) return list(t) end
T=function(t) return setmetatable({},{__index=function(_,k) if k=='keyset' then return function() local r={}; for n in pairs(t) do r[#r+1]=n end; return r end end; return t[k] end}) end
i18n={translate=function(k) return k end}
local errors={}; addon_system_error=function(m) errors[#errors+1]=m end
addon_system_message=function() end
local function mode(value, options, description) return {value=value, description=description, options=function() return options end,
    get_description=function(_,v) return v=='Auto' and 'Sing songs.' or nil end} end
state={AutoSongMode=mode('Auto',{'Off','Auto'},'Auto Songs'), AutoClarionCallMode=mode('Off',{'Off','Auto'},'Use Clarion Call'),
    AutoNitroMode=mode('Auto',{'Auto','Off'},'Use Nitro'), AutoPianissimoMode=mode('Off',{'Off','Auto'},'Pianissimo Songs'),
    SongSet={value='Default',set=function(self,v) self.value=v end}}
local sets={}; handle_set=function(name,value) sets[#sets+1]=name..'='..value; state[name].value=value end
local save_on_exit=true
package.loaded['cylibs/ui/menu/menu_preferences']={get=function(k) if k=='save_on_exit' then return save_on_exit end end}
package.loaded['cylibs/ui/collection_view/items/button_item']={default=function(n) return n end, localized=function(n) return n end}
package.loaded['cylibs/events/dispose_bag']={new=function() return {add=function() end,destroy=function() end} end}
package.loaded['cylibs/events/value_relay']={new=function(v) return {value=v,getValue=function(s) return s.value end,setValue=function(s,n) s.value=n end,
    onValueChanged=function() return {addAction=function() end} end} end}
local captured
package.loaded['ui/settings/editors/config/ConfigEditor']={new=function(owner,view,items,info,validator)
    captured={owner=owner,view=view,items=items}
    return {getDelegate=function() return {didMoveCursorToItemAtIndexPath=function() return {addAction=function(_,f) captured.move=f end} end} end}
end}
package.loaded['ui/settings/editors/config/ConfigItem']={new=function(key,...) return {key=key,kind='slider'} end}
package.loaded['ui/settings/editors/config/BooleanConfigItem']={new=function(key) return {key=key,kind='bool'} end}
package.loaded['ui/settings/editors/config/PickerConfigItem']={new=function(key,value,options,fmt,label) return {key=key,kind='picker',label=label} end}
for _,n in ipairs({'ui/themes/ffxi/FFXIAssetManager','ui/themes/ffxi/FFXIPickerView','cylibs/ui/collection_view/index_path',
    'ui/settings/menus/ModesMenuItem','ui/settings/editors/config/MultiPickerConfigItem','ui/settings/editors/config/TextInputConfigItem'}) do
    package.loaded[n]={}
end
package.loaded['ui/settings/menus/songs/SongSettingsMenuItem']={new=function(_,_,_,name) return {songSetName=name,setSongSetName=function(s,n) s.songSetName=n end} end}
local MenuItem={}; MenuItem.__index=MenuItem
function MenuItem.new(buttons,children,ctor,title,desc) return setmetatable({buttons=buttons,children={},ctor=ctor,title=title},MenuItem) end
function MenuItem:setChildMenuItem(n,c) self.children[n]=c
    local found=false; for _,b in ipairs(self.buttons) do if b==n then found=true end end
    if not found then self.buttons[#self.buttons+1]=n end end
function MenuItem.action(fn,_,_,_,enabled) return {fn=fn,enabled=enabled} end
function MenuItem:destroy() end
package.loaded['cylibs/ui/menu/menu_item']=MenuItem

local Sets=require('ui/settings/menus/songs/SongSetsMenuItem')
local saved=0
local profile={Default={SongSettings={ResingDuration=75,ResingMissingSongs=false,DummySongThreshold=2,SongSets={Default={},Leveling={}}}}}
local trustSettings={getSettings=function() return profile end, saveSettings=function() saved=saved+1; return true end}
local item=Sets.new(trustSettings,{value='Default'},{},{})
local names=table.concat(item.buttons,',')
check(names=='Create,Delete,Config,Preview,Gambits','buttons: no Edit or Modes ('..names..')')
check(item.children.Edit==nil and item.children.Modes==nil,'no Edit/Modes children')

local config=item.children.Config
check(#config.buttons==0,'save-on-exit on: Config has no Confirm')
config.ctor(nil,{setDescription=function(_,d) captured.help=d end})
local keys={}; for i,c in ipairs(captured.items) do keys[i]=c.key end
check(table.concat(keys,',')=='ResingDuration,ResingMissingSongs,DummySongThreshold,AutoSongMode,AutoClarionCallMode,AutoNitroMode,AutoPianissimoMode','row order: settings then modes')
check(captured.items[4].label=='Auto Songs','mode label from its description')
captured.move({section=4,row=1})
check(captured.help=='Auto Songs: Sing songs.','mode row help')
captured.move({section=1,row=1})
check(captured.help:find('75s',1,true)~=nil,'setting row help')
captured.view.AutoNitroMode='Off'; captured.view.ResingDuration=60
check(captured.owner.saveSettings(captured.owner,true)==true,'save ok')
check(#sets==1 and sets[1]=='AutoNitroMode=Off','only the changed mode is set')
check(profile.Default.SongSettings.ResingDuration==60 and saved==1,'setting saved once')
captured.owner.saveSettings(captured.owner,true)
check(#sets==1 and saved==1,'nothing changed -> no writes')
captured.view.DummySongThreshold=3; captured.owner.saveSettings(captured.owner,true)
check(#errors==1 and profile.Default.SongSettings.DummySongThreshold==3,'threshold change warns and saves')

-- Delete moves the current set off the one being deleted.
state.SongSet.value='Leveling'; item.selectedSetName:setValue('Leveling')
item.children.Delete.fn({showMenu=function() end})
check(profile.Default.SongSettings.SongSets.Leveling==nil and state.SongSet.value=='Default','current set moved before delete')

save_on_exit=false
local item2=Sets.new(trustSettings,{value='Default'},{},{})
check(item2.children.Config.buttons[1]=='Confirm','save-on-exit off: Config has Confirm')

-- Songs is inserted first in the job menu.
local f=assert(io.open('ui/TrustHud.lua')); local hud=f:read('*a'); f:close()
check(hud:find("menuItems:insert(1, ButtonItem.default('Songs', 18))",1,true)~=nil,'Songs inserted at the top')
print('PASS: bard_menu_test '..checks..' checks')
