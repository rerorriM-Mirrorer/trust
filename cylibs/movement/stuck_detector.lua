-- A: displacement-based recovery, independent of Windower for deterministic tests.
-- One active goal owns the feet. Time without movement requests never counts as
-- obstruction time. Detours are finite offsets, not collision-aware routes.
local M={}
local function distance(a,b)
    local x,y=a[1]-b[1],a[2]-b[2]
    return math.sqrt(x*x+y*y)
end
local function point(p)return {p[1],p[2],p[3]}end
-- A: Arc1 tunables (smooth arc recovery, 2026-11-30). Used only when settings.arc is on.
local ARC={
    lookahead=2,      -- yalms: the steering point is this far ahead along the arc heading
    grace=.4,         -- s: after an arc starts, time before "blocked" can be judged (turning round)
    block_time=.6,    -- s: an arc that moves less than block_move in this long is blocked
    block_move=.3,    -- yalms
    gain=1,           -- yalms: an arc that ends this much closer to the goal counts as a success (side remembered)
    slide_min=.15,    -- yalms: sideways slide while stuck that picks the first side
    slide_window=1.5, -- s: how far back the slide is measured
}
M.ARC=ARC
local function unit(x,y)
    local l=math.sqrt(x*x+y*y)
    if l<.001 then return 1,0 end
    return x/l,y/l
