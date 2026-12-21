local Q, G = Mod.Quest(), Mod.Game
local actors, fight = require("actors"), require("pewter_npcs")
local gentleman, boy, lass = {44,76}, {11,2}, {15,3}
local fisher, sailor = {63,29}, {67,44}
-- Species, ability and attacks. Use the same Black classes as Vermilion Gym.
local moves = {
    [16]={51,16,28,98}, [19]={50,33,98,44}, [25]={9,84,98,86},
    [29]={38,33,45,24}, [32]={38,64,43,24}, [58]={22,44,52,46},
    [66]={62,2,43,67}, [72]={29,51,48,35}, [77]={50,33,52,39},
    [90]={75,55,48,110}, [116]={33,55,108,43}, [118]={33,64,48,30},
    [120]={30,55,106,229},
}
local function trainer(index, zone, x, z, dir, kind, name, level, species, before, after)
    local flag = "shipTrainer" .. index
    local map, team = Q.map(zone), {}
    for i, id in ipairs(species) do
        team[i] = {id, level, table.unpack(moves[id])}
    end
    local function challenge(actor)
        if not Q.data[flag] then
            local info = actor:Inspect()
            if not info then return end
            Q.say(before)
            if not fight(map:npc(info.object), name, kind[2], team) then return end
            Q.data[flag] = true
        end
        Q.say(after)
    end
    actors.place {id = flag, zone = zone, x = x, z = z, dir = dir, sprite = kind[1], talk = challenge}
    map:onStep(function(e)
        if Q.data[flag] or Q.active() then return end
        local dx, dz = e.x - x, e.z - z
        local distance = dir == 2 and -dx or dx
        if dz ~= 0 or distance < 1 or distance > 2 then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end

trainer(1,652,3,5,3,gentleman,"Thomas",18,{58,58},
    "Excuse me! This is a private cabin!", "A spirited pair, my Growlithe. They even bark at the waves.")
trainer(2,653,6,5,2,gentleman,"Arthur",19,{32,29},
    "I travel alone, apart from these two.", "I met both of them on a walk outside Viridian.")
trainer(3,656,3,5,3,boy,"Tyler",21,{32},
    "My Nidoran came all the way from home!", "Its horn can poison you. Careful!")
trainer(4,656,6,6,2,lass,"Ann",18,{16,29},
    "We're sailing around the world!", "I wish I could take all the Pokémon I meet back home.")
trainer(5,668,3,6,3,gentleman,"Brooks",23,{25},
    "I've trained this little fellow for years.", "A Thunder Stone? No, I like Pikachu just as it is.")
trainer(6,668,7,7,2,fisher,"Dale",17,{118,72,118},
    "I had three bites before breakfast!", "There's a Fishing Guru back in Vermilion.")
trainer(7,670,3,6,3,gentleman,"Lamar",17,{58,77},
    "My partners like the heat. How about yours?", "Ponyta needs more room to run than this cabin offers.")
trainer(8,670,7,7,2,lass,"Dawn",18,{19,25},
    "Have you seen my little friends?", "I can tell which one is hiding under the bed by its tail.")
trainer(9,662,3,6,3,sailor,"Duncan",21,{90},
    "You there! Show me what you learned ashore!", "A Shellder's shell is harder than the hull.")
trainer(10,662,7,7,2,sailor,"Leonard",17,{116,90,72},
    "My whole crew came out of the sea!", "Ever tried fishing off the pier?")
trainer(11,664,3,6,3,sailor,"Dylan",18,{72,120},
    "I caught these in a net!", "A Staryu can grow back a lost arm.")
trainer(12,663,3,6,3,sailor,"Huey",17,{116,116,116},
    "Three little jets of water, coming right up!", "I can tell my Horsea apart. Can you?")
trainer(13,665,3,6,3,sailor,"Phillip",20,{66},
    "Machop and I just finished loading the cargo!", "That was quite a workout.")
trainer(14,665,7,7,2,fisher,"Barny",17,{72,120,90},
    "Quiet! You'll scare off the fish!", "The best catches come to those who wait.")
trainer(15,675,6,8,3,sailor,"Trevor",18,{66,90},
    "Got your sea legs yet?", "Keep your eyes on the horizon. That helps.")
trainer(16,675,13,10,2,sailor,"Edmond",17,{66,72},
    "Nothing beats a battle in the sea breeze!", "The captain's still in his cabin. Even he gets seasick.")
