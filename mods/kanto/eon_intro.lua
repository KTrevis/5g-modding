local Q, actors = require("mods.scenario-kit.quest"), require("actors")
local M = require("mods.actors.patrol").Move
local config, items = require("eon_config"), require("items")
local release = require("sevii_roamer")
local lighting, kit = require("field_lighting"), require("mods.cutscene-kit.cutscene")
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
        Q.say("Steven: I'm Steven Stone, from Hoenn. Look over the harbor!")
        flyby()
        Q.say("Steven: That cry! It's Latias! She's roaming the routes of Kanto.")
        Q.say("Steven: Watch your Town Map. She's fast!")
        Q.say("Steven: The Enigma Stone lit up as she flew past! Here, take it.")
        if not player:receiveItem(config.stone) then
            return Q.say("Steven: Make some room in your Bag. I'll wait here.")
        end
        state.eonIntro = true
        release()
        Q.say("You received the Enigma Stone!")
        Q.reward(config.stone, "Enigma Stone", "Key Items", items.keyItemJingle)
        Q.say("Steven: Meet me just inside the front doors of the Pewter Museum.")
        local steps = {M.right(8), M.up(10)}
        if player:position().x == 131 then table.insert(steps, 1, M.down(1)) end
        actors.leave(actor, steps)
    end}
