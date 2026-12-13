-- Tank2 (A 2026-12-13): EnemyTargets records the first target of monster actions and
-- asks the shared resolver; target_resolver.lua stays identical to enemybar2's.
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end
local now=10
local ents={[1]={id=1,index=1,x=0,y=0},[2]={id=2,index=2,x=5,y=0},
  [50]={id=50,index=50,x=3,y=3,spawn_type=16,status=1,facing=0,target_index=0},
  [60]={id=60,index=60,x=1,y=1,spawn_type=2}}
local ET=dofile('cylibs/battle/enemy_targets.lua')
local t=ET.new({get_mob_by_id=function(id) return ents[id] end,get_mob_by_index=function(i) return ents[i] end,clock=function() return now end})
check(t:observe({actor_id=50,targets={{id=2}}})==50,'monster hit recorded')
check(select(2,t:observe({actor_id=60,targets={{id=2}}}))==nil,'NPC/player actions ignored')
check(t:observe({actor_id=50,targets={{id=50}}})==nil,'self-target ignored')
check(t:observe({actor_id=50})==nil and t:observe(nil)==nil,'no targets: ignored')
local cands={ents[1],ents[2]}
local id,src=t:target_of(ents[50],cands)
check(id==2 and src=='hit','fresh hit answers')
now=11;t:observe({actor_id=50,targets={{id=1}}})
check(t:target_of(ents[50],cands)==1,'new hit moves the answer')
-- game field used when it is set (status 1)
ents[51]={id=51,index=51,x=0,y=5,spawn_type=16,status=1,target_index=2}
check(t:target_of(ents[51],cands)==2,'game field when set')
now=11+ET.ForgetSeconds+1
check(t:target_of(ents[50],cands)==nil and t.victims[50]==nil,'forgotten after ForgetSeconds')
local function read(p)local f=assert(io.open(p,'rb'));local s=f:read('*a');f:close();return s end
local ours=read('cylibs/util/target_resolver.lua')
local body=ours:gsub('^%-%-[^\n]*\n%-%-[^\n]*\n%-%-[^\n]*\n','',1)
local ok,theirs=pcall(read,'/home/claude/rerorrim-mirrorer/enemybar2/targetResolver.lua')
if ok then check(body==theirs,'resolver copy identical to enemybar2') end
print('enemy_targets_test: '..checks..' checks passed')
