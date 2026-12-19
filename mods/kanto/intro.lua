local Q = Mod.Quest()
local mom = require("npcs").mom
local state = Q.data

local function intro()
    mom:say("Maman : Ah, te voilà ! Attends une seconde !")
    if not mom:walkTo(10, 6) or not mom:walkTo(10, 3) then return false end
    mom:face(3)

    mom:say("Maman : Le Professeur Chen a appelé.")
    Q.say("Il t'attend au labo pour choisir ton premier Pokémon !")
    if Q.ask("Tu sais où est son labo ?") == 0 then
        Q.say("En sortant, va à droite, puis descends vers le sud du village.")
    end
    mom:say("Maman : Vas-y ! Et reviens me présenter ton Pokémon !")
end

local function goHome()
    mom:walkTo(10, 6)
    mom:walkTo(9, 6)
    mom:face(1)
end

Q.define {
    id = "intro", title = "Un appel du professeur",
    description = "Retrouve Maman au rez-de-chaussée.",
    start = {zone = 430, from = 431, scene = intro, onStarted = goHome},
    objectives = {{id = "mom", kind = "scene", text = "Écouter Maman", npc = mom}},
    read = function() return state.momIntroCompleted and "REWARDED" or nil end,
    write = function() state.momIntroCompleted = true end,
}
