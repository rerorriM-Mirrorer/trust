-- Move5 + Target1 + Queue5 bits (A 2026-12-13): positioning resumes after the stick,
-- check interval setting, enemy-action checks, leader keeps its own target, chain hold
-- names the step, action packet trace.
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end
local function source(path)local f=assert(io.open(path));local s=f:read('*a');f:close();return s end

-- resume_positioning
local R=dofile('cylibs/movement/resume_positioning.lua')
local now,pos,engaged,enabled=0,{0,0},true,true
local opts={enabled=function()return enabled end,engaged=function()return engaged end,
 position=function()return pos end,clock=function()return now end}
local q={movement_suspended=true,control_state='Act'}
check(R.tick(q,opts)==false,'first tick anchors')
now=1;pos={0.1,0};check(R.tick(q,opts)==false and q.movement_suspended,'still waiting')
now=1.5;pos={1,0};R.tick(q,opts) -- moved: restart
now=3.4;check(R.tick(q,opts)==false and q.movement_suspended,'restart after moving')
now=3.6;check(R.tick(q,opts)==true and q.movement_suspended==false,'resumes after 2 s still')
q.movement_suspended=true;engaged=false;now=10;R.tick(q,opts);now=20
check(R.tick(q,opts)==false and q.movement_suspended,'not engaged: no resume')
engaged=true;enabled=false;R.tick(q,opts);now=30
check(R.tick(q,opts)==false and q.movement_suspended,'toggle off: no resume')
enabled=true;q.control_state='Paused';R.tick(q,opts);now=40
check(R.tick(q,opts)==false,'paused: no resume')
q.control_state='Active';q.parked=true;R.tick(q,opts);now=50
check(R.tick(q,opts)==false,'parked: no resume')

-- movement settings
ActionPriority={low=0,default=1,high=3,highest=999,interrupt=1001}
local movement={}
windower={trust={settings={get_addon_settings=function() return {getSettings=function() return {movement=movement} end} end}}}
package.loaded['cylibs/conditions/condition']={new=function() return {} end, TargetType={Enemy='Enemy',Ally='Ally'}}
local ms=dofile('cylibs/movement/movement_settings.lua')
check(ms.resume_positioning()==true and ms.check_seconds()==2,'defaults')
movement.resume_positioning=false;movement.check_seconds=1
check(ms.resume_positioning()==false and ms.check_seconds()==1,'saved')
movement.check_seconds=0.1;check(ms.check_seconds()==0.5,'clamped low')
movement.check_seconds=99;check(ms.check_seconds()==5,'clamped high')

-- CombatMode: enemy actions trigger a throttled check (method from source)
local csrc=source('cylibs/trust/roles/combat_mode.lua')
check(csrc:find('return require%(\'cylibs/movement/movement_settings\'%)%.check_seconds%(%)'),'cooldown from settings')
check(csrc:find('self:on_enemy_action(act)',1,true),'wired to the action event')
local a=assert(csrc:find('CombatMode.EnemyActionCategories',1,true))
local b=assert(csrc:find('\nfunction CombatMode:face_target',a,true))
CombatMode={}
state={CombatMode={value='Flank'}}
local clock=0;local real_clock=os.clock;os.clock=function()return clock end
assert((loadstring or load)(csrc:sub(a,b)))()
local calls=0
local role=setmetatable({addon_enabled={getValue=function()return true end},
 get_target=function()return{get_mob=function()return{id=77}end}end,
 check_gambits=function(_,g,p,ignore)calls=calls+1;assert(ignore==true)end},{__index=CombatMode})
role:on_enemy_action({actor_id=77,category=1})
check(calls==1,'auto-attack triggers')
role:on_enemy_action({actor_id=77,category=11});check(calls==1,'throttled')
clock=1;role:on_enemy_action({actor_id=99,category=11});check(calls==1,'other actor ignored')
role:on_enemy_action({actor_id=77,category=6});check(calls==1,'other category ignored')
role:on_enemy_action({actor_id=77,category=11});check(calls==2,'TP move triggers')
state.CombatMode.value='Off';clock=5;role:on_enemy_action({actor_id=77,category=1});check(calls==2,'Off: nothing')
os.clock=real_clock

-- Target1: the leader keeps its own target
local msrc=source('cylibs/conditions/target_mismatch.lua')
check(msrc:find('TargetMismatchCondition.LeaderChoosesTarget = true',1,true),'on by default')
package.loaded['cylibs/conditions/condition']={new=function() return {} end}
local Condition=setmetatable({},{__index=function() return function() return {} end end})
package.loaded['cylibs/conditions/condition']=setmetatable({new=function() return {} end},{__index=Condition})
package.loaded['cylibs/util/serializer_util']={}
local TM=dofile('cylibs/conditions/target_mismatch.lua')
local assist_id=1
windower.ffxi={get_player=function()return{id=1}end,get_mob_by_target=function()return{index=5}end}
player={party={get_assist_target=function()return{get_id=function()return assist_id end}end},
 trust={main_job={get_target=function()return{get_mob=function()return{index=9}end}end}}}
check(TM.is_satisfied(setmetatable({},{__index=TM}))==false,'leader: no snap back')
assist_id=2
check(TM.is_satisfied(setmetatable({},{__index=TM}))==true,'follower: still snaps to the leader target')

-- Queue5: chain hold names the step; Timed Out; trace
local ccsrc=source('cylibs/trust/chain/coordinator.lua')
check(ccsrc:find('return not (i == plan.index and plan.started), step',1,true),'holding returns the step')
local pcsrc=source('cylibs/trust/chain/party_chain.lua')
check(pcsrc:find("'for Skillchain: '..tostring(step and step.name",1,true),'hold reason names it')
local qsrc=source('cylibs/actions/action_queue.lua')
check(qsrc:find("self.timing_out then result = 'Timed Out'",1,true) and qsrc:find('self.timing_out = true',1,true),'cleanup reports Timed Out')
local T=dofile('cylibs/actions/action_trace.lua')
check(T.record({actor_id=1,category=6,param=7},1,2,0)==false,'off: nothing recorded')
T.set(true)
check(T.record({actor_id=2,category=13,param=595},1,2,1)==true and T.record({actor_id=3,category=1},1,2,1)==false,'pet kept, others not')
T.record({actor_id=1,category=4,param=172},1,2,2)
local tl=T.lines(3)
check(tl[1]=='me: category 4 (spell finish), param 172, 1.0s ago' and tl[2]:find('^pet: category 13'),tl[1])
for i=1,20 do T.record({actor_id=1,category=1},1,2,4) end
check(#T.entries==T.Size,'bounded')
T.set(false);check(#T.entries==0,'off clears')
print('move5_target1_test: '..checks..' checks passed')