end
function M.new(clock)
    local self={clock=clock,attempts=0,last='idle',sides={}}
    function self:reset()self.context=nil;self.last='idle'end
    -- A: which side the next arc takes. A blocked arc flips the side; an arc that ran
    -- its course without getting through keeps it. A first attempt follows the way the
    -- character was sliding along the obstacle, else the side that last worked for this
    -- goal, else left.
    local function choose_side(c,pos,goal)
        if c.next_side then return c.next_side end
        local oldest=c.hist and c.hist[1]
        if oldest then
            local x,y=unit(goal[1]-pos[1],goal[2]-pos[2])
            local dx,dy=pos[1]-oldest[1],pos[2]-oldest[2]
            local lateral=x*dy-y*dx
            if math.abs(lateral)>=ARC.slide_min then return lateral>0 and 1 or -1 end
        end
        return self.sides[c.key] or 1
    end
    local function start_arc(c,pos,goal,settings,now)
        if c.attempts>=settings.attempts then
            c.failed=true;self.last='paused';return 'failed'
        end
        c.attempts=c.attempts+1
        local side=choose_side(c,pos,goal)
        local x,y=unit(goal[1]-pos[1],goal[2]-pos[2])
        local reach=settings.detour_distance+(settings.detour_step or 0)*(c.attempts-1)
        c.arc={side=side,dir={x,y},reach=reach,travelled=0,last=point(pos),
            watch=point(pos),watch_since=now+ARC.grace,
            start_dist=distance(pos,goal),until_time=now+math.max(2.5,1.5+reach/3)}
        c.side=side;c.reach=reach;c.next_side=nil
        self.last='arc '..c.attempts
        return 'detour',self:arc_point(c,pos),true
    end
    function self:arc_point(c,pos)
        local a=c.arc
        local p=math.min(1,a.travelled/a.reach)
        local angle=math.rad(a.angle or 110)*(1-p)*a.side
        local x,y=a.dir[1],a.dir[2]
        local cs,sn=math.cos(angle),math.sin(angle)
        local hx,hy=x*cs-y*sn,x*sn+y*cs
        c.detour={pos[1]+hx*ARC.lookahead,pos[2]+hy*ARC.lookahead,pos[3]}
        return c.detour
    end
    local function step_arc(c,pos,goal,settings,now)
        local a=c.arc
        a.angle=settings.arc_angle or 110
        a.travelled=a.travelled+distance(pos,a.last);a.last=point(pos)
        if distance(pos,a.watch)>=ARC.block_move then a.watch=point(pos);a.watch_since=math.max(a.watch_since,now)
        elseif now-a.watch_since>=ARC.block_time then a.blocked=true end
        if not a.blocked and a.travelled<a.reach and now<a.until_time then
            self.last='arc '..c.attempts
            return 'detour',self:arc_point(c,pos)
        end
        c.arc=nil;c.detour=nil;c.anchor=point(pos);c.since=now;c.hist=nil
        if distance(pos,goal)<=a.start_dist-ARC.gain then self.sides[c.key]=a.side end
        if a.blocked then
            -- Walled on this side: swing the other way straight away.
            c.next_side=-a.side
            return start_arc(c,pos,goal,settings,now)
        end
        c.next_side=a.side
        self.last='retrying original goal';return 'normal'
    end
    function self:sample(key,pos,goal,radius,settings,blocked)
        local now=self.clock()
        if settings.mode=='Off' then self:reset();return 'normal' end
        local c=self.context
        if not c or c.key~=key then
            c={key=key,anchor=point(pos),since=now,last=now,attempts=0,best=distance(pos,goal)}
            self.context=c
        end
        if blocked then
            c.anchor=point(pos);c.since=now;c.last=now;c.detour=nil;c.arc=nil;c.hist=nil
            self.last='suspended';return 'hold'
        end
        if math.sqrt(distance(pos,goal)^2+(pos[3]-goal[3])^2)<=radius then
            if c.arc and distance(pos,goal)<=c.arc.start_dist-ARC.gain then self.sides[c.key]=c.arc.side end
            self:reset();return 'normal'
        end
        if now-c.last>.75 then
            c.anchor=point(pos);c.since=now;c.detour=nil;c.arc=nil;c.hist=nil
        end
        c.last=now
        if c.failed then self.last='paused';return 'failed' end
        if settings.arc then
            if c.arc then return step_arc(c,pos,goal,settings,now) end
            -- Recent positions, for the slide direction when the next arc starts.
            c.hist=c.hist or {}
            local h=c.hist
            h[#h+1]={pos[1],pos[2],now}
            while #h>1 and now-h[1][3]>ARC.slide_window do table.remove(h,1) end
        end
        if c.detour then
            if distance(pos,c.detour)<=.3 or now>=c.until_time then
                c.detour=nil;c.anchor=point(pos);c.since=now
                self.last='retrying original goal';return 'normal'
            end
            self.last='detour '..c.attempts;return 'detour',c.detour
        end
        -- Useful progress can replenish attempts; the detour itself cannot.
        local remaining=distance(pos,goal)
        if c.best-remaining>=settings.detour_distance then
            c.attempts=0;c.best=remaining
            if c.side then self.sides[c.key]=c.side end
            c.next_side=nil
        end
        if distance(pos,c.anchor)>=settings.min_movement then
            c.anchor=point(pos);c.since=now
        elseif now-c.since>=settings.interval then
            if settings.arc and settings.mode~='Pause' then return start_arc(c,pos,goal,settings,now) end
            if settings.mode=='Pause' or c.attempts>=settings.attempts then
                c.failed=true;self.last='paused';return 'failed'
            end
            local x,y=goal[1]-pos[1],goal[2]-pos[2]
            local length=math.sqrt(x*x+y*y)
            if length<.001 then x,y,length=1,0,1 end
            x,y=x/length,y/length
            c.attempts=c.attempts+1
            local side=c.attempts%2==1 and 1 or -1
            c.side=side
            -- A: each detour in a row is longer: detour_distance, then + detour_step
            -- per further attempt (3, 6, 9 ... yalms with the hardcoded values).
            local reach=settings.detour_distance+(settings.detour_step or 0)*(c.attempts-1)
            if settings.shape=='back' then
                -- 45 degrees back and to the side (following only, for now): step
                -- away from the corner caught on, and around it at the same time.
                local k=reach*math.sqrt(.5)
                c.detour={pos[1]+(-x-side*y)*k,pos[2]+(-y+side*x)*k,pos[3]}
            else
                -- Mostly sideways, slightly forward (unchanged shape).
                local scale=reach/math.sqrt(1+.35*.35)
                c.detour={pos[1]+(.35*x-side*y)*scale,pos[2]+(.35*y+side*x)*scale,pos[3]}
            end
            c.reach=reach
            -- Time to run there: at least 2 s, about 4 yalms a second beyond that.
            c.until_time=now+math.max(2,1+reach/4)
            self.last='detour '..c.attempts;return 'detour',c.detour,true
        end
        self.last='watching';return 'normal'
    end
    return self
end
return M
