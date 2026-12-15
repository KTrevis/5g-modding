-- F1 → Mod.Game.GetNPC("iris"):Inspect()
local Game, Move = Mod.Game, Mod.Game.Move
local gauche, droite = 2, 3

local function lancerPatrouille(iris, leo)
    -- Léo attend qu'Iris arrive devant lui pour lui céder le passage.
    leo:Face(gauche)
    leo:Play(Move.sequence({Move.wait(90), Move.right(1)}))
    leo:Pause()

    iris:On("sequence.done", function(_, result)
        print("Iris", result)
        if result == "blocked" then leo:Resume() end
    end)

    leo:On("sequence.done", function(_, result)
        if result ~= "done" then return end
        print("Léo a laissé le passage. Iris commence sa patrouille.")
        leo:Face(gauche)
        iris:Play(Move.loop({
            Move.right(1), Move.wait(60), Move.run(gauche, 2),
            Move.wait(60), Move.right(1), Move.wait(45),
        }))
    end)
    iris:Run(droite, 3)
end

local function animerGuide()
    local guide = Game.ControlNPC("guide", 0)
    if not guide then return end
    guide:On("sequence.done", function(actor, result)
        print("Guide", result)
        actor:Stop()
    end)
    guide:Play(Move.sequence({Move.right(1), Move.wait(45), Move.left(1)}))
end

Game.OnZoneEnter(391, function(zone)
    local iris = Game.SpawnNPC({id="iris", zone=zone, sprite=4, x=3, z=4})
    if not iris then return false end
    local leo = Game.SpawnNPC({id="leo", zone=zone, sprite=1, x=5, z=4})
    if not leo then
        iris:Stop()
        return false
    end

    lancerPatrouille(iris, leo)
    animerGuide()
    return true
end)
