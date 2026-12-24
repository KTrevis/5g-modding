local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Trainer = require("trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local s, actors = Q.data, require("actors")
local fieldMoves = require("field_moves")

World.group({751, 752, 753}, function()
    s.victoryDrop = nil
    for i = 1, 4 do s["victoryPlate"..i] = nil end
end)

-- Each stone slides south along a short groove. Recreate it on the plate after a reload.
local function stone(zone, key, x, z, gateX, gateZ, reverse, dropped)
    local hole = not gateX
    local refresh
    if not hole then
        local cross = World.passage({zone=zone, x=gateX, z=gateZ}, reverse[1], reverse[2], function()
            Q.say("A narrow return passage leads around the barrier.")
        end)
        refresh = actors.place {zone=zone, id=key.."Gate", x=gateX, z=gateZ, sprite=181, dir=1,
            when=function() return not s[key] end,
            talk=function()
                if cross(Q.player:position()) then return end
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
            if not fieldMoves.strength(hole and "Use Strength to push the boulder down the shaft?" or
                "Use Strength to slide the boulder onto the plate?") then return end
            local ok, _, info = Q.walk(actor, {Patrol.Move.down(1)}, 120)
            if not ok or info.z ~= z+1 then return end
            if hole and not actor:Despawn() then return end
            s[key] = true
            if hole then return Q.say("A crash echoes below. The boulder has landed on the floor beneath you.") end
            refresh()
            return Q.say("The plate sinks. A barrier slides into the wall.")
        end}
end
stone(751,"victoryPlate1",8,19,14,14,{0,-1})
stone(752,"victoryPlate2",8,20,8,14,{0,-1})
stone(753,"victoryPlate3",10,9,15,10,{1,0})
stone(753,"victoryDrop",22,13)
stone(752,"victoryPlate4",22,15,24,20,{0,1},true)
local puzzle = require("mods.puzzle-kit.puzzle").bind(Q)
puzzle.teleporter({name="victory-shaft", zone=753, x=22, z=14}, {zone=752, x=22, z=14, dir=1},
    function() Q.say("Loose gravel gives way under your feet!") end)

local fx = require("scene_fx")
local function ignition(actor)
    local target, player = actor:Inspect(), G.GetPlayer().position
    local focused = G.FocusCamera(target.x, target.z, 18)
    local sin, min, max = math.sin, math.min, math.max
    G.PlaySound(1815) -- SEQ_SE_W221_NOISE, Sacred Fire
    fx.run(126, function(t, rect)
        G.HoldDirections()
        if t == 72 then G.PlayCry(146) end
        if t == 108 and focused then G.FocusCamera(player.x, player.z, 18) end
        local burst = max(0,t-72)
        local heat = min(1,t/45,(126-t)/42)
        rect(-256,0,896,216,0x561108,96*heat)
        -- Two banks of fire rise beside the bird and part as it calls.
        if focused and t >= 18 and t <= 108 then
            local rise = min(1,(t-18)/50,(108-t)/35)
            for side=-1,1,2 do
                for i=0,11 do
                    local phase = i*1.6+t*.21+side
                    local x = 192+side*(38+4*i+burst*2.7)
                    local y = 114-i*.5
                    local h = (17+36*sin(i*.27)+10*sin(phase))*rise
                    for j=0,5 do
                        local w = 9-j
                        local px = x-w*.5+j*sin(phase+j*.6)
                        rect(px,y-h*(j+1)/6,w,h/6+1,j<3 and 0xff870e or 0xf13b0d,205*rise)
                        if j<3 then rect(px+2,y-h*(j+1)/10,w-4,h/10+1,0xffea65,230*rise) end
                    end
                end
            end
        end
        if burst>0 then fx.ring(rect,192,109,burst*4,.32,0xffcb50,245-burst*6) end
        for i=1,52 do
            local age = (i*37+t*(1+i%3*.45))%142
            local x = 192+(i%2*2-1)*(16+i*29%122+burst*1.6)+7*sin(i+age*.07)
            local y = 135-age
            local alpha = min(age*7,(142-age)*8,240)*heat
            if i%7==0 then fx.star(rect,x,y,2,0xfff090,alpha)
            else rect(x,y,2,2+i%3,i%3==0 and 0xff7310 or 0xffcf38,alpha) end
        end
        rect(-256,0,896,216,0xffecaf,190-math.abs(t-72)*15)
    end)
    if focused then G.FollowPlayer() end
end

require("legendary") {
    intro = ignition,
    unlocked = function() return not s.moltresDefeated end,
    onMiss = function(actor, outcome)
        if outcome == G.OUTCOME_WIN then
            s.moltresDefeated = true
            actor:Despawn()
        elseif outcome == G.OUTCOME_FLED then
            actor:Despawn()
            Q.say("Moltres flew away!")
        end
    end,
    zone = 874, id = "emberMoltres", sprite = 4243, x = 15, z = 11,
    species = 146, level = 50, flag = "beatMoltres",
    prompt = "A single feather sets the dust alight. Approach the fiery bird?",
}

local groundItem = require("pickup")
local function pickup(index, zone, x, z, id, label)
    groundItem(zone, "victoryItem" .. index, x, z, id, label)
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
local function trainer(i, zone, x, z, dir, range, kind, name, party, before, after)
    Trainer.place {zone = zone, id = "victoryTrainer" .. i,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end
trainer(1,751,13,16,3,2,woman,"Lina",team(44,53,38),
    "Hear those claws on the stone? We're ready.", "Persian heard you before I did.")
trainer(2,751,17,7,2,4,man,"Roy",team(42,2,8,5,6),
    "My first partner brought three friends.", "We grew up on the same little road.")
trainer(3,752,11,18,1,3,belt,"Bo",team(43,67,66,67),
    "I train by moving rocks. How do you train?", "Try pushing south along the groove.")
trainer(4,752,6,11,3,3,nerd,"Pip",team(41,96,97,64,64),
    "Watch the pendulum swing!", "I nearly fell asleep myself.")
trainer(5,752,13,5,2,3,man,"Len",team(44,53,55),
    "My partners disagree about water.", "They agree on a good battle.")
trainer(6,752,27,9,2,2,nerd,"Hugo",team(40,5,131,108),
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

-- Species without Double-Edge in the Kanto portion of FireRed's tutor learnsets.
local excluded = {}
for _, species in ipairs({10,11,13,14,88,89,92,93,100,101,109,110,129,132}) do excluded[species] = true end
actors.place {zone=752, id="victory-double-edge", sprite=46, x=26, z=12, dir=1,
    talk=require("move_specialists").tutor("taughtDoubleEdge", 38, "Double-Edge",
        "Double-Edge hurts the user too. Keep an eye on its HP!",
        function(mon) return mon.species <= 151 and not excluded[mon.species] end)}
