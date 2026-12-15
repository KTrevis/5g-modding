-- F1 → Mod.Game.GetNPC("iris"):Inspect()
local Game, Move = Mod.Game, Mod.Game.Move
local LEFT, RIGHT = 2, 3

---@param iris EidosNPC
---@param leo EidosNPC
local function startPatrol(iris, leo)
    -- Leo waits until Iris reaches him before stepping aside.
    leo:Face(LEFT)
    leo:Play(Move.sequence({ Move.wait(90), Move.right(1) }))
    leo:Pause()

    iris:On("sequence.done", function(_, result)
        print("Iris", result)
        if result == "blocked" then leo:Resume() end
    end)

    leo:On("sequence.done", function(_, result)
        if result ~= "done" then return end
        print("Leo stepped aside. Iris is starting her patrol.")
        leo:Face(LEFT)
        iris:Play(Move.loop({
            Move.right(1), Move.wait(60), Move.run(LEFT, 2),
            Move.wait(60), Move.right(1), Move.wait(45),
        }))
    end)
    iris:Run(RIGHT, 3)
end

local function startGuideWalk()
    local guide = Game.ControlNPC("guide", 0)
    if not guide then return end
    guide:On("sequence.done", function(actor, result)
        print("Guide", result)
        actor:Stop()
    end)
    guide:Play(Move.sequence({ Move.right(1), Move.wait(45), Move.left(1) }))
end

---@param zone integer
---@return boolean ready Return false to retry on the next ready tick.
local function setupZone(zone)
    local iris = Game.SpawnNPC({ id = "iris", zone = zone, sprite = 4, x = 3, z = 4 })
    if not iris then return false end
    local leo = Game.SpawnNPC({ id = "leo", zone = zone, sprite = 1, x = 5, z = 4 })
    if not leo then
        iris:Stop()
        return false
    end

    startPatrol(iris, leo)
    startGuideWalk()
    return true
end

Game.OnZoneEnter(391, setupZone)
