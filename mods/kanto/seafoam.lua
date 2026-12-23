local effects = require("mods.visual-effects.field")
local Patrol = require("mods.actors.patrol")
local Trainer = require("trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("actors")
local fieldMoves = require("field_moves")
local kit = require("mods.puzzle-kit.puzzle")
local puzzle = kit.bind(Q)
local onEnd = require("mods.scenario-kit.scene").onEnd

-- Route 20 belongs to two independent matrices, one on each side of the caves.
local origins = {[740]={64,384}, [741]={0,416}, [747]={64,384}}
local sets = {
    [17]={51,17,98,28}, [22]={51,31,119,43}, [60]={11,55,95,3}, [61]={11,55,95,34},
    [72]={29,51,48,35}, [73]={29,51,61,35}, [86]={47,29,62,156}, [90]={75,55,48,110},
    [91]={75,62,48,131}, [116]={33,55,108,43}, [117]={38,61,108,43}, [118]={33,64,48,30},
    [119]={33,64,48,31}, [120]={30,55,105,129},
}
local function team(level, ...)
    local party = {}
    for _, species in ipairs({...}) do
        party[#party+1] = {species, level, table.unpack(sets[species])}
    end
    return party
end
local man, woman, keeper = {40,84}, {41,85}, {30,50}
local function trainer(zone, index, kind, name, x, z, dir, range, party, before, after)
    x, z = x + origins[zone][1], z + origins[zone][2]
    Trainer.place {zone = zone, id = "foamTrainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = kind[1],
        name = name, class = kind[2], party = party,
        before = before, after = after}
end

trainer(740,1,man,"Reed",25,12,3,4,team(30,72,90),
    "First one to the reef wins! Ready?", "I should have said which reef.")
trainer(740,2,man,"Finn",34,14,2,3,team(29,118,116,120),
    "I found a star in broad daylight.", "Staryu still glows under all that water.")
trainer(740,3,man,"Cal",32,19,2,4,team(30,60,61),
    "See those spirals under the waves?", "I count the turns to steady my breathing.")
trainer(740,4,man,"Hal",23,24,3,4,team(27,116,72,72,118),
    "That's my cap floating away!", "Keep it if it washes up on Cinnabar.")
trainer(740,5,man,"Noel",36,29,2,4,team(29,118,90,119),
    "Watch my wake. Something's gaining on me!", "Seaking could tow me all the way home.")
trainer(740,6,man,"Ian",27,32,2,3,team(30,116,116),
    "Can you tell these twins apart?", "One always aims for my goggles.")
trainer(740,7,woman,"Pearl",21,42,3,4,team(27,60,118,119,118,60),
    "We swim in formation. Count us in!", "The little ones set the pace.")
trainer(740,8,woman,"Coral",30,46,2,4,team(30,118,119),
    "I followed a flash of gold out here.", "All fins and scales. No treasure today.")
trainer(740,9,man,"Ari",32,50,3,3,team(27,72,72,120,116,73),
    "Mind the tentacles below us!", "Turn west here for the Seafoam Islands.")
trainer(740,10,woman,"Liv",17,47,3,3,team(29,120,120,120),
    "Three stars make a fine compass.", "Unless they all swim away!")
trainer(741,11,man,"Ray",54,13,2,4,team(31,90,91),
    "Hear that snap over the surf?", "Cloyster just cracked another shell.")
trainer(741,12,woman,"Fern",28,16,2,4,team(30,117,116,117),
    "The tide brought in a family of dragons.", "They like the cold water near the caves.")
trainer(747,13,woman,"May",42,11,2,4,team(35,119),
    "I can see the lab roof from here!", "It vanishes in the trough of every wave.")
trainer(741,14,woman,"Jo",20,18,3,3,team(30,72,116,86),
    "Feel that chill? Race me to shore!", "I heard the rapids go quiet when the second boulder fell in.")
trainer(747,15,man,"Otis",32,17,3,4,team(35,120),
    "I only brought one partner.", "One is plenty for a long swim.")
trainer(741,16,man,"Gus",43,18,3,4,team(28,116,116,117,116),
    "How far can you swim against the tide?", "I let it carry me back to the beach.")
trainer(747,17,keeper,"Kit",39,14,2,2,team(30,22,22,17),
    "My scouts spotted a blue tail in the mist!", "They came back with frost on their wings.")
trainer(747,18,woman,"Bea",24,10,3,3,team(30,90,90,91),
    "I dive for shells at low tide.", "These three came up on their own.")
trainer(747,19,woman,"Lou",22,18,2,4,team(31,118,119),
    "I train between the islands.", "Look west for the red roof of the Pokémon Center.")
trainer(747,20,woman,"Iris",10,12,3,4,team(31,60,119),
    "Last sprint before Cinnabar!", "I can almost smell the hot springs.")

local upper = kit.group(state, {"foamWest", "foamEast"}, 3)
local lower = kit.group(state, {"foamDeepWest", "foamDeepEast"}, true)
local calm, deepCalm = upper.solved, lower.solved
local function leave()
    upper.resetIncomplete()
    lower.resetIncomplete()
end
Q.map(741):onEnter(leave)
Q.map(747):onEnter(leave)

local function shaft(floor, x, key)
    local zone, z = 742 + floor, floor == 3 and 16 or 11 + floor
    local function present()
        if floor == 3 then return not state[key] end
        return (state[key] or 0) == floor
    end
    actors.place {zone=zone, id=key..floor, sprite=206, x=x, z=z-1, dir=1, when=present,
        talk=function(actor)
            local ok, why = puzzle.push(actor, {
                x=x, z=z, dx=0, dz=1, steps={Patrol.Move.down(1)}, timeout=120, remove=true,
                allow=function()
                    return fieldMoves.strength("Use Strength to push the rock into the shaft?",
                        "A Pokémon could push this rock with Strength.") == true
                end,
            })
            if why == "side" then return Q.say("Push from the north side, toward the opening.") end
            if not ok then return end
            state[key] = floor == 3 or floor + 1
            if floor < 2 then return Q.say("The rock landed with a thud one floor below.") end
            if (floor == 2 and calm()) or (floor == 3 and deepCalm()) then
                return Q.say("A splash echoes below. The rushing water falls silent.")
            end
            return Q.say("The rock splashes into the water. The current is still strong.")
        end}
    -- Keep the landing clear of the second pair on B3F.
    local landing = ({13, 14, 14, 20})[floor+1]
    puzzle.teleporter({zone=zone, x=x, z=z, name="seafoam-fall"},
        {zone=zone+1, x=x, z=landing}, function() Q.say("The ground drops away!") end)
end
for floor = 0, 3 do
    shaft(floor,20,floor == 3 and "foamDeepWest" or "foamWest")
    shaft(floor,26,floor == 3 and "foamDeepEast" or "foamEast")
end

-- The same rectangle drives the visible rapids and the forced movement.
-- Both rock pairs are pushed from the floor above, so entry also covers reloads.
local function current(zone, x, z, width, height, dir, stopped, sweep)
    local map = Q.map(zone)
    map:onEnter(function()
        effects.current{x=x, z=z, width=stopped() and 0 or width, height=height,
            dir=dir, period=zone == 745 and 3 or 2}
    end)
    puzzle.area({zone=zone, x=x, z=z, width=width, height=height, name="seafoam-rapids",
        when=function() return not stopped() end}, function(e) sweep(e.x, e.z) end)
end

current(745, 15, 4, 2, 24, 1, calm, function(x, z)
    -- Avoid the rocks and recesses on the banks at the ends of the channel.
    local landing = math.max(13, math.min(27, z + 3))
    Q.player:walkTo(x, landing)
    Q.player:walkTo(x == 15 and 12 or 19, landing)
end)
current(746, 3, 16, 26, 1, 2, deepCalm, function(x, z)
    local landing = math.max(3, x - 3)
    Q.player:walkTo(landing, z)
    Q.player:walkTo(landing, 19)
end)

local fx = require("scene_fx")
local function blizzard(actor)
    local bird, player = actor:Inspect(), G.GetPlayer().position
    fx.shot({
        frames=126, onEnd=onEnd, sound=1717, -- SEQ_SE_W059_01, Blizzard
        focus={x=bird.x, z=bird.z, frames=20},
        back=player and {x=player.x, z=player.z, at=106},
        cues={[68]=function() G.PlayCry(144) end},
    }, function(t, rect, focused)
        local cold = math.min(1, t/55, (126-t)/37)
        rect(-256, 0, 896, 216, 0x558aff, 76*cold)
        -- Interlocking ice crystals spread in from the edges.
        for i = 0, 83 do
            local x = i*6-60
            local h = (5+math.abs(i%8-4)*3+i*37%7)*cold
            local top = i%2 == 0
            rect(x, top and 0 or 216-h*.45, 12, h*.45, 0xb5eeff, 140*cold)
            rect(x+2, top and 0 or 216-h*.7, 8, h*.7, 0xb5eeff, 112*cold)
            rect(x+4, top and 0 or 216-h, 3, h, 0xecffff, 165*cold)
        end
        -- Fan out two rows of translucent pinions, then scatter them with the cry.
        local age = t-68
        local spread = math.min(1, (t-30)/38)
        if spread > 0 and focused and age < 26 then
            local alpha = math.min(215*spread, (26-age)*9)
            local drift = math.max(0,age)
            for side = -1, 1, 2 do
                for i = 1, 30 do
                    local x = 192+side*(11+i*2*spread+drift)
                    local y = 81-(i*i/21+4*math.sin(i*.25))*spread-drift
                    local h = (6+math.min(i,30-i)*1.25+i%5*2)*spread
                    rect(x-1,y,3,h,0x68cfff,alpha*math.min(.8,i/14))
                    rect(x-1,y,3,3,0xeaffff,alpha)
                    rect(x-1,y+h,2,2,0xa5faff,alpha)
                end
            end
        end
        rect(-256,0,896,216,0xeaffff,180-math.abs(age)*14)
        for i = 1, 50 do
            local x = (97*i-t*(2+i%4)-t*t*.027)%536-76
            local y = (53*i+t*(1+i%3)*.65+7*math.sin(i+t*.1))%224-4
            if i%7 == 0 then fx.star(rect,x,y,2,0xc3faff,225*cold)
            else rect(x,y,1+i%4,1+i%2,0xffffff,210*cold) end
        end
    end)
end

require("legendary") {
    zone = 746, id = "seafoamBird", sprite = 4241, x = 16, z = 9,
    intro = blizzard, species = 144, level = 50, flag = "beatArticuno",
    prompt = "Frost settles on your sleeves. Approach the silent bird?",
}

Q.map(740):onInteract(90,390,function()
    Q.say("Route 19. Swim south, then turn west at the sandbar for the Seafoam Islands.")
end)
Q.map(741):onInteract(13,432,function()
    Q.say("East entrance. Push both boulders down three floors to calm the channel to the west.")
end)
Q.map(747):onInteract(119,400,function()
    Q.say("West entrance. Cinnabar Island lies across the water to the west.")
end)
Q.map(746):onInteract(24,21,function()
    Q.say(deepCalm() and "The water is calm. A cold wind blows from the north bank." or
        "Danger! Push both boulders into the shafts one floor above to stop the rapids.")
end)
Q.map(746):onInteract(9,10,function()
    Q.say("Survey log: Ice keeps forming on the north bank, even in midsummer. We found a blue feather in the frost.")
end)
