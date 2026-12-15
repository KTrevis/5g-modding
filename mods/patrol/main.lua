local Move = Mod.Game.Move

local distance = 3
local pause = 30 -- en ticks de jeu

Mod.OnFrame(Mod.Game.Patrol({
    zone = 391,
    sprite = 4,
    x = 3,
    z = 4,
    steps = Move.loop({
        Move.right(distance),
        Move.wait(pause),
        Move.left(distance),
        Move.wait(pause),
        Move.down(distance),
        Move.up(distance)
    }),
}))
