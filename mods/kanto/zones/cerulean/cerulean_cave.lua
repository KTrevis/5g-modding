local L = require("campaign.kanto_text")
local Q, actors = require("mods.scenario-kit.quest"), require("characters.actors")
local P = require("mods.progression-kit.progression")
local unlocked = P.define("cerulean.cave", {P.flag(Q.data, "leagueChampion", L("cerulean_cave.enter_the_hall_of_fame")),
    {label=L("cerulean_cave.connect_celios_network_machine_to_hoenn"),test=function() return Q.data.seviiNetwork == 7 end}})

-- Cerulean City (17,12) in matrix 281, directly south of the entrance.
actors.place {
    zone = 458, id = "caveGuard", sprite = 72, x = 145, z = 76, dir = 1,
    when = function() return not unlocked() end,
    talk = function()
        if Q.data.leagueChampion then return Q.say(L("cerulean_cave.champion_please_help_celio_complete_his")) end
        Q.say(L("cerulean_cave.we_lost_two_lanterns_and_a"))
    end,
}

local groundItem = require("systems.field.pickup")
local function pickup(index, zone, x, z, item, name, hidden)
    groundItem(zone, "caveItem" .. index, x, z, item, name, {
        hidden = hidden, full = L("cerulean_cave.your_bag_is_full_make_room"),
    })
end

pickup(1, 763, 18, 25, 23, L("cerulean_cave.a_full_restore"))
pickup(2, 763, 50, 6, 41, L("cerulean_cave.a_max_elixir"))
pickup(3, 763, 24, 5, require("data.items").nugget, L("cerulean_cave.a_nugget"))
pickup(4, 764, 45, 16, 51, L("cerulean_cave.a_pp_up"))
pickup(5, 764, 21, 22, 2, L("cerulean_cave.an_ultra_ball"))
pickup(6, 764, 30, 9, 23, L("cerulean_cave.a_full_restore"))
pickup(7, 765, 37, 16, 2, L("cerulean_cave.an_ultra_ball"))
pickup(8, 765, 44, 6, 29, L("cerulean_cave.a_max_revive"))
pickup(9, 763, 32, 17, 50, L("cerulean_cave.a_rare_candy"), true)
pickup(10, 765, 48, 9, 2, L("cerulean_cave.an_ultra_ball"), true)
