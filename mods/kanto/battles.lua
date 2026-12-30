local battle = require("mods.battle-kit.battle")
local text = battle.text

local appearance = {
    text("ghost.appeared", "A ghost appeared!"),
    text("ghost.reveal", "The Silph Scope reveals the ghost's identity!"),
}

return {
    masked = battle.profile {
        mask = battle.hidden, maskColor = 0x2005, originalBackdrop = true,
        markSeen = false, intro = appearance,
        status = {text("ghost.blocked", "The ghost blocks your way!")},
        commands = {
            {message = text("ghost.fight", "Too scared to move!")},
            {message = text("ghost.bag", "You cannot use items on a ghost!")},
            {message = text("ghost.party", "Your entire team is terrified!")},
            {escape = battle.player},
        },
    },
    revealed = battle.profile {
        mask = battle.reveal, maskColor = 0x2005, originalBackdrop = true,
        intro = appearance, frames = 75,
    },
    lesson = battle.profile {
        demo = true, trainer = true, instructor = 6, releaseFrame = 36, frames = 100, ball = 4,
        intro = {text("tutorial.watch", "Watch closely..."), text("tutorial.throw", "Go! Poké Ball!")},
    },
    safari = battle.menu {
        trainer = true, releaseFrame = 36, flightFrames = 26, throwFrames = 72,
        markSeen = true, stock = text("safari.stock", "Balls"), release = 1382,
        status = {
            text("safari.watching", "Watching carefully."), "",
            text("safari.eating", "Eating the bait."), text("safari.angry", "Angry!"),
        },
        commands = {
            {label = text("safari.ball", "SAFARI BALL"), cost = 1, ball = 5},
            {label = text("safari.bait", "BAIT"), icon = 155, impact = 1381,
             message = text("safari.throwBait", "You threw some bait!")},
            {label = text("safari.rock", "ROCK"), icon = 238, impact = 1380,
             message = text("safari.throwRock", "You threw a rock!")},
            {escape = battle.player},
        },
    },
}
