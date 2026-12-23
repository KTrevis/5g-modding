local Q = require("mods.scenario-kit.quest")
local items = require("items")
local forest, route = Q.map(442), Q.map(440)

-- Route 2 starts at (32, 64) in the outdoor matrix.
route:onInteract(41, 153, function() Q.say("Route 2 — Viridian City to Pewter City") end)
route:onInteract(48, 92, function() Q.say("Diglett's Cave") end)

local function tip(x, z, text)
    forest:onInteract(x, z, function() Q.say(text) end)
end
tip(44, 71, "Trainer Tips — If you want to avoid battles, stay away from grassy areas!")
tip(33, 56, "For poison, use Antidote! Get it at Pokémon Marts!")
tip(48, 38, "Trainer Tips — Contact Prof. Oak via PC to get your Pokédex evaluated!")
tip(14, 41, "Trainer Tips — No stealing of Pokémon from other trainers! Catch only wild Pokémon!")
tip(36, 72, "Trainer Tips — Weaken Pokémon before attempting capture! When healthy, they may escape!")
tip(11, 24, "Leaving Viridian Forest — Pewter City ahead")

-- Kenon owns the two visitors and three Bug Catchers in kenon_npcs.lua.
local groundItem = require("pickup")
local function pickup(flag, x, z, item, name)
    groundItem(442, flag, x, z, item, name, {named = true, full = "There's no room for this item!"})
end
pickup("forestAntidote", 45, 33, 18, "an Antidote")
pickup("forestPotion", 26, 44, items.potion, "a Potion")
pickup("forestBall", 10, 53, 4, "a Poké Ball")
