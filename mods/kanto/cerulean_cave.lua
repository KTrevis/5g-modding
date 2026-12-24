local Q, actors = require("mods.scenario-kit.quest"), require("actors")
local P = require("mods.progression-kit.progression")
local unlocked = P.define("cerulean.cave", {P.flag(Q.data, "leagueChampion", "Enter the Hall of Fame"),
    {label="Connect Celio's Network Machine to Hoenn",test=function() return Q.data.seviiNetwork == 7 end}})

-- Cerulean City (17,12) in matrix 281, directly south of the entrance.
actors.place {
    zone = 458, id = "caveGuard", sprite = 72, x = 145, z = 76, dir = 1,
    when = function() return not unlocked() end,
    talk = function()
        if Q.data.leagueChampion then return Q.say("Champion, please help Celio complete his Network Machine on One Island before you enter.") end
        Q.say("We lost two lanterns and a whole coil of rope on our last patrol. Only a League Champion can enter Cerulean Cave.")
    end,
}

local groundItem = require("pickup")
local function pickup(index, zone, x, z, item, name, hidden)
    groundItem(zone, "caveItem" .. index, x, z, item, name, {
        hidden = hidden, full = "Your Bag is full. Make room and come back.",
    })
end

pickup(1, 763, 18, 25, 23, "a Full Restore")
pickup(2, 763, 50, 6, 41, "a Max Elixir")
pickup(3, 763, 24, 5, require("items").nugget, "a Nugget")
pickup(4, 764, 45, 16, 51, "a PP Up")
pickup(5, 764, 21, 22, 2, "an Ultra Ball")
pickup(6, 764, 30, 9, 23, "a Full Restore")
pickup(7, 765, 37, 16, 2, "an Ultra Ball")
pickup(8, 765, 44, 6, 29, "a Max Revive")
pickup(9, 763, 32, 17, 50, "a Rare Candy", true)
pickup(10, 765, 48, 9, 2, "an Ultra Ball", true)
