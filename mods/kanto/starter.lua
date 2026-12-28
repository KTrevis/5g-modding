local Patrol, actors = require("mods.actors.patrol"), require("actors")
local startRivalMusic = require("rival_music")
local redSprite = require("rival_sprites").red.sprite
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

-- A single saved choice determines both rivals, including on older saves.
local function rival(who)
    local offset = who == "red" and 1 or 0
    return starters[(state.starterChoice1g + offset) % 3 + 1]
end

-- Keep the physical order fixed. The middle Ball shares its tile with
-- the table, so select only objects at tabletop height.
local function takeBall(x)
    G.MoveProp(x, 5.5, x, 64, 0.6)
end

actors.onEnter(433, function()
    if state.starterChoice1g or state.blueBattleCompleted then
        for x = 9.5, 11.5 do takeBall(x) end
    end
end)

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
    assert(player:walkTo(7, 5))
    oak:say("Oak: Here, " .. names.player() .. "! There are 3 Pokémon here! Haha! They are inside the Poké Balls.")
    oak:say("When I was young, I was a serious Pokémon trainer!")
    oak:say("In my old age, I have only 3 left, but you can have one! Choose!")
    blue:say(name .. ": Hey! Gramps! What about me?")
    oak:say("Oak: Be patient! " .. name .. ", you can have one too!")
    assert(player:walkTo(8, 5))
    local choice, mon
    repeat
        choice = Q.starter()
        mon = starters[choice]
    until Q.ask("So! You want the " .. mon.kind .. " Pokémon, " .. mon.name .. "?") == 1
    oak:say("This Pokémon is really energetic!")
    if not G.AddPartyMember(mon.id, 5) then full() return false end
    G.FlagSet(partyMenu, 1)
    takeBall(9.5)
    return choice
end

local function lastPartner()
    local move = Patrol.Move
    local spec = {id = "starterRed", zone = 433, sprite = redSprite, x = 7, z = 11, dir = 0}
    local red, why
    for _ = 1, 90 do
        red, why = Patrol.SpawnNPC(spec)
        if why ~= "busy" then break end
        G.HoldDirections()
        coroutine.yield()
    end
    local restore = startRivalMusic("red")
    if red then
        Q.walk(red, {move.up(4), move.right(5), move.up(2)}, 600)
        red:Face(2)
    end
    oak:say("Oak: Red! Just in time! That last Poké Ball is yours.")
    takeBall(11.5)
    Q.say("Red received a " .. rival("red").name .. "!")
    if red then
        Q.say("Red: ...")
        Q.walk(red, {move.down(2), move.left(5), move.down(4)}, 600)
        red:Despawn()
    end
    restore()
    if red then
        blue:face(2)
        blue:say(names.rival() .. ": Heh. Not much of a talker, is he?")
    end
end

local function briefing()
    local mon = starters[state.starterChoice1g]
    partnerReward(mon.id, mon.name, 5)
    Q.say(names.player() .. " received a " .. mon.name .. "!")
    blue:walkTo(10, 4)
    blue:face(1)
    blue:say(names.rival() .. ": I'll take this one, then!")
    takeBall(10.5)
    Q.say(names.rival() .. " received a " .. rival().name .. "!")
    lastPartner()
    blue:walkTo(6, 4)
    blue:face(1)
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
