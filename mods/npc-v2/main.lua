-- F1 → Mod.Game.GetNPC("iris"):Inspect()
local Game, Move = Mod.Game, Mod.Game.Move
local droite = 3
local started = false

Mod.OnFrame(function()
    if Game.Zone() ~= 391 then started = false; return end
    if started or #Game.ListNPCs() == 0 then return end

    local iris = Game.SpawnNPC({id="iris", zone=391, sprite=4, x=3, z=4})
    if not iris then return end
    local leo = Game.SpawnNPC({id="leo", zone=391, sprite=1, x=5, z=4})
    if not leo then iris:Stop(); return end
    started = true

    -- Léo attend qu'Iris arrive devant lui pour lui céder le passage.
    leo:Face(2)
    leo:Play(Move.sequence({Move.wait(90), Move.right(1)}))
    leo:Pause()
    iris:On("sequence.done", function(_, result)
        print("Iris", result)
        if result == "blocked" then leo:Resume() end
    end)
    leo:On("sequence.done", function(_, result)
        if result ~= "done" then return end
        print("Léo a laissé le passage. Iris commence sa patrouille.")
        leo:Face(2)
        iris:Play(Move.loop({
            Move.right(1), Move.wait(60), Move.run(2, 2),
            Move.wait(60), Move.right(1), Move.wait(45),
        }))
    end)
    iris:Run(droite, 3)

    -- Le guide natif fait un aller-retour, puis le jeu reprend la main.
    local guide = Game.ControlNPC("guide", 0)
    if guide then
        guide:On("sequence.done", function(actor, result)
            print("Guide", result)
            actor:Stop()
        end)
        guide:Play(Move.sequence({Move.right(1), Move.wait(45), Move.left(1)}))
    end
end)
