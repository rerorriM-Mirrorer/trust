-- Arc1 (2026-11-30): smooth arc recovery. A blocked arc flips side at once, an arc
-- that runs its course without getting through keeps its side and goes 1 yalm wider,
-- a sideways slide picks the first side, and a side that worked is remembered.
local now=0;local clock=function()return now end
local D=dofile('cylibs/movement/stuck_detector.lua')
local function dist(a,b)return math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2)end
local function settings()
    return {mode='Detour',interval=1,min_movement=.5,detour_distance=3,detour_step=1,attempts=6,arc=true,arc_angle=110}
end
local pass=0
local function ok(cond,msg)assert(cond,msg);pass=pass+1 end

-- 1) A character that cannot move at all: arc 1 left (3 yalms), blocked, arc 2 right
-- (4 yalms) straight away, and so on until attempts are used up.
local d=D.new(clock);local s=settings();local pos,goal={0,0,0},{20,0,0}
local starts={}
for i=1,400 do
    now=now+.1
    local decision,point,started=d:sample('k',pos,goal,1,s,false)
    if started then starts[#starts+1]={side=d.context.side,reach=d.context.reach,point=point,t=now} end
    if decision=='failed' then break end
end
ok(#starts==6,'six arcs before giving up: '..#starts)
ok(starts[1].side==1 and starts[2].side==-1 and starts[3].side==1,'blocked arcs flip side')
local reaches={};for i,v in ipairs(starts)do reaches[i]=v.reach end
ok(table.concat(reaches,',')=='3,4,5,6,7,8','arc lengths grow by 1 yalm: '..table.concat(reaches,','))
ok(math.abs(starts[2].t-starts[1].t-1.0)<.15,'a blocked arc is judged after about 1 s (grace + block time): '..(starts[2].t-starts[1].t))
-- First steering point: 110 degrees off the goal direction, to the left (slightly back).
local p=starts[1].point
local angle=math.deg(math.atan2(p[2]-pos[2],p[1]-pos[1]))
ok(math.abs(angle-110)<.5,'arc starts 110 degrees off the goal direction: '..angle)

-- Simple world: run toward the steering point at 5 yalms/s unless a wall is in the way.
local function crosses(a,b,wall)
    -- wall: vertical segment x=wall.x, y in [wall.y1, wall.y2]
    if (a[1]-wall.x)*(b[1]-wall.x)>0 then return false end
    if a[1]==b[1] then return false end
    local t=(wall.x-a[1])/(b[1]-a[1]);local y=a[2]+(b[2]-a[2])*t
    return y>=wall.y1 and y<=wall.y2
end
local function simulate(wall,start,slide)
    local det=D.new(clock);local cfg=settings();local here={start[1],start[2],0};local target={10,0,0}
    local arcs={};local arrived=false
    for i=1,600 do
        now=now+.1
        local decision,point,started=det:sample('k',here,target,1,cfg,false)
        if decision=='failed' then break end
        if started then arcs[#arcs+1]={side=det.context.side,reach=det.context.reach} end
        local aim=(decision=='detour') and point or target
        local dx,dy=aim[1]-here[1],aim[2]-here[2];local l=math.sqrt(dx*dx+dy*dy)
        if l>.001 then
            local stepl=math.min(.5,l)
            local nxt={here[1]+dx/l*stepl,here[2]+dy/l*stepl,0}
            if wall and crosses(here,nxt,wall) then
                if slide then here[2]=here[2]+slide end -- sliding along the wall
            else here=nxt end
        end
        if dist(here,target)<=1 then arrived=true;break end
    end
    return arrived,arcs,det
end

-- 2) Wall in the way below and in front; open above (left). The first arc goes left
-- and gets round; left is remembered for this goal.
local arrived,arcs,det=simulate({x=2,y1=-10,y2=1},{0,0})
ok(arrived,'gets round a wall that is open on the left')
ok(#arcs>=1 and arcs[1].side==1,'first arc goes left')
ok(det.sides.k==1,'left is remembered after it worked')

-- 3) Wall open only on the right: left arcs hit it, then the side flips and gets round.
arrived,arcs,det=simulate({x=2,y1=-1,y2=10},{0,0})
ok(arrived,'gets round a wall that is open on the right ('..#arcs..' arcs)')
local flipped=false;for _,a in ipairs(arcs)do if a.side==-1 then flipped=true end end
ok(flipped,'switches to the right after the left is walled')
ok(det.sides.k==-1,'right is remembered after it worked')

-- 4) Sliding right along the wall while stuck picks right for the first arc.
arrived,arcs=simulate({x=2,y1=-1,y2=10},{1.8,0},-.03)
ok(#arcs>=1 and arcs[1].side==-1,'a slide to the right picks the right side first')

-- 5) An arc that runs its whole length but leaves the character stuck again keeps
-- its side and goes 1 yalm wider.
d=D.new(clock);s=settings();pos={0,0,0};goal={20,0,0}
local seen={};local frozen=true;local moved=0
for i=1,400 do
    now=now+.1
    local decision,point,started=d:sample('k',pos,goal,1,s,false)
    if started then seen[#seen+1]={side=d.context.side,reach=d.context.reach};frozen=false end
    if decision=='detour' and not frozen then
        local dx,dy=point[1]-pos[1],point[2]-pos[2];local l=math.sqrt(dx*dx+dy*dy)
        pos={pos[1]+dx/l*.5,pos[2]+dy/l*.5,0}
    else
        frozen=true -- straight steering: stuck again
    end
    if #seen>=2 then break end
end
ok(#seen==2 and seen[2].side==seen[1].side and seen[2].reach==seen[1].reach+1,'a full arc that gets nowhere keeps its side and goes 1 yalm wider')

-- 6) Arc off: the older straight detours (left, right, 3 then 4 yalms with step 1).
d=D.new(clock);s=settings();s.arc=false;s.shape='side';pos={0,0,0};starts={}
for i=1,60 do now=now+.1;local _,_,st=d:sample('k',pos,goal,1,s,false);if st then starts[#starts+1]=d.context.reach end;if #starts==2 then break end end
ok(table.concat(starts,',')=='3,4','arc off keeps straight detours: '..table.concat(starts,','))

-- 7) A cast/menu hold drops a running arc; nothing moves while held.
d=D.new(clock);s=settings();pos={0,0,0}
for i=1,12 do now=now+.1;d:sample('k',pos,goal,1,s,false) end
ok(d.context.arc~=nil,'arc running before the hold')
now=now+.1;ok(d:sample('k',pos,goal,1,s,true)=='hold' and d.context.arc==nil,'hold drops the arc')

-- 8) Adapter: settings carry arc on by default and clamp the new values.
package.preload['socket']=function()return{gettime=clock}end
local cfg={arc_angle=500,detour_first=0,detour_step=9}
addon_settings={getSettings=function()return{movement={recovery=cfg}}end}
local R=dofile('cylibs/movement/recovery.lua')
local r=R.settings()
ok(r.arc==true and r.arc_angle==150 and r.detour_first==1 and r.detour_step==3 and r.detour_distance==1,'adapter defaults arc on and clamps arc values')
cfg.arc=false;ok(R.settings().arc==false,'arc can be switched off')
print('arc_recovery_test: '..pass..' pass, 0 fail')
