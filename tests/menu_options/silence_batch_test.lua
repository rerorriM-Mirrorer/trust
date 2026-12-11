-- Silence1 batch (A 2026-12-11): no spells while silenced; SMN summons/siphon/ward swaps
-- wait; Echo Drops (off) added before self Silena by a fork migration; distances floor at 0.2 centre; chain grace default 0 with a one-time bump.
local checks=0
local function check(v,label) checks=checks+1; assert(v,label) end
local function src(p) local f=assert(io.open(p)); local s=f:read('*a'); f:close(); return s end

check(src('cylibs/battle/spell.lua'):find("'mute', 'silence', 'Invisible'",1,true),'spells blocked while silenced')
local smn=src('cylibs/trust/data/SMN.lua')
check(smn:find('if self:is_silenced() then\n\t\treturn\n\tend',1,true),'avatar check waits while silenced')
check(smn:find("return false, 'Silenced: Elemental Siphon needs a spirit summon.'",1,true),'siphon refused while silenced')
local ward=src('cylibs/battle/abilities/blood_pact_ward.lua')
check(ward:find("HasPetCondition.new(L{ avatar })",1,true),'ward swap needs no silence or avatar out')
check(ward:find("local ConditionalCondition = require('cylibs/conditions/conditional')",1,true),'ConditionalCondition required locally (not a global; Test22 load failure)')
check(src('cylibs/trust/chain/coordinator.lua'):find('grace = 0, ',1,true),'grace default 0')
check(src('cylibs/trust/chain/party_chain.lua'):find('self.settings.grace = 0',1,true),'saved grace bumped once')
check(not src('cylibs/trust/chain/coordinator.lua'):find('\n    timing_version =',1,true),'timing_version not a default')
check(src('cylibs/ui/input/chat_input.lua'):find('Command: "..tostring(command)',1,true),'gearswap warning names the command')
for _,job in ipairs({'WHM','SCH'}) do
  local s=src('settings/default/'..job..'.lua')
  local e=s:find('UseItem.new("Echo Drops"',1,true); local sil=s:find('Spell.new("Silena"',1,true)
  check(e and sil and e<sil and s:find('L{"Items"}, false)',1,true),job..' default Echo Drops off, before Silena')
end

-- Migration, with small Windower-like lists.
local lm={}; lm.__index=lm
function L(t) t=t or {}; return setmetatable(t,lm) end
function lm:it() local i=0; return function() i=i+1; return self[i] end end
function lm:contains(v) for _,x in ipairs(self) do if x==v then return true end end return false end
function lm:insert(i,v) table.insert(self,i,v) end
list={subtract=function(a,b) local r=L{}; for _,x in ipairs(a) do if not b:contains(x) then r[#r+1]=x end end; return r end}
function T(t) return setmetatable({},{__index={keyset=function() local r=L{}; for k in pairs(t) do r[#r+1]=k end; return r end}}) end
local function ability(name,item) return {get_name=function() return name end, get_item_name=item and function() return item end or nil} end
local function gambit(target,ab,enabled) return {getAbility=function() return ab end,getAbilityTarget=function() return target end,enabled=enabled} end
Gambit={new=function(target,conds,ab,ct,tags,enabled) return gambit(target,ab,enabled) end}
GambitCondition={new=function() return {} end}; HasBuffsCondition={new=function() return {} end}
ItemCountCondition={new=function() return {} end}
UseItem={new=function(name) return ability(name,name) end}
for _,m in ipairs({'cylibs/gambits/gambit_target','cylibs/battle/abilities/blood_pact_ward','cylibs/battle/abilities/blood_pact_magic','cylibs/util/localization_util'}) do package.loaded[m]=package.loaded[m] or {} end
for line in io.lines('settings/migrations/Migrations-Include.lua') do
  local m=line:match("require%('([^']*)'%)")
  if m and m~='settings/migrations/migration' then package.loaded[m]=package.loaded[m] or {} end
end
package.loaded['cylibs/gambits/gambit']=Gambit
local M=require('settings/migrations/Migrations-Include')
local mig=M.Migration_Fork_EchoDrops1.new()
local gambits=L{ gambit('Ally',ability('Paralyna')), gambit('Self',ability('Silena')), gambit('Ally',ability('Silena')) }
local ts={jobNameShort='WHM', getSettings=function(self) return self.s end, s={Version=3, Migrations=L{}, Default={StatusRemovalSettings={Gambits=gambits}}}}
check(mig:shouldPerform(ts),'runs for WHM')
check(not mig:shouldPerform({jobNameShort='WAR'}),'skips WAR')
mig:perform(ts)
check(#gambits==4 and gambits[2]:getAbility():get_item_name()=='Echo Drops' and gambits[2].enabled==false,'Echo Drops inserted before self Silena, off')
mig:perform(ts)
check(#gambits==4,'not inserted twice')
check(mig:getMigrationCode()=='Migration_Fork_EchoDrops1','migration code')

-- Distance floor.
package.loaded['cylibs/util/combat_distance']=nil
windower={ffxi={get_player=function() return nil end}}
local cd=require('cylibs/util/combat_distance')
check(cd.effective(0,nil,false)==0.2,'0 without edges floors at 0.2')
check(cd.effective(0,{model_size=0.5},true,{model_size=0.5})==1,'0 with edges = touching')
print('PASS silence_batch_test '..checks..' checks')
