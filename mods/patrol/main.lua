local Move = Mod.Game.Move

-- Change la distance ou la pause, puis enregistre ce fichier.
local distance = 3
local pause = 30 -- en ticks de jeu

Mod.OnFrame(Mod.Game.Patrol({
    zone = 391,
    sprite = 4,
    x = 3,
    z = 7,
    -- Reste au sud de la patrouille d’Iris en zone 391.
    steps = Move.loop({
        Move.right(distance),
        Move.wait(pause),
        Move.left(distance),
        Move.wait(pause),
        Move.up(2),
        Move.down(2)
    }),
}))
