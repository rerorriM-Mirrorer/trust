L=function(t)return t or {}end
local function node(buttons,children,construct,title,description)
    return {buttons=buttons,childMenuItems=children or {},contentViewConstructor=construct,titleText=title,descriptionText=description,
        setChildMenuItem=function(self,k,v)self.childMenuItems[k]=v end,destroy=function()end}
end
local Menu={new=node,action=function(fn,title,description)local m=node(nil,nil,nil,title,description);m.callback=fn;return m end,destroy=function()end}
package.loaded['cylibs/ui/menu/menu_item']=Menu
package.loaded['cylibs/ui/collection_view/items/button_item']={default=function(k)return k end}
package.loaded['ui/settings/editors/config/ConfigEditor']={new=function(owner,values,items)return {owner=owner,values=values,items=items}end}
package.loaded['ui/settings/editors/config/ConfigItem']={new=function(key)return{key=key,getKey=function()return key end}end}
package.loaded['ui/settings/editors/config/BooleanConfigItem']={new=function(key)return key end}
package.loaded['cylibs/events/dispose_bag']={new=function()return{destroy=function()end}end}
package.loaded['ui/settings/editors/config/PickerConfigItem']={new=function(key)return key end}
local modeSets={}
state={AutoPullMode={value='Off',description='Pull Monsters to Fight',options=function()return{'Off','Auto'}end}}
handle_set=function(name,value)modeSets[#modeSets+1]=name..'='..value;state[name].value=value end
local pulling={Targets={'shared'},TargetIds={},Blacklist={'excluded'},Distance=30,Delay=0}
local pullOwner={getSettings=function()return{Default={PullSettings=pulling}}end}
local soundValues={disabled=true};local soundOwner={getSettings=function()return soundValues end}
local writes={}
local store={owner=function(_,section)return section=='Pulling' and pullOwner or soundOwner end,
    read=function()return{Pulling=pulling}end,update=function(_,section,value)writes[#writes+1]={section,value};return true end}
package.loaded['settings/shared_preferences']={shared=function()return store end}
local targetOwners={}
for _,path in ipairs({'PullTargetsMenuItem','PullTargetIDsMenuItem'})do
    package.loaded['ui/settings/menus/pulling/'..path]={new=function(owner,mode)targetOwners[#targetOwners+1]=owner;assert(mode.value=='Default');return node()end}
end
package.loaded['ui/settings/menus/pulling/PullSettingsMenuItem']={getBlacklistMenuItem=function(self)assert(self.trust_settings==pullOwner);return node()end}
local addon={getSettings=function()return{use_shared_pulling=true}end}
local job={getSettings=function()return{Solo={PullSettings={Targets={'legacy'},Blacklist={},TargetIds={},Distance=12,Delay=2,Gambits={'action'}}}}end}
local menu=require('ui/settings/menus/pulling/SharedPullSettingsMenuItem').new(addon,{},job,{value='Solo'}, {})
local c=menu.childMenuItems
-- Fork (Page1): the Pulling page itself shows shared Distance/Delay then modes; no Config button.
assert(menu.buttonItems[1]=='Targets' and menu.buttonItems[7]=='Reload' and #menu.buttonItems==7)
assert(c.Targets and c['Target IDs'] and c.Exclusions and not c.Config and c.Source and c['Import Job'] and c['Clear Targets'] and c.Reload and not c.Actions)
local page=menu.contentViewConstructor()
assert(targetOwners[1]==pullOwner and page.values.Distance==30 and page.values.AutoPullMode=='Off')
assert(page.items[1]~=nil and page.items[3]=='AutoPullMode','rows: Distance, Delay, then modes')
local pageSaves=0;pullOwner.saveSettings=function()pageSaves=pageSaves+1;return true end
page.values.Delay=5;page.values.AutoPullMode='Auto';assert(page.owner.saveSettings(page.owner,true))
assert(pulling.Delay==5 and pageSaves==1 and modeSets[1]=='AutoPullMode=Auto' and #modeSets==1)
assert(page.owner.saveSettings(page.owner,true) and pageSaves==1 and #modeSets==1,'unchanged page wrote again')
assert(c.Source.contentViewConstructor().owner==addon)
local parent={showMenu=function(_,shown)assert(shown==menu)end}
c['Import Job'].callback(parent)
assert(menu.buttonItems[1]=='Targets' and #menu.buttonItems==7,'rebuild changed menu order')
assert(writes[1][1]=='Pulling' and writes[1][2].Targets[1]=='legacy' and writes[1][2].Distance==12 and not writes[1][2].Gambits)
-- Sounds is no longer its own menu; config_menu_sound_test.lua covers the shared sound option.
local f=assert(io.open('ui/settings/menus/ConfigSettingsMenuItem.lua'));local source=f:read('*a');f:close()
assert(not source:find('getSoundSettingsMenuItem',1,true) and not source:find("'Sounds', 18",1,true),'Sounds menu is gone from Config')
print('PASS actual shared menus: shared target/config/sound owners, per-character source choice, explicit import without actions, scope and reload controls')

-- Actual job Pulling constructor/reload hides Config for shared and legacy scope.
local file=assert(io.open('ui/settings/menus/pulling/PullSettingsMenuItem.lua'))
local jobSource=file:read('*a');file:close()
local Job={};Job.__index=Job
Job.getBlacklistMenuItem=function()return node()end
Job.getModesMenuItem=function()return node()end
local sharedMode=true
local jobMenuEnv=setmetatable({PullSettingsMenuItem=Job,
    MenuItem={new=function(buttons,children,...)local m=node(buttons,children,...);m.buttonItems=buttons;return m end},
    ButtonItem={default=function(k)return k end,localized=function(k)return k end},
    i18n={translate=function(k)return k end},
    DisposeBag={new=function()return{}end},
    PullTargetsMenuItem={new=function()return node()end},PullTargetIDsMenuItem={new=function()return node()end},
    PullActionMenuItem={new=function()return node()end},
    require=function(name)assert(name=='settings/shared_preferences');return{enabled=function()return sharedMode end}end,
},{__index=_G})
for _,name in ipairs({'new','reloadSettings'})do
 local body=assert(jobSource:match('(function PullSettingsMenuItem[.:]'..name..'%(.-)\nfunction PullSettingsMenuItem'))
 assert(load(body,'actual job Pulling '..name,'t',jobMenuEnv))()
end
for _,scope in ipairs({true,false})do
 sharedMode=scope
 local m=Job.new({}, {role_with_type=function()return{}end},'SMN',{}, {}, {})
 assert(not m.childMenuItems.Config)
 for _,button in ipairs(m.buttonItems)do assert(button~='Config')end
 -- Page2: no modes on the job's Pulling (they're on main-menu Pulling).
 assert(m.childMenuItems.Actions and not m.childMenuItems.Modes and not m.contentViewConstructor)
 for _,button in ipairs(m.buttonItems)do assert(button~='Modes')end
 m:reloadSettings();assert(not m.childMenuItems.Config)
end
print('PASS main Pulling Config-first rebuild and job Pulling Config hidden in shared/legacy layouts')
