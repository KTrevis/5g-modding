local Q, G = Mod.Quest(), Mod.Game
local state, actors, items = Q.data, require("actors"), require("items")
local moves, fight = require("field_moves"), require("pewter_npcs")
local north, slope, south = 536, 539, 542
local origin = {[north] = 160, [slope] = 224, [south] = 352}

-- Positions below are local to the three route plans.
local vectors = {[0] = {0,-1}, {0,1}, {-1,0}, {1,0}}
local function trainer(index, zone, kind, name, x, z, dir, range, party, before, after)
    local flag, map = "beatCyclist" .. index, Q.map(zone)
    z = z + origin[zone]
    local function challenge(actor)
        if state[flag] then Q.say(after) return end
        local info = actor:Inspect()
        if not info then return end
        Q.say(before)
        if fight(map:npc(info.object), name, kind[2], party) then
            state[flag] = true
            Q.say(after)
        end
    end
    actors.place {zone = zone, id = flag, sprite = kind[1], x = x, z = z, dir = dir, talk = challenge}
    local dx, dz = vectors[dir][1], vectors[dir][2]
    map:onStep(function(e)
        if state[flag] or Q.active() then return end
        local distance = (e.x - x) * dx + (e.z - z) * dz
        if distance < 1 or distance > range or x + dx * distance ~= e.x or z + dz * distance ~= e.z then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end

local biker, tough, keeper = {62,72}, {61,57}, {30,50}
local machop, mankey = {66,29,62,2,43,67}, {56,29,72,2,10,154}
local machoke, primeape = {67,29,62,2,67,69}, {57,29,72,2,154,10}
local grimer, weezing = {88,26,1,124,1,50}, {110,28,26,123,33,108}
local koffing, voltorb = {109,25,26,123,33,108}, {100,29,43,49,33,103}
local spearow = {21,26,51,64,43,31}
trainer(1, north, biker, "Kip", 39,42, 2,3, {{88,29,1,124,1,50},{109,29,26,123,33,108}},
    "Hold up! Can you tell which tire smells funny?", "Oh. Grimer got into my saddlebag again.")
trainer(2, north, tough, "Finn", 36,44, 3,4, {{66,28,62,2,43,67},{56,28,72,2,10,154},{66,28,62,2,43,67}},
    "My crew can lift a bike with one finger!", "Putting it down gently is harder.")
trainer(3, north, tough, "Dale", 33,43, 0,2, {mankey,machop},
    "You got past that sleeping giant?", "I tried ringing my bell for an hour.")
trainer(4, north, biker, "Rudy", 31,42, 2,3, {{110,33,26,123,33,108}},
    "My partner runs on fumes!", "Best stay upwind of us.")
trainer(5, north, tough, "Gene", 28,41, 3,3, {{66,33,62,2,43,67}},
    "Last one up the hill carries the bikes!", "Machop likes that part best.")
trainer(6, north, biker, "Walt", 25,43, 3,4, {grimer,grimer,grimer,grimer},
    "I found a shortcut through a drain.", "Four new friends and a ruined jacket!")
trainer(7, slope, tough, "Leon", 33,19, 2,4, {mankey,primeape},
    "Race you to the next bend!", "My Primeape hates coming second.")
trainer(8, slope, tough, "Glen", 32,16, 3,2, {machop,machoke},
    "We train with the wind against us.", "Now for the ride back up!")
trainer(9, slope, biker, "Clay", 25,18, 0,4, {weezing,{109,28,26,123,33,108},weezing},
    "Did you see that cloud behind me?", "No rain today. Just Weezing.")
trainer(10, slope, biker, "Lyle", 27,32, 2,3, {{89,33,1,124,1,50}},
    "See that slick on the road?", "I'll get a mop.")
trainer(11, slope, biker, "Oren", 39,34, 3,4, {voltorb,voltorb},
    "Those red lights aren't reflectors!", "They spark every time I brake.")
trainer(12, slope, tough, "Hank", 41,58, 2,2, {{67,33,62,2,67,69}},
    "My chain snapped. Want a battle while I wait?", "Machoke just tied the ends together!")
trainer(13, slope, tough, "Bert", 24,68, 3,3, {{56,26,72,2,10,154},{56,26,72,2,10,154},{67,26,62,2,67,69},{66,26,62,2,43,67}},
    "Four training partners. Pick a lane!", "We take turns leading the pack.")
trainer(14, slope, tough, "Cody", 39,98, 3,4, {primeape,machoke},
    "My partners keep racing each other.", "At least we all made it here together.")
trainer(15, slope, biker, "Joel", 27,98, 2,3, {{110,29,26,123,33,108},{89,29,1,124,1,50}},
    "Hear the sea below us?", "I come down here to listen to the waves.")
trainer(16, slope, biker, "Rex", 32,119, 1,3, {koffing,{110,25,26,123,33,108},koffing,koffing,{110,25,26,123,33,108}},
    "One last sprint before the bend!", "Stay on the road. It turns east for Fuchsia.")
trainer(17, south, keeper, "Noel", 42,23, 3,4, {{21,29,51,64,43,31},{22,29,51,64,31,43}},
    "I can spot a Spearow from a mile away!", "Fearow spotted you first.")
trainer(18, south, keeper, "Evan", 46,26, 2,4, {{85,34,50,31,64,45}},
    "Can a bird outrun a bike?", "Dodrio would rather run than fly.")
trainer(19, south, keeper, "Ivo", 48,24, 2,4, {spearow,spearow,{22,26,51,64,31,43},spearow},
    "Listen for the leader of my flock.", "One low call and three high ones. Hear it?")

-- The tree, like the other Kanto shortcuts, stays cut in this save.
actors.place {zone = north, id = "cutRoute16", sprite = moves.cutTreeSprite, x = 55, z = 201, dir = 1,
    when = function() return not state.cutRoute16 end,
    talk = function(actor)
        if moves.cut() and actor:Despawn() then state.cutRoute16 = true end
    end}

local function resident(zone, id, sprite, x, z, dir, text)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir,
        talk = function() Q.say(text) end}
