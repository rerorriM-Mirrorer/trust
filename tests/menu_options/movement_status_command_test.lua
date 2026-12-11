-- Move2 (A 2026-12-11): the Movement menu's Status button moved to //trust movement [status].
local f=assert(io.open('commands/GeneralCommands.lua'));local s=f:read('*a');f:close()
assert(s:find("add_command%('movement', self.handle_movement"),'movement command registered')
local body=assert(s:match('(function GeneralTrustCommands:handle_movement%(.-\nend)\n'))
local said
local env=setmetatable({GeneralTrustCommands={},addon_system_message=function(m)said=m end,
    windower={trust={movement={status=function()return 'received 3, accepted 2, ignored 1'end}}}},{__index=_G})
assert(load(body,'actual handle_movement','t',env))()
local h=env.GeneralTrustCommands.handle_movement
assert(h({},'movement')==true and said=='Movement | received 3, accepted 2, ignored 1')
said=nil;assert(h({},'movement','STATUS')==true and said:find('accepted 2'))
local ok,msg=h({},'movement','bogus');assert(ok==false and msg:find('Usage'))
env.windower.trust.movement=nil;assert(h({},'movement')==true and said=='Movement | initializing')
print('PASS movement_status_command_test 5')
