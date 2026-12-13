-- Move4 (A 2026-12-13): Move Priority Higher/Highest, and the queue cancelling the running
-- Trust action for a Highest move (never the player's own, never another Highest).
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end
local function source(path)local f=assert(io.open(path));local s=f:read('*a');f:close();return s end
ActionPriority={low=0,default=1,medium=2,high=3,highest=999,manual=1000}
-- interrupt level comes from action.lua itself
local asrc=source('cylibs/actions/action.lua')
ActionPriority.interrupt=tonumber(asrc:match('ActionPriority%.interrupt = (%d+)'))
check(ActionPriority.interrupt and ActionPriority.interrupt>ActionPriority.manual,'interrupt above manual')

local movement={}
windower={trust={settings={get_addon_settings=function() return {getSettings=function() return {movement=movement} end} end}}}
package.loaded['cylibs/conditions/condition']={new=function() return {} end, TargetType={Enemy='Enemy',Ally='Ally'}}
local ms=dofile('cylibs/movement/movement_settings.lua')
check(table.concat(ms.PriorityOptions,',')=='Low,Normal,High,Higher,Highest','options')
movement.move_priority='Higher'; check(ms.priority()==ActionPriority.highest,'Higher = cures/songs level')
movement.move_priority='Highest'; check(ms.priority()==ActionPriority.interrupt,'Highest = interrupt')

local src=source('cylibs/actions/action_queue.lua')
local function method(name)
 local a=assert(src:find('function ActionQueue:'..name..'(',1,true))
 local b=assert(src:find('\nend\n',a,true))
 return src:sub(a,b+4)
end
ActionQueue={}
assert((loadstring or load)(method('interrupt_for')))()
local function act(name,p,manual)
 local a={name=name,priority=p,manual=manual}
 function a:getpriority() return self.priority end
 function a:cancel() self.cancelled=true; if self.queue_owner then self.queue_owner.current_action=nil end end
 return a
end
local q=setmetatable({},{__index=ActionQueue})
q.current_action=act('Cure IV',ActionPriority.highest); q.current_action.queue_owner=q
local cure=q.current_action
check(q:interrupt_for(act('Flank',ActionPriority.interrupt))==true and cure.cancelled,'Highest move cancels a running cure')
check(q.interrupting==false,'flag cleared')
q.current_action=act('Myrr song',ActionPriority.highest)
check(q:interrupt_for(act('Flank',ActionPriority.highest))==false and not q.current_action.cancelled,'Higher never interrupts')
q.current_action=act('Your Cure',ActionPriority.manual,true)
check(q:interrupt_for(act('Flank',ActionPriority.interrupt))==false and not q.current_action.cancelled,"player's own action kept")
q.current_action=act('Flank',ActionPriority.interrupt)
check(q:interrupt_for(act('Flank 2',ActionPriority.interrupt))==false,'a Highest move does not cancel another')
q.current_action=nil
check(q:interrupt_for(act('Flank',ActionPriority.interrupt))==false,'idle: nothing to cancel')
-- push_action calls it only when something is running, after queueing.
check(src:find('self:on_action_queued():trigger(self)\n\t\t-- Fork (Move4',1,true),'push_action wires interrupt_for')
check(src:find("if self.interrupting then result = 'Interrupted'",1,true),'Last says Interrupted')
print('move_interrupt_test: '..checks..' checks passed')
