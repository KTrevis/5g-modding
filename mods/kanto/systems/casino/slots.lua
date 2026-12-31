local L = require("campaign.kanto_text")
local words = {
    funds = L("slots.funds"),
    offer = function(...) return L("slots.offer", ...) end,
    added = function(...) return L("slots.added", ...) end,
}
local wallet = require("systems.services.wallet")
local music = {game=2102, bonus=2103}
local sound = {bet=2094, cash=2095, spin=2096, stop=2097, slide=2098, open=2099, coin=2100, pay=2101,
    win=2105, miss=2106, replay=2107, bonus=2108, jackpot=2109, empty=2106}

return require("mods.casino-kit.slots") {
    zone = 584, price = 20, pack = 50, music = music, sound = sound,
    rules = require("systems.casino.slot_rules"), screen = require("systems.casino.slot_screen"),
    retry = require("systems.field.scene_retry")(60),
    wallet = wallet, words = words,
}
