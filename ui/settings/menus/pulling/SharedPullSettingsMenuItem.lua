local MenuItem=require('cylibs/ui/menu/menu_item')
local ButtonItem=require('cylibs/ui/collection_view/items/button_item')
local ConfigEditor=require('ui/settings/editors/config/ConfigEditor')
local ConfigItem=require('ui/settings/editors/config/ConfigItem')
local BooleanConfigItem=require('ui/settings/editors/config/BooleanConfigItem')
local Shared=require('settings/shared_preferences')
local DisposeBag=require('cylibs/events/dispose_bag')
local ModesPage=require('ui/settings/menus/ModesPage')
local M={}
-- Fork (Page1, A 2026-12-11): main-menu Pulling opens one page, like Combat: the shared
-- Detection distance and Delay between pulls, then this character's pulling modes at
-- the bottom. The old Config button is gone; the lists stay as buttons.
M.Modes={'AutoPullMode','AutoCampMode','PullActionMode'}
M.Help={Distance='How far to look for enemies to pull (shared by this installation).',
    Delay='Seconds to wait between pulls (shared by this installation).'}
function M.new(addonSettings,trust,jobOwner,jobMode,modes)
    local menu=MenuItem.new(L{}, {},nil,'Pulling (shared)','Distance and lists are shared by this installation; modes are this character\'s. Changes save when you leave.')
    menu.disposeBag=DisposeBag.new()
    menu.destroy=function(self)self.disposeBag:destroy();MenuItem.destroy(self)end
    local function rebuild()
        local owner,err=Shared.shared():owner('Pulling')
        if not owner then addon_system_error(err);return end
        menu.disposeBag:destroy();menu.disposeBag=DisposeBag.new()
        for name,child in pairs(menu.childMenuItems)do
            if name~='Reload' then if child.destroy then child:destroy()end;menu.childMenuItems[name]=nil end
        end
        local function refreshOnOpen(child)
            local construct=child.contentViewConstructor
            if construct then child.contentViewConstructor=function(...)
                if owner.reloadSettings then
                    local ok,why=owner:reloadSettings()
                    if not ok then addon_system_error(why);return nil end
                end
                return construct(...)
            end end
        end
        local mode={value='Default'}
        local old=require('ui/settings/menus/pulling/PullSettingsMenuItem')
        local helper=setmetatable({trust_settings=owner,trust_settings_mode=mode,dispose_bag=menu.disposeBag}, {__index=old})
        menu:setChildMenuItem('Targets',require('ui/settings/menus/pulling/PullTargetsMenuItem').new(owner,mode))
        menu:setChildMenuItem('Target IDs',require('ui/settings/menus/pulling/PullTargetIDsMenuItem').new(owner,mode))
        menu:setChildMenuItem('Exclusions',helper:getBlacklistMenuItem())
        -- The page itself: shared distance/delay, then the modes.
        menu.contentViewConstructor=function(_,info)
            return ModesPage.editor({
                rows=L{
                    ConfigItem.new('Distance',0,50,1,function(v)return v..' yalms'end,'Detection distance'),
                    ConfigItem.new('Delay',0,50,1,function(v)return v..' seconds'end,'Delay between pulls'),
                },
                read=function()
                    local pull=owner:getSettings().Default.PullSettings
                    return {Distance=pull.Distance,Delay=pull.Delay or 0}
                end,
                write=function(changed)
                    local pull=owner:getSettings().Default.PullSettings
                    for key,value in pairs(changed)do pull[key]=value end
                    return owner:saveSettings(true)
                end,
                modes=M.Modes,help=M.Help,infoView=info,
            })
        end
        menu:setChildMenuItem('Source',MenuItem.new(L{ButtonItem.default('Save')},{},function(_,info)
            return ConfigEditor.new(addonSettings,addonSettings:getSettings(),L{BooleanConfigItem.new('use_shared_pulling','Use shared pulling setup on this character')},info)
        end,'Pulling source','Off uses this character\'s existing job/profile lists and configuration. Job actions always remain job-owned.'))
        menu:setChildMenuItem('Import Job',MenuItem.action(function(parent)
            local legacy=jobOwner:getSettings()[jobMode.value].PullSettings
            local value={};for _,k in ipairs({'Targets','TargetIds','Blacklist','Distance','Delay'})do value[k]=legacy[k] or ((k=='Distance' and 30) or (k=='Delay' and 0) or {})end
            local ok,why=Shared.shared():update('Pulling',value)
            if not ok then addon_system_error(why);return end
            rebuild();parent:showMenu(menu)
        end,'Import Job list','Replace shared targets/exclusions/config with this job profile. Does not change its pulling actions or enable pulling.'))
        menu:setChildMenuItem('Clear Targets',MenuItem.action(function(parent)
            local data,source=Shared.shared():read();if not data then addon_system_error(source);return end
            data.Pulling.Targets={};data.Pulling.TargetIds={}
            local ok,err=Shared.shared():update('Pulling',data.Pulling,{source=source})
            if not ok then addon_system_error(err);return end
            rebuild();parent:showMenu(menu)
        end,'Clear shared targets','Empty shared target names and IDs. Exclusions and job actions remain.'))
        -- A: commands and other clients can change shared data after this
        -- long-lived menu was built. Reload before a new view captures values.
        for _,name in ipairs({'Targets','Target IDs','Exclusions'})do
            refreshOnOpen(menu.childMenuItems[name])
        end
        refreshOnOpen(menu)
        local exclusions=menu.childMenuItems.Exclusions
        if exclusions.childMenuItems and exclusions.childMenuItems.Add then refreshOnOpen(exclusions.childMenuItems.Add)end
        -- A: explicit order also survives Reload, which reuses its own item.
        menu.buttonItems=L{ButtonItem.default('Targets'),
            ButtonItem.default('Target IDs'),ButtonItem.default('Exclusions'),ButtonItem.default('Source'),
            ButtonItem.default('Import Job'),ButtonItem.default('Clear Targets'),ButtonItem.default('Reload')}
    end
    menu:setChildMenuItem('Reload',MenuItem.action(function(parent)rebuild();parent:showMenu(menu)end,'Reload Pulling','Discard old editor drafts and read the latest shared setup.'))
    rebuild()
    return menu
end
return M
