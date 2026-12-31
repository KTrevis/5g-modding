local L = require("campaign.kanto_text")
return require("mods.casino-kit.screen")(require("systems.casino.slot_rules"), require("generated.slot_panel"),
    require("generated.slot_tiles"), require("generated.slot_painter"), {L("slot_screen.celadon"), L("slot_screen.ball_7_boost"), L("slot_screen.pika_marill_boost")}, {
    leave = L("slots.leave"),
    buy = L("slots.buy"),
    yes = L("slots.yes"),
    stop = L("slots.stop"),
    spin = L("slots.spin"),
    free = L("slots.free"),
    bet = L("slots.bet"),
    coins = L("slots.coins"),
    no = L("slots.no"),
    exit = L("slots.exit"),
    left = L("slots.left"),
    prize = L("slots.prize"),
    freePrize = L("slots.freePrize"),
    reel = function(...) return L("slots.reel", ...) end,
})
