local L = require("campaign.kanto_text")
-- Professor Oak's challenge, once the eight Gym Leaders of the VS Seeker are
-- beaten. The first win adds a gold star to the Champion's diploma. He can be
-- fought again with the same team.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Trainer, team = require("systems.trainers.trainer"), require("quests.oak_team")
local classes, certificate = require("data.classes"), require("zones.celadon.certificate")
local items = require("data.items")
local s = Q.data
local Oak = {}

local LEADERS = 0xff
local CALL = 1327 -- SEQ_ME_CALL, the Xtransceiver of Black.

-- True until the first win, once every Leader is beaten.
function Oak.waiting() return s.vsBeaten == LEADERS and not s.oakBeaten end

function Oak.invite()
    Q.reward(items.vsSeeker, L("oak_challenge.incoming_call"), L("oak_challenge.prof_oak"), CALL)
    Q.say(L("oak_challenge.oak_all_eight_gym_leaders_at"))
end

local function diploma(stamp)
    local name = G.GetPlayer().name
    if not name or name == "" then name = L("oak_challenge.trainer") end
    return G.PixelScreen and certificate.show({title = L("oak_challenge.kanto_champion_diploma"), name = name,
        lines = {L("oak_challenge.for_beating_the_8_gym_leaders"), L("oak_challenge.and_professor_oak")}, signature = L("oak_challenge.prof_oak")}, true, stamp)
end

local function battle(oak)
    while not team(s.starterChoice1g) do
        s.starterChoice1g = Q.choose(L("oak_challenge.oak_remind_me_which_pok_mon"),
            {L("oak_challenge.bulbasaur"), L("oak_challenge.charmander"), L("oak_challenge.squirtle")})
    end
    Q.say(L("oak_challenge.oak_i_was_a_serious_trainer"))
    local won = Trainer.fight(oak, L("oak_challenge.oak"), classes.oak, team(s.starterChoice1g), {
        id = "vs-oak", ai = 7, moneyRate = 25, defeat = L("oak_challenge.oak_ah_so_this_is_what"),
        onDefeat = function()
            Q.player:heal()
            Q.say(L("oak_challenge.oak_ive_still_got_it_your"))
        end,
    })
    if not won then return end
    if s.oakBeaten then
        return Q.say(L("oak_challenge.oak_you_win_again_i_never"))
    end
    s.oakBeaten = true
    Q.say(L("oak_challenge.oak_the_day_you_picked_your"))
    Q.say(L("oak_challenge.oak_you_deserve_more_than_words"))
    if diploma(true) then
        Q.say(L("oak_challenge.oak_that_star_is_the_only"))
    else
        Q.say(L("oak_challenge.you_received_the_kanto_champion_diploma"))
    end
end

-- Returns true when the visit was about the challenge.
function Oak.talk(oak)
    if s.vsBeaten ~= LEADERS then return false end
    if not s.oakBeaten then
        if Q.ask(L("oak_challenge.oak_you_beat_all_eight_gym")) ~= 1 then
            Q.say(L("oak_challenge.oak_take_your_time_ill_keep"))
            return false
        end
        battle(oak)
        return true
    end
    local choice = Q.choose(L("oak_challenge.oak_good_to_see_you_what"), {L("oak_challenge.battle"), L("oak_challenge.diploma"), L("oak_challenge.records")})
    if choice == 1 then battle(oak) return true end
    if choice == 2 then
        if not diploma() then Q.say(L("oak_challenge.your_kanto_champion_diploma_bears_prof")) end
        return true
    end
    return choice ~= 3
end

return Oak
