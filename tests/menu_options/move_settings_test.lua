-- Move1: Movement menu "Measure from body edges" covers following, Mirror and combat;
-- Move Priority ranks combat positioning moves. Missing keys read as defaults.
local checks=0
local function check(v,label) checks=checks+1; assert(v,label) end
ActionPriority={low=0,default=1,medium=2,high=3}
local movement={}
windower={trust={settings={get_addon_settings=function() return {getSettings=function() return {movement=movement} end} end}},
    ffxi={get_player=function() return {index=1} end, get_mob_by_index=function(i)
        if i==1 then return {model_size=0.5} end
        if i==7 then return {model_size=0.5, distance=1.8^2} end
        if i==8 then return {model_size=0.5, distance=2.2^2} end
    end}}
S=function(t) local s={}; for _,v in ipairs(t) do s[v]=true end; return s end
package.loaded['cylibs/conditions/condition']={new=function() return {} end, TargetType={Enemy='Enemy',Ally='Ally'}}
local ms=require('cylibs/movement/movement_settings')
check(ms.edges()==true,'missing key -> edges on')
check(ms.priority()==ActionPriority.default,'missing key -> Normal')
movement.move_priority='High'; check(ms.priority()==ActionPriority.high,'High')
movement.move_priority='Low'; check(ms.priority()==ActionPriority.low,'Low')
movement.edge_distance=false; check(ms.edges()==false,'edges off')
movement.edge_distance=true
local cd=require('cylibs/util/combat_distance')
check(cd.effective(1,{model_size=0.5},true,{model_size=0.5})==2,'follow 1 yalm edge = 2 centre')
local C=require('cylibs/conditions/combat_distance')
-- Mirror 0.5 with edges -> centre 1.5: ally at 1.8 is beyond, never "too close".
local mirror=C.new(function() return 0.5 end, function() return true end, true)
check(mirror:is_satisfied(7)==true,'ally beyond edge mirror distance')
local near=C.new(function() return 2 end, function() return true end, true)
check(near:is_satisfied(8)==false,'within 3 centre -> no move, never backs away')
local centre=C.new(function() return 2 end, function() return false end, true)
check(centre:is_satisfied(8)==true,'edges off: 2.2 > 2')
print('PASS: move_settings_test '..checks..' checks')
