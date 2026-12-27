local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, moves, items = require("actors"), require("move_specialists"), require("items")
local state = Q.data
local ultimate = {
    [3]={338,"taughtFrenzyPlant"}, [6]={307,"taughtBlastBurn"}, [9]={308,"taughtHydroCannon"},
}

local function master()
    if state.taughtBlastBurn and state.taughtHydroCannon and state.taughtFrenzyPlant then
        return Q.say("You've learned all three of my techniques. Take good care of your partners!")
    end
    local mon = G.GetPartyMember(1)
    local lesson = mon and mon.isEgg==0 and ultimate[mon.species]
    if not lesson then return Q.say("Put Venusaur, Charizard or Blastoise first in your party. I'd like to see how they lead.") end
    local move, key = table.unpack(lesson)
    local name = G.MoveName(move)
    if state[key] then return Q.say("I've already passed on " .. name .. ". Try leading with another partner.") end
    if Q.ask("May I teach " .. mon:Name() .. " my ultimate technique, " .. name .. "?") ~= 1 then return end
    if Q.ask("I can only teach " .. name .. " once. Are you sure?") ~= 1 or not mon:IsValid() then return end
    if moves.teach(mon,move,name) then
        state[key]=true
        Q.say(mon:Name() .. " learned " .. name .. "! Give it time to rest after each attack.")
    end
end
actors.place {zone=836,id="brink-master",sprite=29,x=4,z=5,dir=1,talk=master}

local TINY, BIG = 86, 87
local function recall(mon)
    local known, options, ids = {}, {}, {}
    for i=1,4 do known[mon["move"..i]]=true end
    -- BW_MOVE_MAX. Only level-up moves available at this level, never TMs or egg moves.
    for id=1,559 do
        if not known[id] then
            local how=G.SpeciesLearns(mon.species,mon.form,id,mon.level)
            if how and how>0 and how & 1 ~= 0 then
                options[#options+1], ids[#ids+1] = G.MoveName(id), id
            end
        end
    end
    if #options==0 then Q.say("Your Pokémon already knows everything I can help it remember.") return end
    local offset=0
    while true do
        local page={}
        for i=offset+1,math.min(offset+5,#options) do page[#page+1]=options[i] end
        if #options>5 then page[#page+1]="More moves" end
        local choice=Q.choose("Which move should it remember?",page)
        if not choice then return end
        if #options<=5 or choice<#page then return ids[offset+choice] end
        offset=offset+5
        if offset>=#options then offset=0 end
    end
end
local function reminder()
    local bag=G.GetInventory()
    local tiny,big=bag:Count(TINY)>=2,bag:Count(BIG)>=1
    if not tiny and not big then return Q.say("I'll help a Pokémon remember a move for two TinyMushrooms or one Big Mushroom.") end
    if Q.ask("Trade mushrooms for a move your Pokémon used to know?")~=1 then return end
    local mon,why=Q.choosePokemon("Who needs a reminder?",function(m)
        if m.isEgg==0 then return m:Name() end
    end)
    if why=="empty" then return Q.say("Come back with a Pokémon.") end
    if not mon then return end
    local move=recall(mon)
    if not move or not mon:IsValid() then return end
    local name=G.MoveName(move)
    if tiny and big then
        local choice=Q.choose("Which mushrooms will you give me?",{"Two TinyMushrooms","One Big Mushroom"})
        if not choice then return end
        tiny=choice==1
    end
    local fee=tiny and "two TinyMushrooms" or "one Big Mushroom"
    if Q.ask("Teach " .. name .. " for " .. fee .. "?")~=1 or not mon:IsValid() then return end
    if moves.teach(mon,move,name,function()
        if bag:Remove(tiny and TINY or BIG,tiny and 2 or 1) then return true end
        Q.say("Check your Bag again.")
    end) then
        Q.say(mon:Name() .. " remembered " .. name .. "! Thanks for the mushrooms.")
    end
end
actors.place {zone=837,id="island-reminder",sprite=24,x=4,z=5,dir=3,talk=reminder}

-- The map already contains the full gallery. The digger blocks its one-tile neck.
actors.place {zone=890,id="path-digger",sprite=64,x=8,z=15,dir=0,
    when=function() return G.NationalDex()~=1 end,
    talk=function() Q.say("Keep back! I'm cutting through this rock. Come see how far I've got once you have the National Pokédex.") end}
actors.place {zone=890,id="path-prospector",sprite=64,x=14,z=14,dir=1,
    when=function() return G.NationalDex()==1 end,
    talk=function()
        if state.threeIsleNugget then return Q.say("I can feel the sea breeze all the way through the tunnel now!") end
        Q.say("I broke through to the other side! This glint of gold was hiding in the last rock.")
        if not Q.player:receiveItem(items.nugget) then return Q.say("Come back with room for a Nugget.") end
        state.threeIsleNugget=true
        Q.reward(items.nugget,"Nugget","Three Isle Path",items.keyItemJingle)
    end}
