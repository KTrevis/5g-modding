local slidingGate = require("sliding_gate")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Trainer = require("trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local s, actors = Q.data, require("actors")
local fieldMoves = require("field_moves")
local effects = require("mods.visual-effects.field")
local cutscene = require("mods.cutscene-kit.cutscene")
local onEnd = require("mods.scenario-kit.scene").onEnd

-- All grooves point south. The native Castelia switch lies two tiles
-- below the stationary player once the Strength animation has ended.
local function pressPlate()
    local lit = true
    local function clear()
        if lit then effects.radialLight() lit=false end
    end
    onEnd(clear)
    G.PlaySound(1370)
    cutscene.animate(16, function(t)
        effects.radialLight{radius=3,falloff=11,edge=0xffb52c,glow=true,
            opacity=math.min(144,t*32,(17-t)*18),offsetX=0,offsetY=34}
    end)
    clear()
end

World.group({751, 752, 753}, function()
    s.victoryDrop = nil
    for i = 1, 4 do s["victoryPlate"..i] = nil end
end)

-- Each stone slides south along a short groove. Recreate it on the plate after a reload.
local function stone(zone, key, x, z, gateX, gateZ, reverse, dropped)
    local hole = not gateX
    local open
    if not hole then
        -- Block both halves of the rock. Only the far side offers the return path.
        local dx, dz = reverse[1], reverse[2]
        local cross = World.warp {zone=zone, x=gateX-dx, z=gateZ-dz}
        local back = {x=gateX+dx, z=gateZ+dz, inspect=function()
            Q.say("A narrow return passage leads around the barrier.")
            cross(Q.player:position().dir)
        end}
        local panels = {{gateX+.5+dx*.5, gateZ+.5+dz*.5, 1.5*math.abs(dz), -1.5*dx}}
        open = slidingGate {zone=zone, key=key, x=gateX, z=gateZ, panels=panels, back=back, focus=true, silentLatch=true,
            inspect=function()
                Q.say(dropped and "The last plate is bare. Look for a shaft upstairs." or
                    "A rock blocks the passage. Push a boulder onto the floor plate from the north.")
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
            if hole then
                if not actor:Despawn() then return end
                Mod.Game.PlaySound(1370) -- SEQ_SE_WALL_HIT
                s[key] = true
                return Q.say("A crash echoes below. The boulder has landed on the floor beneath you.")
            end
            pressPlate()
            open()
            return Q.say("The plate sinks. The rock slides into the wall.")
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

require("legendary") {
    intro = require("field_lighting").bird{species=146, sound=1815, cry=72, pan=18, tint=0xbf3910, flare=0xffda73},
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
trainer(1,751,13,16,3,2,woman,"Lina",{{53,42,7,154,103,185,6}, {77,42,50,97,36,83,23}, {78,42,50,31,83,23,45}, {37,42,18,53,109,98,286}, {38,42,18,219,261,109,83}},
    "Hear those claws on the stone? We're ready.", "Persian heard you before I did.")
trainer(2,751,17,7,2,4,man,"Roy",{{20,42,50,162,228,184,98}, {2,42,65,75,79,230,235}, {8,42,67,55,44,229,39}, {5,42,66,53,163,108,184}, {6,42,66,53,17,108,184}},
    "My first partner brought four friends.", "We grew up on the same little road.")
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
trainer(8,753,12,22,2,4,man,"Max",{{103,42,34,121,93,78,79}, {28,42,8,154,129,40,28}, {91,42,75,131,191,62,48}, {101,42,43,209,49,103,113}, {59,42,22,172,46,44,36}},
    "Five partners, five different climates.", "We take turns picking the campsite.")
trainer(9,753,7,8,3,2,woman,"Ivy",{{69,42,34,75,51,78,77}, {70,42,34,75,51,79,77}, {71,42,34,75,51,78,79}, {46,42,27,74,163,141,78}, {47,42,27,147,163,141,77}},
    "My garden grows in the dark.", "I carry a little sunlight in my bag.")
trainer(10,753,19,12,3,2,man,"Dean",{{99,41,52,12,23,341,145}, {61,42,11,34,3,55,95}, {73,42,29,112,35,61,51}, {117,42,38,55,108,239,43}, {9,43,67,55,44,229,240}},
    "We climbed here from the coast.", "Drop the rock down that shaft. You can follow it.")
trainer(11,753,24,21,2,3,woman,"Faye",{{35,42,56,113,322,3,227}, {39,42,56,47,34,205,50}, {53,42,7,6,185,44,103}, {87,42,47,329,36,156,62}, {113,42,30,47,121,135,107}},
    "Need a break? My team just woke up!", "Chansey likes the warm air down here.")

-- Species without Double-Edge in the Kanto portion of FireRed's tutor learnsets.
local excluded = {}
for _, species in ipairs({10,11,13,14,88,89,92,93,100,101,109,110,129,132}) do excluded[species] = true end
actors.place {zone=752, id="victory-double-edge", sprite=46, x=26, z=12, dir=1,
    talk=require("move_specialists").tutor("taughtDoubleEdge", 38, "Double-Edge",
        "Double-Edge hurts the user too. Keep an eye on its HP!",
        function(mon) return mon.species <= 151 and not excluded[mon.species] end)}
