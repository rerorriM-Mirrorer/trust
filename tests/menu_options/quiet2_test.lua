-- Quiet2 (A 2026-12-13): Siphon Messages Off hides Siphon progress (not problems);
-- Skillchains settings carry an Announce picker (Chat/Party/Off -> local/party/off).
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end
local function source(path)local f=assert(io.open(path));local s=f:read('*a');f:close();return s end
local src=source('cylibs/actions/elemental_siphon.lua')
local a=assert(src:find('        say = function(text, is_error)',1,true))
local b=assert(src:find('\n        end,',a,true))
local said={}
addon_system_message=function(t) said[#said+1]='msg:'..t end
addon_system_error=function(t) said[#said+1]='err:'..t end
local say=assert((loadstring or load)('return function(text, is_error)'..src:sub(src:find('\n',a,true),b)..' end'))()
state={SiphonMessagesMode={value='On'}}
say('Siphon: picked',false);check(said[1]=='msg:Siphon: picked','On shows progress')
state.SiphonMessagesMode.value='Off'
say('Siphon: restored',false);check(#said==1,'Off hides progress')
say('Siphon: no spirit',true);check(said[2]=='err:Siphon: no spirit','Off still shows problems')
state=nil;say('x',false);check(said[3]=='msg:x','no state: shows')
local smn=source('cylibs/trust/data/SMN.lua')
check(smn:find("state.SiphonMessagesMode = M{['description'] = 'Siphon Messages', 'On', 'Off'}",1,true),'mode, default On')
check(source('ui/TrustHud.lua'):find("'SiphonMessagesMode' })",1,true),'on the Summoning page')
local pc=source('ui/settings/menus/skillchains/PartyChainMenuItem.lua')
check(pc:find("local ANNOUNCE = { Chat = 'local', Party = 'party', Off = 'off' }",1,true),'announce mapping')
check(pc:find("{ view = 'announce', key = 'announce' }",1,true) and pc:find("'Skillchain messages'",1,true),'announce in Settings')
local qv=source('cylibs/actions/queue_view_model.lua')
check(not qv:find("string.format(' (%.0fs)'",1,true),'no running-time counter')
print('quiet2_test: '..checks..' checks passed')
