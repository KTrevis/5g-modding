-- Run from the repository root with lua mods/kanto/tests/sevii_tower.lua.
package.path="mods/kanto/?.lua;"..package.path
local s,people,maps,hooks,choices,bag={},{},{},{},{},{}
local seconds,duels,party,zone=20,0,2,956
local lose,full,last,format,fullCandy=false,false
local ready,save,started,hud
local blocked,lines={},{}
local admitted,officials=0,{}
local function choose() return table.remove(choices,1) end
local function map(id)
    maps[id]=maps[id] or {
        onIdle=function(self,f) self.idle=f end,
        onStep=function(self,f) self.step=f end,
        onInteract=function(self,x,z,f) self[x..","..z]=f end,
        onEnter=function(self,f) self.enter=f end,
        npc=function(_,obj) assert(obj==15) return id end,
    }
    return maps[id]
end
Mod={On=function(k,fn) hooks[k]=fn end,Game={
    TimerStart=function() started=seconds end, TimerStop=function() started=nil end,
    TimerMs=function() return (seconds-started)*1000 end,

    PlaySeconds=function() return seconds end,
    GetParty=function()
        local result={}
        for i=1,party do result[i]={isEgg=0,hp=1,level=72}
        end
        result[#result+1]={level=100,isEgg=1,hp=1}
        result[#result+1]={level=88,isEgg=0,hp=0}
        return result
    end,
}}
local codec=require("mods.scenario-kit.storage")({tower={flat=true,fields=require("campaign.fields.sevii_tower_fields")}})
local function reload()
    save()
    local back=codec.decode(codec.encode(s))
    for k in pairs(require("campaign.fields.sevii_tower_fields")) do
        assert(s[k]==back[k],k)
        s[k]=back[k]
    end
    ready()
end
package.loaded["mods.scenario-kit.quest"]={data=s,player={walkTo=function(_,x,z) assert(x==8 and z==11) return true end},
    walk=function(actor,steps)
        if actor.guard then
            assert(actor.guard=="tower-official-"..s.towerWins and steps[1]=="right2" and steps[2]=="up1")
            admitted=admitted+1
        end
        return true
    end,onReady=function(f) ready=f end,onBeforeSave=function(f) save=f end,choose=choose,ask=choose,map=map,say=function(text) last=text end}
package.loaded["mods.world-kit.world"]={block=function(x,z,b) blocked[x..","..z]=b return true end,warp=function(dest) return function() zone=dest.zone return true end end}
package.loaded["systems.field.scene_retry"]=function() return function(f,...) return f(...) end end
package.loaded["characters.actors"]={place=function(spec)
    if spec.id:match("^tower%-official%-") then
        assert(spec.sprite==82 and spec.x==13 and spec.z==11 and spec.dir==2)
        assert(spec.id=="tower-official-"..(spec.zone-956))
        officials[spec.id]=spec.when
    end
    people[spec.id]=spec.talk
end,onEnter=function(zone,f) map(zone).place=f end}
package.loaded["systems.trainers.encounter_music"]=function() end
package.loaded["mods.scenario-kit.scene"]={onEnd=function() end,onDisplay=function(fn) hud=fn end}
package.loaded["systems.services.heal_party"]=function() end
package.loaded["mods.shop-kit.shop"]=function() return {counter=function(spec) assert(#spec.offers==9) return function() end end} end
package.loaded["mods.actors.patrol"]={Move={up=function(n) return "up"..n end,right=function(n) return "right"..n end,
    down=function() end,left=function() end},GetNPC=function(id) return {guard=officials[id] and id,Face=function() end,ApproachPlayer=function() end,
    Inspect=function() return {object=15} end} end}
package.loaded["mods.scenario-kit.quest"].run=function(_,fn) fn() end
package.loaded["systems.trainers.trainer"]={fight=function(floor,name,class,team,spec)
    assert(floor==957+s.towerWins and spec.moneyRate==0)
    for _,mon in ipairs(team) do
        assert(#mon==7 and mon[2]==88 and mon[3]>=1 and mon[3]<=164)
        assert(mon.item>0 and #mon.training.ivs==6 and #mon.training.evs==6)
    end
    lines[#lines+1]=name
    assert(spec.double==(format==2) and #team==(format==3 and 1 or 2))
    assert(hooks["battle.exp"]()==false)
    local money={delta=55}
    hooks["money.change"](money)
    assert(money.delta==0)
    seconds=seconds+9
    duels=duels+1
    if lose then spec.onDefeat() return false end
    return true
end}
require("zones.sevii.sevii_tower")(function(_,id,_,_,_,talk) people[id]=talk end,function(id,_,key)
    if full then return end
    if id==50 then
        assert(not s[key])
        if fullCandy then return end
        bag[id]=(bag[id] or 0)+1
        s[key]=true
        return
    end
    assert(not bag[id])
    bag[id],s[key]=true,true
end)
local function talk(who,...)
    choices={...}
    people[who]({Inspect=function() return {object=15} end})
    assert(#choices==0)
end
talk("tower",1)
assert(not s.towerMode)
party=1
talk("tower",1,2)
assert(not s.towerMode)
party=2
talk("tower",1,1)
talk("referee")
talk("trial-1-8-1")
assert(s.towerWins==0 and not s.towerResult and duels==0)
talk("tower",2,2)
assert(s.towerMode==1)
talk("tower",2,1)
assert(not s.towerMode)
talk("tower",1,4)
maps[816].enter()
assert(s.towerInterrupted and not s.towerMode)
talk("tower",1,3)
lose,format=true,3
talk("trial-3-1-1")
assert(zone==956 and s.towerInterrupted and not s.towerMode)
lose=false
for _,course in ipairs({1,2,3,4,1}) do
    local start=seconds
    choices={1,course}
    maps[956].step({x=10,z=9,dir=1})
    assert(#choices==2)
    maps[956].step({x=10,z=9,dir=0})
    assert(#choices==0)
    assert(s.towerMode==course and zone==956 and not blocked["10,8"])
    for round=1,8 do
        local id="trial-"..course.."-"..round.."-1"
        local current=maps[956+round]
        local blockedByOfficial=officials["tower-official-"..round]
        local beforeAdmission=admitted
        assert(blockedByOfficial())
        current.step({x=6,z=11,dir=2})
        assert(s.towerWins==round-1)
        hud(956+round)
        format=course==4 and ({1,1,1,2,2,3,2,3})[round] or course
        if format==2 then
            party=1
            talk(id)
            assert(s.towerWins==round-1)
            party=2
        end
        local before=duels
        current.step({x=6,z=11,dir=3})
        talk(id)
        assert(duels-before==(format==3 and 3 or 1) and s.towerWins==round)
        current.step({x=6,z=11,dir=3})
        assert(admitted==beforeAdmission+1 and not blockedByOfficial())
        assert(hooks["battle.exp"]()==nil)
        reload()
    end
    local best=s["towerBest"..course]
    if best then seconds=seconds+90 end
    full=true
    talk("referee")
    assert(s.towerTime==seconds-start and s["towerBest"..course]==(best or seconds-start))
    assert(not s.towerMode and s.towerResult==course)
    reload()
    if not best then
        talk("tower")
        assert(not s.towerMode and not s["towerAward"..course])
    end
    full=false
    talk("referee")
    talk("referee")
    assert(s["towerAward"..course] and s["towerCandy"..course])
end
assert(bag[50]==4)
-- Test an exact tie, then a faster run with a full medicine pocket.
s.towerCandy1,s.towerAward1,bag[252]=nil,nil,nil
local function finish(cs)
    s.towerMode,s.towerWins,s.towerElapsedCs=1,8,cs
    ready()
    talk("referee")
end
finish(90000)
assert(bag[252] and bag[50]==4 and last:find("under 15 minutes"))
finish(90001)
assert(bag[50]==4)
fullCandy=true
finish(89999)
assert(not s.towerCandy1 and bag[50]==4)
reload()
fullCandy=false
talk("tower")
reload()
talk("referee")
assert(s.towerCandy1 and bag[50]==5)
talk("tower",2)
assert(last:find("Mixed") and bag[252] and bag[235] and bag[233] and bag[221])

map(956)["7,10"]()
assert(last:find("Mixed"))
assert(duels==61 and lines[2]=="Alberto" and lines[9]=="Lily")
local ui=require("zones.sevii.sevii_clock")
assert(ui.format(359999)=="59:59.99")
-- Holding A on entry must not dismiss the records.
local presses={1,1,0,2,0}
s.towerBestCs1,s.towerAward1,s.towerCandy1=17123,true,nil
s.towerCandy4=nil
s.towerBestCs4,s.towerBest4,s.towerAward4=nil,nil,nil
Mod.Game.RecordBoard=function(title,subtitle,rows,headings)
    assert(title=="Trainer Tower" and subtitle=="One-time rewards" and #rows==4)
    assert(table.concat(headings,",")=="Course,Best time,First clear,Rare Candy")
    assert(rows[1].value=="02:51.23" and rows[1].claimed and not rows[1].bonusClaimed)
    assert(rows[2].claimed and rows[2].bonusClaimed)
    assert(rows[4].value=="--:--.--" and not rows[4].claimed and not rows[4].bonusClaimed)
    for i,item in ipairs({252,235,233,221}) do
        assert(rows[i].item==item and rows[i].bonusItem==50)
        assert(rows[i].status==({"Up-Grade","Dragon Scale","Metal Coat","King's Rock"})[i])
        assert(rows[i].bonus=="Under "..({15,12,35,20})[i]..":00")
    end
    return table.remove(presses,1)
end
local board=coroutine.create(map(956)["7,10"])
while coroutine.status(board)~="dead" do assert(coroutine.resume(board)) end
assert(#presses==0)
-- Preview all three reward states, then back out without starting the clock.
s.towerResult=nil
for count=0,2 do
    s.towerAward1,s.towerCandy1=count>=1,count==2
    presses={1,0,1,0}
    Mod.Game.RecordBoard=function(title,subtitle,rows)
        assert(title=="Singles" and subtitle==({"One-time rewards","1 reward left","All rewards claimed"})[count+1])
        assert(#rows==2 and rows[1].item==252 and rows[2].item==50)
        assert(rows[1].value=="Any time" and rows[2].value=="15:00.00")
        assert(rows[1].status==(count>=1 and "Claimed" or "Up-Grade"))
        assert(rows[2].status==(count==2 and "Claimed" or "Rare Candy"))
        return table.remove(presses,1)
    end
    local preview=coroutine.create(function() talk("tower",1,1,2) end)
    while coroutine.status(preview)~="dead" do assert(coroutine.resume(preview)) end
    assert(#presses==0 and not s.towerMode and not started)
end
s.towerMode,s.towerStart,s.towerWins=1,seconds-5,0
ready()
save()
assert(s.towerElapsedCs==500)
seconds=seconds+4000
save()
assert(s.towerElapsedCs==359999)
local timer
Mod.Game.FieldTimer=function(t,done,total) timer={t,done,total} end
hud(955)
assert(not timer)
hud(956)
assert(table.concat(timer,",")=="359999,0,8")
print("Trainer Tower: all four courses, 8 floors, rewards, records, losses and interruptions OK")
