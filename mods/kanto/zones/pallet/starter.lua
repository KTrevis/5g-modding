local L = require("campaign.kanto_text")
local Patrol, actors = require("mods.actors.patrol"), require("characters.actors")
local startRivalMusic = require("systems.trainers.rival_music")
local redSprite = require("data.rival_sprites").red.sprite
local partnerReward = require("systems.services.partner_reward")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, player = Q.data, Q.player
local npcs, names = require("data.npcs"), require("zones.pallet.intro")
local oak, blue = npcs.oak, npcs.blue
local starters = {
    { id = 1, name = L("starter.bulbasaur"), kind = L("starter.kind.plant"), ability = 65, moves = {33, 45} },
    { id = 4, name = L("starter.charmander"), kind = L("starter.kind.fire"), ability = 66, moves = {10, 45} },
    { id = 7, name = L("starter.squirtle"), kind = L("starter.kind.water"), ability = 67, moves = {33, 39} },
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
    oak:say(L("starter.oak_your_party_is_full_make"))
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
    blue:say(L("starter.1_gramps_im_fed_up_with", name))
    oak:say(L("starter.oak_1_let_me_think_oh", name))
    local pos = assert(player:position())
    if pos.x == 6 then assert(player:walkTo(7, pos.z)) end
    assert(player:walkTo(7, 5))
    oak:say(L("starter.oak_here_1_there_are_3", names.player()))
    oak:say(L("starter.when_i_was_young_i_was"))
    oak:say(L("starter.in_my_old_age_i_have"))
    blue:say(L("starter.1_hey_gramps_what_about_me", name))
    oak:say(L("starter.oak_be_patient_1_you_can", name))
    assert(player:walkTo(8, 5))
    local choice, mon
    repeat
        choice = Q.starter()
        mon = starters[choice]
    until Q.ask(L("starter.so_you_want_the_1_pok", mon.kind, mon.name)) == 1
    oak:say(L("starter.this_pok_mon_is_really_energetic"))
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
    oak:say(L("starter.oak_red_just_in_time_that"))
    takeBall(11.5)
    Q.say(L("starter.red_received_a_1", rival("red").name))
    if red then
        Q.say(L("starter.red"))
        Q.walk(red, {move.down(2), move.left(5), move.down(4)}, 600)
        red:Despawn()
    end
    restore()
    if red then
        blue:face(2)
        blue:say(L("starter.1_heh_not_much_of_a", names.rival()))
    end
end

local function briefing()
    local mon = starters[state.starterChoice1g]
    partnerReward(mon.id, mon.name, 5)
    Q.say(L("starter.1_received_a_2", names.player(), mon.name))
    blue:walkTo(10, 4)
    blue:face(1)
    blue:say(L("starter.1_ill_take_this_one_then", names.rival()))
    takeBall(10.5)
    Q.say(L("starter.1_received_a_2", names.rival(), rival().name))
    lastPartner()
    blue:walkTo(6, 4)
    blue:face(1)
    oak:say(L("starter.oak_if_a_wild_pok_mon"))
end

Q.define {
    id = "starter", requires = {"intro"}, title = L("starter.your_first_pok_mon"),
    description = L("starter.meet_prof_oak_at_his_lab"),
    start = {zone = 433, scene = starter, onStarted = briefing},
    objectives = {{id = "choose", kind = "chooseStarter", text = L("starter.choose_a_pok_mon"), npc = oak}},
    read = function() return (state.starterChoice1g or state.blueBattleCompleted) and "REWARDED" or nil end,
    write = function(_, choice) state.starterChoice1g = choice end,
}

return rival
