local L = require("campaign.kanto_text")
local Q, actors = require("mods.scenario-kit.quest"), require("characters.actors")
local M = require("mods.actors.patrol").Move
local config, items = require("quests.eon_config"), require("data.items")
local release = require("zones.sevii.sevii_roamer")
local lighting, kit = require("systems.field.field_lighting"), require("mods.cutscene-kit.cutscene")
local state, player = Q.data, Q.player

local function flyby()
    local p = player:position()
    lighting.shot(p.x, p.z, 1, function(_, _, glow)
        kit.animate(42, function(t)
            if t == 21 then Mod.Game.PlayCry(380) end
            local opacity = math.floor(195 * math.sin(math.pi * t / 42))
            glow(0xff4254, 4, 20, opacity, (t - 21) * 7, 9 - 2 * t)
        end)
    end)
end

-- Stay clear of the Gym roof in the foreground next to the Fan Club.
actors.place {id="steven-vermilion", zone=545, x=130, z=278, dir=2, sprite=config.steven,
    when=function() return state.leagueChampion and not state.eonIntro end,
    talk=function(actor)
        Q.say(L("eon_intro.steven_im_steven_stone_from_hoenn"))
        flyby()
        Q.say(L("eon_intro.steven_that_cry_its_latias_shes"))
        Q.say(L("eon_intro.steven_watch_your_town_map_shes"))
        Q.say(L("eon_intro.steven_the_enigma_stone_lit_up"))
        if not player:receiveItem(config.stone) then
            return Q.say(L("eon_intro.steven_make_some_room_in_your"))
        end
        state.eonIntro = true
        release()
        Q.say(L("eon_intro.you_received_the_enigma_stone"))
        Q.reward(config.stone, L("eon_intro.enigma_stone"), L("eon_intro.key_items"), items.keyItemJingle)
        Q.say(L("eon_intro.steven_meet_me_just_inside_the"))
        local steps = {M.right(8), M.up(10)}
        if player:position().x == 131 then table.insert(steps, 1, M.down(1)) end
        actors.leave(actor, steps)
    end}
