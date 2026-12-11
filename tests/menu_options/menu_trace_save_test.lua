-- A 2026-12-11: rendertrace save streams in chunks instead of one big string.
local T=require('cylibs/ui/diagnostics/menu_trace')
local now=0
T.set_clock(function() now=now+0.01 return now end)
T.start({register=function() return 1 end,unregister=function() end,images=nil})
for i=1,1005 do T.event('E',i) end
T.SaveChunk=100
local writes,biggest,text=0,0,{}
local ok=T.save('x.txt',function() return {write=function(_,b) writes=writes+1; if #b>biggest then biggest=#b end; text[#text+1]=b; return true end,close=function() end} end)
assert(ok,'save ok')
local body=table.concat(text)
local _,lines=body:gsub('\n','')
assert(writes>=11,'wrote in chunks: '..writes)
assert(body:find('\tE\t',1,true) or body:find('E',1,true),'events present')
local fail=T.save('x.txt',function() return {write=function() return nil,'disk full' end,close=function() end} end)
assert(fail==false,'write error reported')
T.stop()
print('PASS menu_trace_save_test writes='..writes..' lines='..lines)
