-- Flash1: a menu image whose picture path was just set stays hidden for that frame and
-- shows on the next rendered frame; flashfix off restores the old same-frame show.
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end
L=function(t)local l=t or {};l.length=function(self)return #self end;l.append=function(self,v)self[#self+1]=v end;return l end
local Image={new=function()local img={path_='',visible_=false}
  function img:fit()end;function img:hide()self.visible_=false end;function img:draggable()end
  function img:path(p) if p then self.path_=p end; return self.path_ end
  function img:visible(v) self.visible_=v end
  function img:repeat_xy()end;function img:pos()end;function img:size()end;function img:alpha()end
  function img:destroy()end;return img end}
package.loaded['images']=Image
package.loaded['cylibs/util/images/image_loader']={}
-- Real Render with a fake windower prerender event.
local prerenderCallback
windower={register_event=function(name,f) assert(name=='prerender'); prerenderCallback=f; return 1 end, unregister_event=function()end}
local actions={}
package.loaded['cylibs/events/Luvent']={newEvent=function() return {addAction=function(_,f) actions[#actions+1]=f; return f end,
  trigger=function() for _,f in ipairs(actions) do f() end end, removeAllActions=function() end} end}
renderer=nil
local Render=dofile('cylibs/ui/views/render.lua')
package.loaded['cylibs/ui/views/render']=Render
-- Minimal View: visible, no superview, layout flag.
local bag={destroyables=L{}};function bag:add()end;function bag:addAny()end
local View={}
View.__index=View
function View.new() return setmetatable({needsLayout=true,visible=true},View) end
function View:getDisposeBag() return bag end
function View:setNeedsLayout() self.needsLayout=true end
function View:layoutIfNeeded() if not self.needsLayout then return false end; self.needsLayout=false; return true end
function View:isVisible() return self.visible end
function View:getAbsolutePosition() return {x=0,y=0} end
function View:getSize() return {width=10,height=10} end
function View:destroy() end
package.loaded['cylibs/ui/views/view']=View
local ImageView=dofile('cylibs/ui/image_view.lua')

Render.shared()
local function frame() prerenderCallback() end
frame() -- frame 1
local v=ImageView.new(1,1,255)
v:loadImage('row.png')
v:setNeedsLayout(); v:layoutIfNeeded()
check(v.image.visible_==false,'hidden in the frame its path was set')
frame() -- frame 2: the per-frame layout shows it
check(v.image.visible_==true,'shown on the next frame')
-- Same path again: nothing reloads, stays shown.
v:loadImage('row.png'); v:setNeedsLayout(); v:layoutIfNeeded()
check(v.image.visible_==true,'unchanged path keeps showing')
-- Path set during a prerender (after the frame counter bumped) still waits a full frame.
actions[#actions+1]=function() if not v.loadedDuringFrame then v.loadedDuringFrame=true; v:loadImage('other.png') end end
frame() -- frame 3: loads 'other.png' after the image's own layout action ran
v:setNeedsLayout(); v:layoutIfNeeded()
check(v.image.visible_==false,'path set mid-frame: hidden this frame')
frame() -- frame 4
check(v.image.visible_==true,'path set mid-frame: shown next frame')
-- Toggle off: same-frame show as before.
ImageView.DeferShow=false
local w=ImageView.new(1,1,255); w:loadImage('x.png'); w:setNeedsLayout(); w:layoutIfNeeded()
check(w.image.visible_==true,'flashfix off: shown at once')
check(Render.shared():getFrame()==4,'frame counter')
print('PASS: flash_fix_test '..checks..' checks')
