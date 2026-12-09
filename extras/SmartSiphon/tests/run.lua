local dirname = (arg and arg[0] and arg[0]:match('^(.*)[/\\][^/\\]+$')) or '.'
local source = dirname .. '/../SmartSiphon.lua'
local clock=0
local spells={
    [101]={en='Ice Spirit',levels={[15]=1}},
    [102]={en='Air Spirit',levels={[15]=1}},
    [103]={en='Earth Spirit',levels={[15]=1},mp_cost=10},
    [104]={en='Water Spirit',levels={[15]=1}},
    [105]={en='Light Spirit',levels={[15]=1}},
    [106]={en='Fire Spirit',levels={[15]=1}},
    [107]={en='Thunder Spirit',levels={[15]=1}},
    [108]={en='Dark Spirit',levels={[15]=1}},
}
local day_info = {
    {0,'Firesday'}, {3,'Earthsday'}, {5,'Watersday'}, {2,'Windsday'},
    {1,'Iceday'}, {4,'Lightningday'}, {6,'Lightsday'}, {7,'Darksday'}
}
local day = {}; for i=0,7 do day[i]={element=day_info[i+1][1],en=day_info[i+1][2]} end
local weathers={ [0]={element=15,intensity=0,en='Fine'},[17]={element=6,intensity=2,en='Stellar glare'},[8]={element=3,intensity=1,en='Dust storms'},[15]={element=4,intensity=2,en='Thunderstorms'}}
package.preload.chat=function() string.color=function(s) return s end return {} end
package.preload.resources=function() return {spells=spells,days=day,weather=weathers} end
package.preload.packets=function() return {parse=function(_,data) return data end} end
package.preload.socket=function() return {gettime=function() return clock end} end
local saved_settings
package.preload.config=function()
    return {
        load=function(defaults)
            local result = {}
            for key, value in pairs(defaults) do result[key] = value end
            for key, value in pairs(saved_settings or {}) do result[key] = value end
            return result
        end,
        save=function(settings)
            saved_settings = {}
            for key, value in pairs(settings) do saved_settings[key] = value end
        end,
    }
