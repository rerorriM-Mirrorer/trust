-- Chain4 + Spirit1 (A 2026-12-13): a pact Cioara can't pay for isn't a ready closer;
-- Assault only fires with an avatar out (not a siphon spirit).
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end
local function source(path)local f=assert(io.open(path));local s=f:read('*a');f:close();return s end
local src=source('cylibs/trust/chain/coordinator.lua')
local a=assert(src:find('coordinator.BP_MP_MARGIN = 0',1,true))
local b=assert(src:find('\nfunction coordinator:bp_recast_ready',a,true))
coordinator={}
assert((loadstring or load)(src:sub(a,b)))()
local me={res={job_abilities={[100]={en='Predator Claws',mp_cost=164},[101]={en='Free',mp_cost=0}}}}
setmetatable(me,{__index=coordinator})
check(me:bp_mp_short(100,{vitals={mp=100}})=='not enough MP for Predator Claws (100/164)','short')
check(me:bp_mp_short(100,{vitals={mp=164}})==nil,'exactly enough')
check(me:bp_mp_short(101,{vitals={mp=0}})==nil,'no cost')
check(me:bp_mp_short(999,{vitals={mp=0}})==nil,'unknown pact: not blocked')
coordinator.BP_MP_MARGIN=50
check(me:bp_mp_short(100,{vitals={mp=200}})~=nil,'margin')
check(src:find("ready = blocker == nil and self:bp_mp_short(id, player) == nil",1,true),'offers use it')

local smn=source('cylibs/entity/jobs/SMN.lua')
check(smn:find("ability:get_name() == 'Assault'",1,true) and smn:find('HasPetCondition.new(Summoner.AvatarNames)',1,true),'Assault needs an avatar')
local names=assert(smn:match('Summoner.AvatarNames = (L{.-})'))
for _,n in ipairs({'Garuda','Carbuncle','Cait Sith','Siren','Odin'}) do check(names:find("'"..n.."'",1,true),n) end
check(not names:find('Spirit',1,true),'no spirits')
print('chain4_spirit1_test: '..checks..' checks passed')
