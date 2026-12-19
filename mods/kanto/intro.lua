local Move = Mod.Game.Move
local BEDROOM, HOME = 431, 430
local MOM, TABLE_X, TABLE_Z = 0, 9, 6
local LANDING_Z = 3
local DOWN, RIGHT = 1, 3
local state = Mod.Session

local Scene = require("scene")

local function intro()
    Scene.message("Maman : Ah, te voilà ! Attends une seconde !")
    local mom = Scene.actor("mom", MOM)
    local pos = mom and mom:Inspect()
    if not pos then return end
    local steps = {}
    if pos.x == TABLE_X then steps[#steps + 1] = Move.right(1) end
    if pos.z > LANDING_Z then steps[#steps + 1] = Move.up(pos.z - LANDING_Z) end
    Scene.walk(mom, steps)
    mom:Face(RIGHT)
    mom:Stop()

    Scene.message("Maman : Le Professeur Chen a appelé.")
    Scene.message("Il t'attend au labo pour choisir ton premier Pokémon !")
    if Scene.ask("Tu sais où est son labo ?") == 0 then
        Scene.message("En sortant, va à droite, puis descends vers le sud du village.")
    end
    Scene.message("Maman : Vas-y ! Et reviens me présenter ton Pokémon !")
    state.momIntroCompleted = true

    mom = Scene.actor("mom", MOM)
    pos = mom and mom:Inspect()
    if not pos then return end
    steps = {}
    if pos.z < TABLE_Z then steps[#steps + 1] = Move.down(TABLE_Z - pos.z) end
    if pos.x > TABLE_X then steps[#steps + 1] = Move.left(pos.x - TABLE_X) end
    Scene.walk(mom, steps)
    mom:Face(DOWN)
    mom:Stop()
end

Mod.On("route.change", function(e)
    if e.prev_zone == BEDROOM and e.zone == HOME and not state.momIntroCompleted then
        Scene.run("intro", intro)
    end
end)