end
resident(537, "fly-fearow", 4118, 10, 5, 2, "Fearow spreads its wings. Fwee-ow!")
actors.place {zone = 537, id = "fly-pilot", sprite = 14, x = 5, z = 5, dir = 3,
    talk = function()
        if not state.gotHM02 and not Q.player:hasItem(items.hm02) then
            Q.say("You found my little hideaway! Fearow and I take the short way home.")
            if not Q.player:receiveItem(items.hm02) then Q.say("Make room in your Bag for a Hidden Machine.") return end
            state.gotHM02 = true
            Q.say("You received HM02! It teaches Fly.")
            Q.reward(items.hm02, "HM02 - Fly", "Route 16")
        end
        if G.BadgeHas(2) ~= 1 then
            Q.say("You'll need the Thunder Badge from Vermilion to use Fly outside of battle.")
        else
            Q.say("With the Thunder Badge, a Pokémon that knows Fly can carry you back to familiar towns.")
        end
    end}

-- Both gates face east. Seal the entire west approach, including the edges
-- off the carpet. Keep the exit clear for a stranded rider coming from the west.
local function gate(zone, first, last)
    local map = Q.map(zone)
    local west
    local function closed() return not west and not Q.player:hasItem(items.bicycle) end
    local function barrier()
        local block = closed()
        for z = first, last do
            if not G.SetTileBlocked(5, z, block) then return false end
        end
        return true
    end
    actors.onEnter(zone, function()
        local pos = Q.player:position()
        if not pos then return false end
        west = pos.x < 6
        return barrier()
    end)
    local function check()
        if Q.player:hasItem(items.bicycle) then
            Q.say("You've got your Bicycle. Keep an eye out for other riders on the hill!")
        else
            Q.say("Cycling Road is for bicycles only. The Bike Shop is in Cerulean City.")
        end
    end
    if zone == 543 then
        actors.onTalk(map:npc(0), check)
    else
        actors.place {zone = zone, id = "cycling-guard", sprite = 72, x = 7, z = 9, dir = 1, talk = check}
    end
    for z = first, last do map:onInteract(5, z, check, closed) end
    map:onStep(function(e)
        if e.x ~= 6 or e.z < first or e.z > last then return end
        if west then
            west = false
            barrier()
        elseif closed() then
            Q.run("cycling-check", check)
        end
    end)
