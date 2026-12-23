local partnerReward = require("partner_reward")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, player = Q.data, Q.player
local npcs, names = require("npcs"), require("intro")
local oak, blue = npcs.oak, npcs.blue
local starters = {
    { id = 1, name = "Bulbasaur", kind = "plant", ability = 65, moves = {33, 45} },
    { id = 4, name = "Charmander", kind = "fire", ability = 66, moves = {10, 45} },
    { id = 7, name = "Squirtle", kind = "water", ability = 67, moves = {33, 39} },
}

local function rival()
    return starters[state.starterChoice1g % 3 + 1]
end

Mod.On("starter.choices", function(e)
    if Q.active() ~= "starter" then return end
    for i, mon in ipairs(starters) do e.species[i] = mon.id end
end)

local function full()
    oak:say("Oak: Your party is full! Make room for a Pokémon and come back.")
end

-- Black unlocks the party and the Pokédex separately. Repair older saves
-- before the game chooses the field menu layout.
local partyMenu = 0x961
Q.onReady(function()
    if G.PartyCount() > 0 and G.Flag(partyMenu) == 0 then G.FlagSet(partyMenu, 1) end
end)

local function starter()
    if G.PartyCount() >= 6 then full() return false end
    local name = names.rival()
    blue:say(name .. ": Gramps! I'm fed up with waiting!")
    oak:say("Oak: " .. name .. "? Let me think... Oh, that's right, I told you to come! Just wait!")
    local pos = assert(player:position())
    if pos.x == 6 then assert(player:walkTo(7, pos.z)) end
    if pos.z > 5 then assert(player:walkTo(math.max(7, pos.x), 5)) end
    oak:say("Oak: Here, " .. names.player() .. "! There are 3 Pokémon here! Haha! They are inside the Poké Balls.")
    oak:say("When I was young, I was a serious Pokémon trainer!")
    oak:say("In my old age, I have only 3 left, but you can have one! Choose!")
    blue:say(name .. ": Hey! Gramps! What about me?")
    oak:say("Oak: Be patient! " .. name .. ", you can have one too!")
    local choice, mon
    repeat
        choice = Q.starter()
        mon = starters[choice]
    until Q.ask("So! You want the " .. mon.kind .. " Pokémon, " .. mon.name .. "?") == 1
    oak:say("This Pokémon is really energetic!")
    if not G.AddPartyMember(mon.id, 5) then full() return false end
    G.FlagSet(partyMenu, 1)
    return choice
end

local function briefing()
    local mon = starters[state.starterChoice1g]
    partnerReward(mon.id, mon.name, 5)
    Q.say(names.player() .. " received a " .. mon.name .. "!")
    blue:say(names.rival() .. ": I'll take this one, then!")
    Q.say(names.rival() .. " received a " .. rival().name .. "!")
    oak:say("Oak: If a wild Pokémon appears, your Pokémon can fight against it!")
end

Q.define {
    id = "starter", requires = {"intro"}, title = "Your first Pokémon",
    description = "Meet Prof. Oak at his lab in Pallet Town.",
    start = {zone = 433, scene = starter, onStarted = briefing},
    objectives = {{id = "choose", kind = "chooseStarter", text = "Choose a Pokémon", npc = oak}},
    read = function() return (state.starterChoice1g or state.blueBattleCompleted) and "REWARDED" or nil end,
    write = function(_, choice) state.starterChoice1g = choice end,
}

return rival
