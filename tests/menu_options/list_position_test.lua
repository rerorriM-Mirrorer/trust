-- List1 (A 2026-12-11): toggling keeps the list where it was; Move Up/Down scrolls to follow.
local checks=0
local function check(v,label) checks=checks+1; assert(v,label) end
local src=io.open('cylibs/ui/picker/picker_view.lua'):read('*a')
local function fn(name) return assert(src:match('(function PickerView:'..name..'%(.-\nend)\n'), name) end
L=function(t) t=t or {}; return t end
IndexPath={new=function(s,r) return {section=s,row=r} end}
local fakeScroll={}
package.loaded['cylibs/ui/scroll_view/scroll_view']=fakeScroll
local PickerView={}
local env=setmetatable({PickerView=PickerView,IndexPath=IndexPath,L=L},{__index=_G})
assert(load(fn('reloadKeepingPosition'),nil,'t',env))()
assert(load(fn('scrollRowIntoView'),nil,'t',env))()

-- 30 rows, 16 px each, view shows 10 rows; offset y=8 means row 1 at the top.
local function list(rows)
  local v={offset={x=0,y=8},cursor={section=1,row=1},selected=nil,rows=rows}
  v.getContentOffset=function(self) return self.offset end
  v.setContentOffset=function(self,x,y) self.offset={x=x,y=y} end
  v.getScrollDelta=function() return 16 end
  v.getPadding=function() return {top=8,bottom=8} end
  v.getSize=function() return {height=176} end
  v.reload=function(self) self.offset={x=0,y=8}; self.cursor={section=1,row=1}; self.selected=nil; self.reloads=(self.reloads or 0)+1 end
  v.getDataSource=function(self) return {numberOfItemsInSection=function() return self.rows end} end
  v.getDelegate=function(self) return {
    getCursorIndexPath=function() return self.cursor end,
    setCursorIndexPath=function(_,p) self.cursor=p end,
    getSelectedIndexPaths=function() return self.selected and {self.selected} or {} end,
    selectItemAtIndexPath=function(_,p) self.selected=p end } end
  setmetatable(v,{__index=PickerView})
  return v
end
fakeScroll.scrollForward=function(self) self.offset={x=0,y=math.max(self.offset.y-16, -(30*16+8-176))} end
fakeScroll.scrollBack=function(self) self.offset={x=0,y=math.min(self.offset.y+16, 8)} end

local v=list(30); v.offset={x=0,y=8-16*12}; v.cursor={section=1,row=17}; v.selected={section=1,row=17}
v:reloadKeepingPosition()
check(v.reloads==1 and v.offset.y==8-16*12,'scroll position kept after toggle')
check(v.cursor.row==17 and v.selected.row==17,'cursor and selection kept')

local w=list(30)
w:scrollRowIntoView(14)
local first=math.floor((8-w.offset.y)/16)+1
check(first<=14 and 14<=first+9,'moving down past row 10 scrolls to show row 14 (first '..first..')')
w:scrollRowIntoView(2)
first=math.floor((8-w.offset.y)/16)+1
check(first<=2,'moving back up scrolls back')
local x=list(30); x:scrollRowIntoView(5)
check(x.offset.y==8,'visible row: no scroll')
local y=list(3); y.rows=3; y:reloadKeepingPosition()
check(y.reloads==1,'short list reload ok')
print('PASS list_position_test '..checks..' checks')
