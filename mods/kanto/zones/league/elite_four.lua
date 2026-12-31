local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local classes = require("data.classes")
local Patrol = require("mods.actors.patrol")
local Q = require("mods.scenario-kit.quest")
local retry = require("systems.field.scene_retry")(16)
local actors, Trainer, plateau = require("characters.actors"), require("systems.trainers.trainer"), require("zones.league.plateau")
local league = require("zones.league.league")

local members = {
    {
        id = "league-Lorelei", name = L("elite_four.lorelei"), sprite = 12559, class = classes.lorelei,
        intro = L("elite_four.ice_sings_just_before_it_breaks"),
        won = L("elite_four.you_found_the_thin_spot_brunos"),
        after = L("elite_four.a_frozen_lake_can_look_perfectly"),
        party = {{87,52,47,58,57,258,219},
            {91,51,75,191,182,258,291},
            {80,52,12,58,57,133,281},
            {124,54,12,8,3,142,213},
            {131,54,11,109,58,57,34,item=158}},
        rematch = {{87,64,47,58,57,324,104},
            {91,63,75,58,57,48,240},
            {221,63,12,59,89,38,157},
            {124,66,12,58,94,142,213},
            {131,66,11,58,57,94,87,item=149}},
    },
    {
        id = "league-Bruno", name = L("elite_four.bruno"), sprite = 12563, class = classes.bruno,
        intro = L("elite_four.feel_that_tremor_my_onix_is"),
        won = L("elite_four.i_gave_it_everything_you_held"),
        after = L("elite_four.rest_your_hands_a_steady_grip"),
        party = {{95,51,69,89,317,231,46},
            {107,53,51,327,183,317,68},
            {106,53,7,25,193,280,263},
            {95,54,69,38,89,231,328},
            {68,56,62,238,339,184,317,item=158}},
        rematch = {{208,65,69,89,231,242,317},
            {107,65,51,327,183,157,68},
            {106,65,7,25,193,89,157},
            {208,66,69,89,231,242,225},
            {68,68,62,238,89,280,157,item=156}},
    },
    {
        id = "league-Agatha", name = L("elite_four.agatha"), sprite = 12560, class = classes.agatha,
        intro = L("elite_four.oak_used_to_count_every_shadow"),
        won = L("elite_four.ha_you_kept_an_eye_on"),
        after = L("elite_four.if_you_see_oak_tell_him"),
        party = {{94,54,26,325,109,92,104},
            {42,54,39,109,305,314,44},
            {93,53,26,95,138,174,212},
            {24,56,22,188,103,231,44},
            {94,58,26,247,188,95,171,item=158}},
        rematch = {{94,66,26,247,94,109,95},
            {169,66,39,188,314,247,109},
            {200,65,26,247,94,85,213},
            {24,68,22,188,89,202,104},
            {94,70,26,247,94,85,188,item=150}},
    },
    {
        id = "league-Lance", name = L("elite_four.lance"), sprite = 12564, class = classes.lance,
        intro = L("elite_four.the_gate_has_shut_my_dragons"),
        won = L("elite_four.my_dragons_bow_to_you_youve"),
        after = L("elite_four.take_a_breath_before_you_go"),
        party = {{130,56,22,63,82,239,44},
            {148,54,61,63,219,82,200},
            {148,54,61,63,219,86,200},
            {142,58,69,63,246,17,184},
            {149,60,39,63,219,200,17,item=158}},
        rematch = {{130,68,22,63,349,89,86},
            {149,66,39,63,89,337,53},
            {230,66,33,63,349,57,58},
            {142,70,69,63,246,332,89},
            {149,72,39,63,200,85,58,item=156}},
    },
}

for stage, member in ipairs(members) do
    local zone, id = 755 + stage, member.id
    local map = Q.map(zone)
    local exitZ, centerZ = 20, stage == 2 and 11 or 10
    local eligible, cleared, advance = league.round(stage)
    local function closed() return not cleared() end
    local function gates()
        return World.block(6, 4, closed())
            and World.block(6, exitZ, true)
    end
    local function speak(line) Q.say(member.name .. ": " .. line) end
    local function open()
        if World.block(6, 4, false, retry) then return true end
        Q.say(L("elite_four.the_north_gate_is_stuck_press"))
        return false
    end
    local function challenge(actor)
        if not closed() then
            if open() then speak(member.after) end
            return
        end
        if not eligible() then return plateau.returnToHall() end
        local party = member.party
        if Q.data.seviiComplete and Q.data.leagueChampion then
            speak(L("elite_four.ive_been_training_in_the_sevii"))
            party = member.rematch
        else
            speak(member.intro)
        end
        if not Trainer.fight(map:npc(actor:Inspect().object), member.name, member.class, party, {onDefeat = plateau.defeat}) then return end
        if not advance() then return plateau.returnToHall() end
        if open() then speak(member.won) end
    end
    actors.place {zone = zone, id = id, sprite = member.sprite, x = 6, z = centerZ, dir = 1, talk = challenge}
    actors.onEnter(zone, gates)
    map:onInteract(6, 4, function()
        if closed() then Q.say(L("elite_four.the_north_gate_opens_only_after")) else open() end
    end)
    map:onStep(function(e)
        if league.idle() then return Q.run(id .. "-return", plateau.returnToHall) end
        if e.z == exitZ - 1 and e.x == 6 then
            Q.run(id .. "-lock", function()
                Q.say(L("elite_four.the_entrance_is_sealed_the_only"))
                Q.player:walkTo(e.x, exitZ - 2)
            end)
        end
    end)
    map:onEnter(function()
        Q.run(id .. "-entry", function()
            if not eligible() and closed() then
                return plateau.returnToHall()
            end
            local p = Q.player:position()
            if p.z >= exitZ - 1 then
                Q.player:walkTo(6, centerZ + 3)
                if stage == 4 and closed() then
                    Q.player:walkTo(6, centerZ + 1)
                    local actor = Patrol.GetNPC(id)
                    if actor then challenge(actor) end
                end
            end
        end)
    end)
end
