local Q, G = Mod.Quest(), Mod.Game
local s, actors = Q.data, require("actors")
local fight, items = require("pewter_npcs"), require("items")

Mod.On("route.change", function(e)
    if e.zone == 751 or e.zone == 752 or e.zone == 753 then return end
    s.victoryDrop = nil
    for i = 1, 4 do s["victoryPlate"..i] = nil end
end)

local function strength()
    if not Q.player:hasItem(items.hm04) then Q.say("This boulder needs Strength.") return false end
    if G.BadgeHas(3) ~= 1 then Q.say("You need the Rainbow Badge to use Strength.") return false end
    for _, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 then
            for i = 1, 4 do
                if mon["move"..i] == 70 then return true end
            end
        end
    end
    Q.say("Bring a Pokémon that knows Strength.")
    return false
end

-- Each stone slides south along a short groove. Recreate it on the plate after a reload.
local function stone(zone, key, x, z, gateX, gateZ, reverse, dropped)
    local hole = not gateX
    local refresh
    if not hole then
        refresh = actors.place {zone=zone, id=key.."Gate", x=gateX, z=gateZ, sprite=181, dir=1,
            when=function() return not s[key] end,
            talk=function()
                local p = Q.player:position()
                if p and (p.x-gateX)*reverse[1]+(p.z-gateZ)*reverse[2] == 1 then
                    Q.say("A narrow return passage leads around the barrier.")
                    G.Warp(zone,gateX-reverse[1],gateZ-reverse[2],p.dir or 1)
                    return
                end
                Q.say(dropped and "The last plate is bare. Look for a shaft upstairs." or
                    "A cable runs from the barrier to a floor plate. Push a boulder onto it from the north.")
            end}
        actors.place {zone=zone, id=key.."Rest", x=x, z=z+1, sprite=206, dir=1,
            when=function() return s[key] end}
    end
    actors.place {zone=zone, id=key, x=x, z=z, sprite=206, dir=1,
        when=function() return not s[key] and (not dropped or s.victoryDrop) end,
        talk=function(actor)
            local p = Q.player:position()
            if not p or p.x ~= x or p.z ~= z-1 then return Q.say("The groove runs south. Push from the north.") end
            if not strength() or Q.ask(hole and "Use Strength to push the boulder down the shaft?" or
                "Use Strength to slide the boulder onto the plate?") ~= 1 then return end
            if not actor:Play(G.Move.sequence({G.Move.down(1)})) then return end
            for _ = 1, 120 do
                G.HoldDirections()
                coroutine.yield()
                local info = actor:Inspect()
                if not info then return end
                if info.state ~= "playing" then
                    if info.z ~= z+1 then return end
                    if hole and not actor:Despawn() then return end
                    s[key] = true
                    if hole then return Q.say("A crash echoes below. The boulder has landed on the floor beneath you.") end
                    refresh()
                    return Q.say("The plate sinks. A barrier slides into the wall.")
                end
            end
        end}
end
stone(751,"victoryPlate1",8,19,14,14,{0,-1})
stone(752,"victoryPlate2",8,20,8,14,{0,-1})
stone(753,"victoryPlate3",10,9,15,10,{1,0})
stone(753,"victoryDrop",22,13)
stone(752,"victoryPlate4",22,15,24,20,{0,1},true)
Q.map(753):onStep(function(e)
    if e.x ~= 22 or e.z ~= 14 or Q.active() then return end
    Q.run("victory-shaft",function()
        Q.say("Loose gravel gives way under your feet!")
        G.Warp(752,22,14,1)
    end)
end)

actors.place {zone=752,id="victoryBird",sprite=4243,x=23,z=5,dir=1,
    when=function() return not s.beatMoltres end,
    talk=function(actor)
        if Q.ask("A single feather sets the dust alight. Approach the fiery bird?") ~= 1 then return end
        local result = Q.wildBattle(146,50)
        if result == G.OUTCOME_WIN or result == G.OUTCOME_CAUGHT then
            s.beatMoltres = true
            actor:Despawn()
        end
    end}

local function pickup(index, zone, x, z, id, label)
    local key = "victoryItem"..index
    actors.place {zone=zone,id=key,sprite=110,x=x,z=z,dir=1,
        when=function() return not s[key] end,
        talk=function(actor)
            if not Q.player:receiveItem(id) then return Q.say("Your Bag is full.") end
            s[key] = true
            actor:Despawn()
            Q.say("You found "..label.."!")
        end}