end
gate(538, 9, 13)
gate(543, 4, 11) -- Bookshelves close the passage at (5,3).
resident(538, "cycling-walker", 44, 8, 4, 1, "The north path is open to walkers. There's a cottage just beyond the gate.")
resident(718, "cycling-boy", 8, 7, 5, 2, "From up here I can see the whole line of riders waiting at the top!")
resident(718, "cycling-girl", 9, 5, 6, 3, "I saw a huge bird land by that little cottage.")
actors.place {zone = 720, id = "cycling-trader", sprite = 12, x = 9, z = 6, dir = 2,
    talk = function()
        if state.tradedMarc then Q.say("Slowbro is still staring out the window. How's MARC?") return end
        if Q.ask("Would you trade a Slowbro for MARC, my Lickitung?") ~= 1 then return end
        local mon = Q.choosePokemon("Choose a Slowbro.", function(m)
            return (m:Name() or "Pokémon") .. " Lv. " .. m.level
        end)
        if not mon then return end
        if mon.species ~= 80 then Q.say("I'm looking for a Slowbro. I'll wait here.") return end
        if not mon:Trade {wanted = 80, species = 108, trainer = "Toby", trainerId = 50720,
            female = false, nickname = "MARC"} then
            Q.say("The trade didn't go through. Check for a held item first.")
            return
        end
        state.tradedMarc = true
        Q.say("You traded Slowbro for MARC, a Lickitung!")
    end}

local function hidden(x, z, flag, item, name)
    Q.map(slope):onInteract(x, z + origin[slope], function()
        if not Q.player:receiveItem(item) then Q.say("Your Bag is full.") return end
        state[flag] = true
        Q.say("You found a " .. name .. " by the roadside!")
        Q.reward(item, name, "Cycling Road")
    end, function() return not state[flag] end)
end
hidden(37, 14, "cyclingCandy", 50, "Rare Candy")
hidden(27, 45, "cyclingRestore", 23, "Full Restore")
hidden(42, 72, "cyclingPPUp", 51, "PP Up")
hidden(25, 91, "cyclingRevive", 29, "Max Revive")
hidden(30, 121, "cyclingElixir", 41, "Max Elixir")

local function sign(zone, x, z, text)
    Q.map(zone):onInteract(x, z + origin[zone], function() Q.say(text) end)
end
sign(north, 28, 47, "Cycling Road - Follow Route 17 south to Fuchsia City.")
sign(south, 13, 7, "Route 18 - North to Cycling Road. East to Fuchsia City.")
sign(south, 39, 17, "End of Cycling Road. Walk your bike through the gate.")
sign(south, 54, 17, "Route 18 - Fuchsia City is just ahead to the east.")
sign(slope, 34, 39, "Route 17 - Celadon City to Fuchsia City. Check the verges for lost items.")
sign(slope, 34, 54, "Trainer Tips - Even two Pokémon of the same species and level can have different strengths.")
sign(slope, 34, 69, "Trainer Tips - Pull over to the side before you check your Bag.")
sign(slope, 34, 83, "Keep the road clean! Throw Poké Balls, not litter.")
sign(slope, 34, 111, "End of the slope ahead. Watch for the bend to Fuchsia City.")

-- The 5G observation decks have windows instead of binoculars.
local function view(zone, x, width, text)
    for i = x, x + width - 1 do
        Q.map(zone):onInteract(i, 3, function() Q.say(text) end)
    end
end
view(718, 4, 2, "You can make out the rooftop of the Celadon Department Store.")
view(718, 8, 2, "Two long lanes stretch south across the water.")
view(720, 5, 3, "Far to the west, you can just see the roofs of Pallet Town.")
view(720, 10, 3, "A group of swimmers is heading out to sea.")