end
local callbacks,commands,events,chat,pet,owned,player,info,recast
local player_position, spell_recasts, pet_id, suppress
local function fresh(dayid,weatherid,initial,learned)
    pet_id=10
    callbacks={};commands={};events={};chat={};pet=initial and {name=initial,status=0,id=pet_id} or nil
    owned=learned or {[101]=true,[102]=true,[103]=true,[104]=true,[105]=true}
    player={id=1,main_job='SMN',main_job_level=99,status=0,vitals={hp=1000,mp=100}}
    info={logged_in=true,zone=100,day=dayid,weather=weatherid}
    recast=0;clock=0;saved_settings=nil
    player_position={x=0,y=0};spell_recasts={[103]=0};suppress={}
    local function enqueue(delay,fn) events[#events+1]={at=clock+delay,fn=fn} end
    windower={ffxi={
        get_info=function() return info end, get_player=function() return player end,
        get_spells=function() return owned end,
        get_mob_by_target=function(target) if target=='me' then return player_position end return pet end,
        get_ability_recasts=function() return {[175]=recast} end,
        get_spell_recasts=function() return spell_recasts end,
    }, packets={parse_action=function(data) return data end},
    add_to_chat=function(_,s) chat[#chat+1]=s end,
    register_event=function(name,fn) callbacks[name]=fn end,
    send_command=function(cmd)
        commands[#commands+1]=cmd
        for pattern in pairs(suppress) do if cmd:find(pattern,1,true) then return end end
        if cmd:find('input /pet') then enqueue(.3,function() pet=nil end)
        elseif cmd:find('input /ma') then
            local spell=cmd:match('"([^"]+)"')
            enqueue(1.8,function()
                if not pet then pet_id=pet_id+1;pet={name=spell,status=0,id=pet_id} end
            end)
        elseif cmd:find('input /ja') then enqueue(.4,function() recast=300 end) end
    end}
    -- texlua preloads its own real-time socket module. Force the simulated
    -- clock so all timeout and debounce tests advance deterministically.
    package.loaded.socket=nil
    package.loaded.config=nil
    _addon={}; dofile(source)
end
local function spin(t)
    while clock<t do
        clock=clock+.05
        for i=#events,1,-1 do if clock>=events[i].at then local fn=events[i].fn;table.remove(events,i);fn() end end
        callbacks.prerender()
    end
end
local function find_command(s)
    for _,cmd in ipairs(commands) do if cmd:find(s,1,true) then return true end end
    return false
end
local function count_commands(s)
    local n=0
    for _,cmd in ipairs(commands) do if cmd:find(s,1,true) then n=n+1 end end
    return n
end
local function command(args)
    if args then callbacks['addon command'](unpack(args))
    else callbacks['addon command']() end
end
local count=0
local function case(name,fn)
    count=count+1
    fn()
    io.write('PASS ',name,'\n')
end
case('Firesday neutral selects Earth and leaves no pet',function()
    fresh(0,0,nil); callbacks['addon command'](); spin(12)
    assert(find_command('"Earth Spirit"'),table.concat(commands,', '))
    assert(recast==300 and pet==nil,table.concat(chat,' | '))
end)
case('Darksday double Light selects Light +15%',function()
    fresh(7,17,nil); callbacks['addon command'](); spin(12)
    assert(find_command('"Light Spirit"'))
    assert(chat[1]:find('+15%%'))
    assert(pet==nil)
end)
case('Restore option explicitly enabled restores original avatar',function()
    fresh(5,8,'Garuda'); command({'restore','on'}); command();spin(16)
    assert(find_command('"Earth Spirit"'))
    assert(pet and pet.name=='Garuda',table.concat(chat,' | '))
    assert(find_command('"Garuda"'))
    assert(saved_settings.restore==true)
end)
case('Matching owned spirit used directly and released by default',function()
    fresh(0,0,'Air Spirit'); command();spin(5)
    assert(pet==nil)
    assert(count_commands('input /pet')==1)
    assert(not find_command('input /ma'))
    assert(recast==300)
end)
case('Known new spirit auto-adopted',function()
    fresh(0,0,nil,{[106]=true});callbacks['addon command']();spin(12)
    assert(find_command('"Fire Spirit"'))
    assert(recast==300)
end)
case('No available spirits produces no actions',function()
    fresh(0,0,nil,{});callbacks['addon command']()
    assert(#commands==0)
    assert(chat[#chat]:find('No learned'))
end)
case('Recast guard prevents release',function()
    fresh(0,0,'Garuda');recast=40;callbacks['addon command']();assert(#commands==0)
end)
case('Engaged avatar is interrupted and not restored by default',function()
    fresh(0,0,'Garuda');pet.status=1;player.status=1;callbacks['addon command']();spin(17)
    assert(find_command('input /pet'),table.concat(commands,', '))
    assert(find_command('input /ja'))
    assert(pet==nil,table.concat(chat,' | '))
    assert(not find_command('input /ma "Garuda"'))
end)
case('Cancel prevents further commands',function()
    fresh(0,0,'Garuda');callbacks['addon command']();callbacks['addon command']('cancel');spin(8)
    assert(#commands==1)
end)
case('No unexpected casting after lost spirit',function()
    fresh(0,0,nil);callbacks['addon command']();spin(2)
    pet={name='Diabolos',status=0};spin(14)
    assert(not find_command('input /ja'))
end)
case('Lightningday without Thunder favors Earth',function()
    fresh(5,0,nil); callbacks['addon command'](); spin(14)
    assert(find_command('"Earth Spirit"'))
end)
case('Double opposing weather changes the optimal spirit',function()
    fresh(0,15,nil); callbacks['addon command'](); spin(14)
    assert(find_command('"Earth Spirit"')) -- Earth counters Thunder weather neutrally; all learned options neutral or worse
end)
case('Matching existing spirit in combat used directly and then released',function()
    fresh(0,0,'Air Spirit');pet.status=1;player.status=1; callbacks['addon command']();spin(6)
    assert(count_commands('input /pet')==1)
    assert(pet==nil)
    assert(recast==300)
end)
case('Restore mode can be switched off and stays off during new sequence',function()
    fresh(0,0,'Garuda')
    command({'restore','on'});command({'restore','off'});command();spin(16)
    assert(saved_settings.restore==false)
    assert(pet==nil)
    assert(not find_command('input /ma "Garuda"'))
end)
case('Restore mode resummons even an originally matching spirit',function()
    fresh(0,0,'Air Spirit');command({'restore','on'});command();spin(12)
    assert(pet and pet.name=='Air Spirit')
    assert(count_commands('input /pet')==1)
    assert(count_commands('input /ma "Air Spirit"')==1)
end)
case('Repeat while waiting for summon replaces attempt immediately',function()
    fresh(0,0,nil);command();spin(.25);command();spin(12)
    assert(recast==300)
    assert(pet==nil)
    assert(not table.concat(chat,' | '):find('Already running',1,true))
end)
case('Repeat just after Release resets and does not get stuck',function()
    fresh(0,0,'Garuda');command();spin(.1);command();spin(16)
    assert(recast==300,table.concat(chat,' | '))
    assert(pet==nil)
    assert(not table.concat(chat,' | '):find('Already running',1,true))
end)
case('Repeat with selected spirit out skips summon and uses Siphon',function()
    fresh(0,0,nil);command();spin(2.5)
    assert(pet and pet.name=='Earth Spirit')
    command();spin(12)
    assert(recast==300)
    assert(pet==nil)
end)
case('Repeat on cooldown discards previous cleanup and sends no commands',function()
    fresh(0,0,'Air Spirit');command();spin(1.8)
    local previous_count=#commands
    assert(recast>0)
    command();spin(8)
    assert(#commands==previous_count)
    assert(pet and pet.name=='Air Spirit')
    assert(table.concat(chat,' | '):find('recast',1,true))
end)
case('Cancelled summon can be retried by the next command',function()
    fresh(0,0,nil);command();events={} -- simulate first summoning cast failing
    command({'cancel'});command();spin(12)
    assert(recast==300)
    assert(pet==nil)
    assert(not table.concat(chat,' | '):find('Already running',1,true))
end)
case('An unavailable Siphon still never releases the current pet on repeat',function()
    fresh(0,0,'Garuda');command();spin(.1);recast=100
    local before=#commands
    command();spin(10)
    assert(#commands==before)
    assert(not find_command('input /ja'))
end)
case('Wrong spirit is replaced rather than Siphoned',function()
    fresh(0,0,'Ice Spirit');command();spin(16)
    assert(count_commands('input /pet')==2)
    assert(find_command('input /ma "Earth Spirit"'))
    assert(pet==nil and recast==300)
end)
case('Restoration setting persists across addon reload in simulation',function()
    fresh(0,0,nil)
    command({'restore','on'})
    package.loaded.socket=nil
    package.loaded.config=nil
    _addon={}
    dofile(source)
    command({'status'})
    assert(chat[#chat]:find('Restore: on',1,true))
end)
case('Interrupted summon times out and another Siphon command restarts',function()
    fresh(0,0,nil);command();events={} -- no summon success arrives
    spin(21)
    assert(chat[#chat]:find('No cast or pet appearance observed.',1,true),table.concat(chat,' | '))
    command();spin(33)
    assert(recast==300 and pet==nil)
end)
local function action(category,param,value,message,actor,target)
    callbacks['incoming chunk'](0x028, {
        actor_id=actor or player.id,category=category,param=param,
        targets={{id=target or player.id,actions={{param=value,message=message}}}},
    })
end
local function stop_cast()
    action(8,24931,103)
    events={}
    action(8,28787)
end
local function last_chat(s)
    assert(chat[#chat]:find(s,1,true),table.concat(chat,' | '))
end
case('MP checked before the original pet is released and again before summon',function()
    fresh(0,0,'Garuda'); player.vitals.mp=9; command()
    assert(#commands==0); last_chat('Earth Spirit requires 10 MP. You have 9 MP.')
    player.vitals.mp=10; command(); spin(.4); player.vitals.mp=9; spin(2)
    assert(#commands==1); last_chat('Earth Spirit requires 10 MP. You have 9 MP.')
end)
case('Confirmed interruption reports immediately when retry is off',function()
    fresh(0,0);command();stop_cast();last_chat('Earth Spirit cast interrupted.')
    spin(22);assert(#commands==1)
end)
case('Unrelated and duplicate interruption packets do not retry the summon',function()
    fresh(0,0);command({'retry','on'});command()
    action(8,24931,103,nil,2);action(8,28787);spin(.8)
    assert(#commands==1)
    stop_cast()
    callbacks['incoming chunk'](0x029,{Actor=1,Message=16})
    spin(2);assert(count_commands('input /ma')==2)
    stop_cast();spin(24)
    assert(count_commands('input /ma')==2);last_chat('Earth Spirit cast interrupted again.')
end)
case('Matching action-message interruption can retry and resume normal cleanup',function()
    fresh(0,0);command({'retry','on'});command({'verbose','on'});command()
    action(8,24931,103);events={}
    callbacks['incoming chunk'](0x029,{Actor=1,Message=16})
    spin(9);assert(count_commands('input /ma')==2 and recast==300 and pet==nil)
    assert(table.concat(chat,' | '):find('Retrying Earth Spirit (1/1).',1,true))
end)
case('A competing action or explicit cancellation prevents automatic retry',function()
    fresh(0,0);command({'retry','on'});command();stop_cast()
    callbacks['outgoing chunk'](0x01A,{Category=3,Param=42,Target=1})
    spin(6);assert(#commands==1);last_chat('another action was requested')
    fresh(0,0);command({'retry','on'});command();stop_cast();command({'cancel'})
    spin(6);assert(#commands==1)
end)
case('An independently requested replay is observed without an extra retry',function()
    fresh(0,0);command({'retry','on'});command();stop_cast()
    callbacks['outgoing chunk'](0x01A,{Category=3,Param=103,Target=1})
    spin(3);assert(#commands==1)
    action(8,24931,103);action(8,28787);spin(7)
    assert(#commands==1)
end)
case('Retry waits for both movement and spell recast',function()
    fresh(0,0);command({'retry','on'});command();stop_cast()
    spell_recasts[103]=30;spin(1);assert(#commands==1)
    player_position.x=5;spin(1.3);spell_recasts[103]=0;spin(1.5)
    assert(#commands==1)
    spin(2.2);assert(count_commands('input /ma')==2)
end)
case('Generic refusal does not cause a resend and a delayed Siphon reports MP',function()
    fresh(0,0,'Air Spirit');suppress['input /ja']=true;command({'verbose','on'});command();spin(2)
    callbacks['incoming text']('Unable to use job ability.')
    spin(8);assert(count_commands('input /ja')==1)
    action(6,232,236,451);spin(13)
    assert(count_commands('input /pet')==1)
    last_chat('Elemental Siphon restored 236 MP. No pet retained.')
end)
case('Known Trust queue replacement ends the attempt with the current pet',function()
    fresh(0,0,'Air Spirit');suppress['input /ja']=true;command();spin(2)
    callbacks['incoming text']('[Trust] Trust: Elemental Siphon -> Cioara is next.')
    callbacks['incoming text']('[Trust] Trust: Blizzard -> Eschan Weapon is next (replaces Elemental Siphon).')
    spin(23);assert(#commands==1)
    last_chat('Trust replaced the queued Elemental Siphon request. Current pet is Air Spirit.')
end)
case('A different pet with the same name is never released after Siphon',function()
    fresh(0,0,'Air Spirit');command();spin(1.8)
    pet={name='Air Spirit',id=999};spin(6);assert(count_commands('input /pet')==0)
    last_chat('Spirit changed before Release.')
end)
case('Cleanup timeout reports a partial result with the retained pet',function()
    fresh(0,0,'Air Spirit');suppress['input /pet']=true;command();spin(25)
    assert(count_commands('input /pet')==1)
    last_chat('Elemental Siphon went on cooldown. MP return unconfirmed. Release of Air Spirit unconfirmed. Current pet is Air Spirit.')
end)
case('Named low-MP refusal must match the summon spell and player',function()
    fresh(0,0);suppress['input /ma']=true;command()
    callbacks['incoming chunk'](0x029,{Actor=2,Message=34,['Param 1']=103})
    callbacks['incoming chunk'](0x029,{Actor=1,Message=34,['Param 1']=104})
    spin(1);assert(#chat==1)
    callbacks['incoming chunk'](0x029,{Actor=1,Message=34,['Param 1']=103})
    last_chat('Insufficient MP to cast Earth Spirit.')
end)
case('Retry and verbose persist without turning on pet restoration',function()
    fresh(0,0);command({'retry','on'});command({'verbose','on'})
    dofile(source);command({'status'})
    last_chat('Restore: off')
    last_chat('Verbose: on')
    last_chat('Retry: on')
end)
case('Recasting while moving yields to the retry deadline',function()
    fresh(0,0);command({'retry','on'});command();stop_cast()
    for i=1,9 do player_position.x=i;spin(i*.5) end
    assert(#commands==1);last_chat('No clear opening to retry.')
end)
case('Replacement press clears a pending automatic retry',function()
    fresh(0,0);command({'retry','on'});command();stop_cast();command()
    spin(10)
    assert(count_commands('input /ma')==2 and recast==300)
end)
case('Paralysis result does not confirm Siphon or release the pet',function()
    fresh(0,0,'Air Spirit');suppress['input /ja']=true;command();spin(1)
    action(6,232,0,29);spin(10)
    assert(count_commands('input /pet')==0);last_chat('Paralysis stopped Elemental Siphon.')
end)
io.write(string.format('All %d simulated scenarios passed\n',count))
