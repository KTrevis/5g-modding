local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local cutscene = require("mods.cutscene-kit.cutscene")
local Patrol = require("mods.actors.patrol")
local teamForReturn, items = require("rematch_teams"), require("items")
local s, routes = Q.data, {}
local invited, pending = {}, false
for _, zone in ipairs({451,454,468,469,495,509,514,515,521,524,527,530,533,536,539,542,725,740,741,747,810,812,814,815,816,870,888}) do
    routes[zone] = {}
end
local function recharge()
    if not s.vsSeeker or (s.seekerSteps or 0)<=0 then return end
    s.seekerSteps = s.seekerSteps - 1
    if s.seekerSteps==0 then invited={} end
end
local function nearby(zone)
    local p, list = Q.player:position(), {}
    if not p then return list end
    for _,spec in ipairs(routes[zone] or {}) do
        local actor = Patrol.GetNPC(spec.id)
        local pos = actor and actor:Inspect() or spec.npc and spec.npc:position()
        if pos and math.abs(pos.x-p.x)<=7 and math.abs(pos.z-p.z)<=5
            and not (spec.when and not spec.when()) then
            list[#list+1]={spec=spec,actor=actor,pos=pos}
        end
    end
    return list, p
end
local function scan()
    local zone=G.Zone()
    if not routes[zone] then return Q.say("The VS Seeker only works on routes with Trainers.") end
    if (s.seekerSteps or 0)>0 then
        return Q.say("Walk "..s.seekerSteps.." more steps to recharge the VS Seeker.")
    end
    local list,player=nearby(zone)
    if #list==0 then return Q.say("There are no Trainers nearby.") end
    invited,s.seekerSteps={},100
    local names, first={},false
    G.PlaySound(1365)
    cutscene.wait(16)
    for _,entry in ipairs(list) do
        local spec,actor=entry.spec,entry.actor
        if not s[spec.id] then first=true
        elseif math.random(100)>30 then
            invited[spec.id]=true
            names[#names+1]=spec.name
            if actor then
                local dx,dz=player.x-entry.pos.x,player.z-entry.pos.z
                local dir=math.abs(dx)>math.abs(dz) and (dx<0 and 2 or 3) or (dz<0 and 0 or 1)
                actor:Face(dir)
                actor:Alert()
            end
        elseif actor then
            actor:Face(entry.pos.dir ~ 1)
        end
    end
    cutscene.wait(46)
    for _,entry in ipairs(list) do
        if entry.actor and s[entry.spec.id] then entry.actor:Face(entry.pos.dir) end
    end
    if #names>0 then
        Q.say("Ready for a rematch: "..table.concat(names,", ")..". Talk to them within 100 steps!")
    elseif first then Q.say("You've still got Trainers nearby you haven't battled yet!")
    else Q.say("Nobody wants a rematch right now.") end
end

local function install(trainer)
    local place = trainer.place
    function trainer.place(spec)
        local group=routes[spec.zone]
        if group and (spec.zone<810 or spec.zone==888 or spec.seviiRematch)
            and not spec.leader and not spec.rematch then
            group[#group+1]=spec
            local victory,custom=spec.onVictory,spec.rematchParty
            spec.rematch=function()
                if not invited[spec.id] or (s.seekerSteps or 0)<=0 then return false end
                spec.rematchParty=custom or teamForReturn(spec,s)
                -- Original openings can name a partner that has since evolved.
                spec.before=spec.name..": We've been training since our last battle. Let's go!"
                return true
            end
            spec.onVictory=function(again)
                if again then
                    invited[spec.id]=nil
                    s.returnWins=(s.returnWins or 0)+1
                end
                if victory then victory(again) end
            end
        end
        return place(spec)
    end
    return trainer
end

local function give()
    if Q.player:hasItem(items.vsSeeker) or Q.player:receiveItem(items.vsSeeker) then
        s.vsSeeker=true
        return true
    end
    return false
end
local function register()
    Q.onReady(function()
        pending,invited=false,{}
        if s.vsSeeker then give() end
    end)
    Mod.OnFieldItem(function(e)
        if e.item~=items.vsSeeker or not s.vsSeeker then return end
        pending=true
        return true
    end)
    local function use()
        if pending then pending=false Q.run("vs-seeker",scan) end
    end
    for _,zone in ipairs(require("geography").zones) do
        local map=Q.map(zone)
        map:onStep(recharge)
        map:onIdle(use)
        map:onEnter(function() invited={} end)
    end
    require("actors").place {zone=547,id="vs-coach",sprite=26,x=5,z=13,dir=1,talk=function()
        if not s.vsSeeker or not Q.player:hasItem(items.vsSeeker) then
            if Q.ask("Want another battle with a Trainer you've beaten? Take this VS Seeker!")~=1 then return end
            if not give() then return Q.say("Make room in your Bag and come back.") end
            s.seekerSteps=s.seekerSteps or 0
            Q.reward(items.vsSeeker,"VS Seeker","Key Items",items.keyItemJingle)
            Q.say("Use it from your Bag on a route. Look for an exclamation mark, then talk to that Trainer before you leave.")
        end
        Q.say("Walk 100 steps to recharge it. Rematches won: "..(s.returnWins or 0)..".")
    end}
end
return {install=install,register=register}
