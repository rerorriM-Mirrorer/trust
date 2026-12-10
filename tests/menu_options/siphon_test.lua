-- Siphon1: cylibs/trust/smn/siphon_logic.lua (pure decisions) and cylibs/actions/elemental_siphon.lua
-- (the step-by-step sequence) driven by a fake game clock, pet and recast.
local checks=0
local function check(v,label) checks=checks+1;assert(v,label) end

-- Minimal globals the action needs (Trust normally provides these).
L=function(t) return t end
ActionPriority={high=3,default=1,manual=1000}
windower={ffxi={get_player=function() return {index=1} end}}
package.loaded['cylibs/events/Luvent']={newEvent=function()
    local handlers={}
    return {addAction=function(_,f) handlers[#handlers+1]=f end, removeAllActions=function() handlers={} end,
            trigger=function(_,...) for _,f in ipairs(handlers) do f(...) end end}
end}
package.loaded['logger']={}; package.loaded['tables']={}; package.loaded['vectors']={}
logger={isEnabled=false}

-- Load the real Action base, normalizing only Windower's quoted-string methods (as check_syntax.lua does).
do
    local f=assert(io.open('cylibs/actions/action.lua')); local src=f:read('*a'); f:close()
    src=src:gsub('("[^"\n]*"):(%a+)%(',function(q,m) return '('..q..'):'..m..'(' end)
    package.loaded['cylibs/actions/action']=assert((loadstring or load)(src,'@cylibs/actions/action.lua'))()
end
local logic=require('cylibs/trust/smn/siphon_logic')
local Siphon=require('cylibs/actions/elemental_siphon')

-- siphon_logic: selection
local five={[1]=true,[2]=true,[3]=true,[5]=true,[6]=true}   -- Ice, Air, Earth, Water, Light (Cioara)
local id,score=logic.select(five,{day_id=4,weather_id=0,intensity=0})
check(id==3 and score==100,'Lightningday without Thunder -> neutral Earth (the 12-08 town case)')
id,score=logic.select(five,{day_id=2,weather_id=0,intensity=0})
check(id==2 and score==110,'Windsday -> Air +10%')
id,score=logic.select(five,{day_id=0,weather_id=6,intensity=2})
check(id==6 and score==125,'double Light weather -> Light +25%')
id=logic.select(five,{day_id=0,weather_id=0,intensity=0},'WaterSpirit')
check(id==5,'tie goes to the spirit already out')
check(logic.select({},{day_id=0,weather_id=0,intensity=0})==nil,'no spirits -> nil')
check(logic.spirit_element('AirSpirit')==2 and logic.spirit_element('Air Spirit')==2 and logic.spirit_element('Shiva')==nil,'pet spelling')

-- percent
check(logic.percent('20%')==20 and logic.percent('0%')==0 and logic.percent('Off')==nil,'percent')

-- auto siphon decision
local base={restore_mode='Auto',siphon_mode='20%',mpp=15,recast=0,main_job='SMN',main_job_level=99,in_town=false}
local function with(t) local c={} for k,v in pairs(base) do c[k]=v end for k,v in pairs(t) do c[k]=v end return c end
check(logic.should_auto_siphon(base)==true,'below 20% and ready -> siphon')
check(logic.should_auto_siphon(with{mpp=20})==false,'at threshold -> no')
check(logic.should_auto_siphon(with{siphon_mode='Off'})==false,'Auto Siphon MP Off -> no')
check(logic.should_auto_siphon(with{restore_mode='Off'})==false,'Auto Restore Mana Off -> no')
check(logic.should_auto_siphon(with{recast=30})==false,'on recast -> no')
check(logic.should_auto_siphon(with{in_town=true})==false,'in town -> no')
check(logic.should_auto_siphon(with{busy=true})==false,'already siphoning -> no')
check(logic.should_auto_siphon(with{main_job='WHM'})==false,'not SMN main -> no')
check(logic.should_auto_siphon(with{siphon_mode='40%',mpp=35})==true,'40% setting')

-- avatar decision
local a={wanted='Shiva',mpp=50,min_mode='20%',replace_mode='On',has_pet=false}
local function av(t) local c={} for k,v in pairs(a) do c[k]=v end for k,v in pairs(t) do c[k]=v end return logic.avatar_decision(c) end
check(av{}=='summon','no pet -> summon')
check(av{mpp=10}=='skip','below Avatar Min MP -> skip')
check(av{mpp=10,min_mode='0%'}=='summon','0% -> always')
check(av{has_pet=true,pet_name='Shiva'}=='keep','already Shiva -> keep')
check(av{has_pet=true,pet_name='Garuda'}=='replace','Garuda out, Replace On -> replace')
check(av{has_pet=true,pet_name='Garuda',replace_mode='Off'}=='keep','Replace Off -> keep')
check(av{wanted='Cait Sith',has_pet=true,pet_name='CaitSith'}=='keep','Cait Sith spelling')
check(av{siphoning=true}=='skip','siphon running -> skip')
check(av{wanted='Off'}=='skip','mode Off -> skip')

-- Ward1: the avatar check waits only for a usable missing ward, and only for a while
local since={}
check(logic.ward_to_wait_for({{name='Hastega II',active=true,usable=true}},since,0,15)==nil,'active ward -> no wait')
check(logic.ward_to_wait_for({{name='Reraise II',active=false,usable=false}},since,0,15)==nil,'unusable missing ward (recast/not learned/MP) -> no wait')
check(logic.ward_to_wait_for({{name='Hastega II',active=false,usable=true}},since,100,15)=='Hastega II','usable missing ward -> wait')
check(logic.ward_to_wait_for({{name='Hastega II',active=false,usable=true}},since,110,15)=='Hastega II','still within 15 s')
check(logic.ward_to_wait_for({{name='Hastega II',active=false,usable=true}},since,116,15)==nil,'gives up after 15 s')
check(logic.ward_to_wait_for({{name='Hastega II',active=true,usable=true}},since,120,15)==nil and since['Hastega II']==nil,'landing resets the timer')
check(logic.ward_to_wait_for({{name='Hastega II',active=false,usable=true}},since,200,15)=='Hastega II','waits again next time it wears')
check(logic.ward_to_wait_for({{name='Reraise II',active=false,usable=false},{name='Hastega II',active=false,usable=true}},{},0,15)=='Hastega II','one usable ward is enough')

-- ElementalSiphonAction with a fake game
local function game(opts)
    local g={t=0,sent={},said={},recast=0,pet=opts.pet,mp=opts.mp or 1000}
    g.env={
        now=function() return g.t end,
        player=function() return {id=7,main_job='SMN',main_job_level=99,vitals={hp=1000,mp=g.mp}} end,
        pet=function() return g.pet end,
        recast=function() return g.recast end,
        conditions=function() return {zone=1,day_name='Windsday',day_id=2,weather_name='Clear',weather_id=0,intensity=0} end,
        known_spirits=function() return {[1]={spell_id=301,mp_cost=10},[2]={spell_id=302,mp_cost=10},[3]={spell_id=303,mp_cost=10}} end,
        send=function(c) g.sent[#g.sent+1]=c end,
        say=function(t) g.said[#g.said+1]=t end,
    }
    g.action=Siphon.new({env=g.env})
    function g.run(seconds) local stop=g.t+seconds; while g.t<stop do g.t=g.t+0.1; g.action:step() end end
    function g.siphon_result(mp) g.action:on_action({actor_id=7,category=6,param=232,targets={{actions={{message=451,param=mp}}}}}) end
    return g
end

-- 1. No pet: summon Air, wait for it, settle 1.5 s, Siphon, release.
local g=game{}
check(g.action:begin()==true,'starts')
check(g.sent[1]=='/ma "Air Spirit" <me>','summons the day spirit')
g.run(1); g.pet={id=50,name='AirSpirit'}; g.run(0.2)
check(g.action:stage_name()=='before_siphon','waits after the spirit appears')
g.run(1.0)
check(#g.sent==1,'no Siphon before 1.5 s settle')
g.run(0.6)
check(g.sent[2]=='/ja "Elemental Siphon" <me>','Siphon after settle')
g.siphon_result(240); g.recast=600; g.run(0.2)
check(g.action:stage_name()=='after_siphon','Siphon confirmed')
g.run(1.6)
check(g.sent[3]=='/pet "Release" <me>','releases the spirit')
g.pet=nil; g.run(0.2)
check(g.action.completed and g.action.success,'finishes')
check(g.said[#g.said]:find('restored 240 MP',1,true),'reports MP')

-- 2. First Siphon refused (no result, recast still 0): one resend after 1.2 s, never a third.
g=game{pet={id=50,name='AirSpirit'}}
g.action:begin(); g.run(1.6)
check(g.sent[1]=='/ja "Elemental Siphon" <me>','spirit already out: straight to Siphon')
g.run(1.3)
check(g.sent[2]=='/ja "Elemental Siphon" <me>','resent once after refusal')
g.run(2.0)
check(#g.sent==2,'max two sends')
g.recast=600; g.run(0.2)
check(g.action:stage_name()=='after_siphon','recast start counts as done')

-- 3. Shiva out: Release, wait until gone, settle, summon.
g=game{pet={id=40,name='Shiva'}}
g.action:begin()
check(g.sent[1]=='/pet "Release" <me>','releases the avatar first')
g.run(0.5); g.pet=nil; g.run(0.3)
check(#g.sent==1,'settles before summoning')
g.run(0.5)
check(g.sent[2]=='/ma "Air Spirit" <me>','then summons')

-- 4. Release not answered: sent once more after 2 s, then gives up at 6 s.
g=game{pet={id=40,name='Shiva'}}
g.action:begin(); g.run(2.1)
check(g.sent[2]=='/pet "Release" <me>','Release resent once')
g.run(4.5)
check(g.action.completed and not g.action.success,'times out')

-- 5. Recast running: nothing is sent.
g=game{pet={id=40,name='Shiva'}}; g.recast=120
check(g.action:begin()==false and #g.sent==0,'recast -> no commands')

-- 6. Unknown pet is never released.
g=game{pet={id=40,name='Automaton'}}
check(g.action:begin()==false and #g.sent==0,'unknown pet -> no Release')

-- 7. Summon interrupted: one retry, second interruption ends it.
g=game{}
g.action:begin()
g.action:on_action({actor_id=7,category=8,param=28787,targets={{actions={{}}}}})
check(g.action:stage_name()=='retry_summon','interrupted -> retry wait')
g.run(1.1)
check(g.sent[2]=='/ma "Air Spirit" <me>','retried once')
g.action:on_action({actor_id=7,category=8,param=28787,targets={{actions={{}}}}})
check(g.action.completed and not g.action.success,'second interruption ends the run')

-- 8. Not enough MP for the spirit: nothing sent, avatar stays.
g=game{pet={id=40,name='Shiva'},mp=5}
check(g.action:begin()==false and #g.sent==0,'low MP -> keeps avatar')

-- 9. manual_input treats the siphon's commands as Trust's own.
package.loaded['resources']={spells={},job_abilities={},weapon_skills={},items={}}
local mi=require('cylibs/trust/manual_input')
local q={is_enabled=true,current_action=Siphon.new({env=game{}.env})}
q.current_action.own_names['Air Spirit']=true
check(mi.decide(q,{name='Elemental Siphon'})=='own','Siphon packet is own')
check(mi.decide(q,{name='Release'})=='own','Release packet is own')
check(mi.decide(q,{name='Air Spirit'})=='own','spirit summon is own')
check(mi.decide(q,{name='Cure'})=='queue','a real press still goes first')

print('PASS: siphon_test '..checks..' checks')
