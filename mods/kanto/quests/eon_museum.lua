local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, eon = require("characters.actors"), require("quests.eon_config")
local lighting = require("systems.field.field_lighting")
local kit = require("mods.cutscene-kit.cutscene")
local state, player = Q.data, Q.player

local function resonance()
    local p = player:position()
    lighting.shot(p.x, p.z, 1, function(_, _, glow)
        kit.animate(72, function(t)
            if t == 36 then G.PlayCry(381) end
            local pulse = math.sin(math.pi * t / 72)
            glow(0x84e8ff, 4, 12 + math.floor(25 * pulse), math.floor(215 * pulse), 0, -6)
        end)
    end)
end

local Trainer, classes = require("systems.trainers.trainer"), require("data.classes")
local team = {
    -- Species, level, ability, four moves and optional held item.
    {227,65,5,191,413,211,18},           -- Skarmory
    {344,66,26,414,94,58,115},           -- Claydol
    {306,66,69,457,89,231,38},           -- Aggron
    {346,67,21,202,246,105,92},          -- Cradily
    {348,67,4,404,157,401,14},           -- Armaldo
    {376,70,29,309,428,89,418,item=158}, -- Metagross
}

local function challenge(actor)
    if state.beatSteven then
        return Q.say(L("eon_museum.steven_my_metagross_is_still_puzzling"))
    end
    if Q.ask(L("eon_museum.steven_latios_chose_you_care_to")) ~= 1 then
        return Q.say(L("eon_museum.steven_take_your_time_i_could"))
    end
    local npc = Q.map(444):npc(actor:Inspect().object)
    if Trainer.fight(npc, L("eon_museum.steven"), classes.steven, team, {
        id="museum-steven", ai=7, moneyRate=25,
        defeat=L("eon_museum.youve_brought_out_a_brilliance_ive"),
    }) then
        state.beatSteven = true
        Q.say(L("eon_museum.steven_that_settles_it_the_finest"))
    end
end

local function identify(actor)
    if state.eonCaught then return challenge(actor) end
    if state.eonIdentified then
        return Q.say(L("eon_museum.steven_latios_is_waiting_outside_the"))
    end
    if not player:hasItem(eon.stone) then
        return Q.say(L("eon_museum.steven_bring_me_the_enigma_stone"))
    end
    Q.say(L("eon_museum.steven_hold_it_up_to_the"))
    Q.say(L("eon_museum.steven_the_shell_is_flaking_off"))
    -- Keep the stone until the Bag accepts the reward. Do not yield mid-exchange.
    if not player:receiveItem(eon.dew) then
        return Q.say(L("eon_museum.steven_make_some_room_in_your"))
    end
    if not player:handOverItem(eon.stone) then
        player:handOverItem(eon.dew)
        return Q.say(L("eon_museum.steven_let_me_take_another_look"))
    end
    state.eonIdentified = true
    Q.reward(eon.dew, L("eon_museum.soul_dew"), L("eon_museum.added_to_the_bag"))
    resonance()
    Q.say(L("eon_museum.steven_that_cry_came_from_outside"))
    Q.say(L("eon_museum.steven_the_soul_dew_holds_the"))
end

actors.place {
    zone = 444, id = "museum-steven", sprite = eon.steven, x = 14, z = 9, dir = 3,
    when = function() return state.eonIntro end,
    talk = identify,
}

require("quests.legendary") {
    zone = 443, id = "pewter-latios", sprite = eon.latios, x = 40, z = 35,
    species = 381, level = 65, flag = "eonCaught",
    unlocked = function() return state.eonIdentified end,
    prompt = L("eon_museum.latios_glides_closer_challenge_latios"),
    intro = function() G.PlayCry(381) end,
}