end
pickup(1,751,5,6,662,"TM43 (Sky Attack)")
pickup(2,751,25,17,50,"a Rare Candy")
pickup(3,752,12,24,663,"TM17 (Submission)")
pickup(4,752,5,6,27,"a Full Heal")
pickup(5,752,20,10,664,"TM05 (Mega Kick)")
pickup(6,752,27,24,55,"a Guard Spec.")
pickup(7,753,5,23,29,"a Max Revive")
pickup(8,753,25,24,391,"TM64 (Explosion)")

local moves = {
    [2]={65,75,77,73}, [5]={66,53,163,43}, [6]={66,53,17,163}, [8]={67,57,44,55},
    [9]={67,57,44,130}, [38]={18,53,98,109}, [47]={27,163,147,71}, [53]={7,163,44,103},
    [55]={13,57,93,154}, [59]={22,53,44,36}, [64]={39,94,105,50}, [66]={62,2,69,67},
    [67]={62,2,69,67}, [69]={34,75,79,22}, [70]={34,75,78,51}, [71]={34,75,79,51},
    [73]={29,57,51,48}, [87]={47,62,57,29}, [91]={75,62,48,131}, [96]={15,93,95,29},
    [97]={15,94,95,29}, [99]={52,152,11,43}, [103]={34,93,121,78}, [108]={20,122,23,48},
    [113]={30,3,121,135}, [122]={43,94,115,113}, [131]={11,57,58,47},
}
local function team(level,...)
    local party = {}
    for _, id in ipairs({...}) do party[#party+1] = {id,level,table.unpack(moves[id])} end
    return party
end
local man, woman, belt, nerd = {30,50}, {31,49}, {46,51}, {73,52}
local function trainer(i,zone,x,z,dir,range,kind,name,party,before,after)
    local key, map = "victoryTrainer"..i, Q.map(zone)
    local function challenge(actor)
        if s[key] then return Q.say(after) end
        local info = actor:Inspect()
        if not info then return end
        Q.say(before)
        if fight(map:npc(info.object),name,kind[2],party) then
            s[key] = true
            Q.say(after)
        end
    end
    actors.place {zone=zone,id=key,x=x,z=z,dir=dir,sprite=kind[1],talk=challenge}
    map:onStep(function(e)
        if s[key] or Q.active() or e.z ~= z then return end
        local distance = (e.x-x)*(dir == 2 and -1 or 1)
        if distance < 1 or distance > range then return end
        local actor = G.GetNPC(key)
        if actor then Q.run(key,function() challenge(actor) end) end
    end)
end
trainer(1,751,13,16,3,2,woman,"Lina",team(44,53,38),
    "Hear those claws on the stone? We're ready.", "Persian heard you before I did.")
trainer(2,751,17,7,2,4,man,"Roy",team(42,2,8,5,6),
    "My first partner brought three friends.", "We grew up on the same little road.")
trainer(3,752,11,18,2,2,belt,"Bo",team(43,67,66,67),
    "I train by moving rocks. How do you train?", "Try pushing south along the groove.")
trainer(4,752,6,11,3,3,nerd,"Pip",team(41,96,97,64,64),
    "Watch the pendulum swing!", "I nearly fell asleep myself.")
trainer(5,752,13,5,2,3,man,"Len",team(44,53,55),
    "My partners disagree about water.", "They agree on a good battle.")
trainer(6,752,27,9,2,1,nerd,"Hugo",team(40,5,131,108),
    "My thermometer just melted!", "Follow the heat around the east rim.")
trainer(7,752,23,23,3,3,nerd,"Dex",team(48,122),
    "One more invisible wall for you!", "That was my last trick. Good luck out there.")
trainer(8,753,12,22,2,4,man,"Max",team(43,103,91,59),
    "Three partners, three different climates.", "We take turns picking the campsite.")
trainer(9,753,7,8,3,2,woman,"Ivy",team(43,69,70,71),
    "My garden grows in the dark.", "I carry a little sunlight in my bag.")
trainer(10,753,19,12,3,2,man,"Dean",team(43,99,73,9),
    "We climbed here from the coast.", "Drop the rock down that shaft. You can follow it.")
trainer(11,753,24,21,2,3,woman,"Faye",team(43,47,87,113),
    "Need a break? My team just woke up!", "Chansey likes the warm air down here.")
