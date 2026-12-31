local L = require("campaign.kanto_text")
return require("mods.casino-kit.rules")(require("generated.slot_tiles"), {L("slot_rules.chikorita"), L("slot_rules.cyndaquil"), L("slot_rules.totodile")}, {
    complete = L("slots.complete"),
    retry = L("slots.retry"),
    replay = L("slots.replay"),
    freeReplay = L("slots.freeReplay"),
    bonus = function(...) return L("slots.bonus", ...) end,
    jackpot = function(...) return L("slots.jackpot", ...) end,
    won = function(...) return L("slots.won", ...) end,
})
