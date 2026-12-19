local G, Move, state = Mod.Game, Mod.Game.Move, Mod.Session
local LAB, BLUE, TRAINER, CLASS = 433, 1, 1, 103
local UP, DOWN, LEFT, RIGHT = 0, 1, 2, 3
local CHEN, DESK_X, DESK_Z = 0, 7, 3
local starters = {
    { id = 1, name = "Bulbizarre", ability = 65, moves = {33, 45} },
    { id = 4, name = "Salamèche", ability = 66, moves = {10, 45} },
    { id = 7, name = "Carapuce", ability = 67, moves = {33, 39} },
}

local Scene = require("scene")
local outcome

local function rival()
    return starters[state.starterChoice1g % 3 + 1]
end

Mod.On("starter.choices", function(e)
    if state.activeScene ~= "starter" then return end
    for i, mon in ipairs(starters) do e.species[i] = mon.id end
end)

local function full()
    Scene.message("Chen : Ton équipe est complète. Libère une place et reviens !")
end

local function starter()
    if G.PartyCount() >= 6 then full() return end
    Scene.message("Blue : Enfin ! Je croyais que tu allais dormir toute la journée !")
    Scene.message("Chen : Venez tous les deux. J'ai quelque chose pour vous.")
    while true do
        local pos = G.GetPlayer().position
        if pos and pos.z <= 5 then break end
        Scene.wait(pos and (pos.x == 6 and RIGHT or UP))
    end
    Scene.message("Chen : Dans cette mallette, il y a trois Pokémon.")
    Scene.message("Blue : Vas-y, choisis en premier. Je sais déjà qui je vais prendre !")
    Scene.message("Chen : Avec qui veux-tu partir à l'aventure ?")
    while not G.OpenStarterCase() do Scene.wait() end
    local choice
    repeat
        coroutine.yield()
        choice = G.TakeStarterChoice()
    until choice
    Scene.ready()
    local mon = starters[choice]
    if not G.AddPartyMember(mon.id, 5) then full() return end
    state.starterChoice1g = choice
    Scene.message(mon.name .. " rejoint ton équipe !")
    Scene.message("Blue : Alors moi, je prends " .. rival().name .. " !")
    Scene.message("Chen : Maintenant que " .. mon.name .. " est avec toi, tu peux traverser les hautes herbes de la Route 1.")
    Scene.message("Chen : Pour votre première sortie ensemble, j'ai une mission pour vous. Un colis m'attend au Centre Pokémon de Jadielle.")
    Scene.message("Chen : Suis la Route 1 vers le nord. Demande le colis au vendeur du Centre et rapporte-le-moi au labo.")
    Scene.message("Blue : Moi aussi, je vais à Jadielle ! Je veux voir quels Pokémon vivent sur la Route 1.")
end

-- Native actors are recreated on every visit, including in-lab save loads.
local checkBlue = state.blueBattleCompleted
Mod.On("save.load", function() checkBlue = state.blueBattleCompleted end)
Mod.On("game.new", function() checkBlue = false end)
Mod.On("route.change", function(e)
    checkBlue = e.zone == LAB and state.blueBattleCompleted
    if e.zone == LAB and not state.blueBattleCompleted and not state.starterChoice1g then
        Scene.run("starter", starter)
    end
end)

Mod.On("battle.trainer_mon", function(e)
    if state.activeScene ~= "blue" or e.trainer_id ~= TRAINER then return end
    local mon = rival()
    e.species, e.level, e.ability = mon.id, 5, mon.ability
    e.move1, e.move2, e.move3, e.move4 = mon.moves[1], mon.moves[2], 0, 0
end)

Mod.On("battle.end", function(e)
    if state.activeScene ~= "blue" or e.trainer_id[1] ~= TRAINER then return end
    outcome = e.outcome
end)

local function leaveLab()
    -- The battle releases native actors. Read Blue's actual tile on return.
    local blue = Scene.actor("blue", BLUE)
    if not blue then return end
    local pos, player = blue:Inspect(), G.GetPlayer().position
    if not pos then
        blue:Stop()
        return
    end
    -- The exit spans x=6..8 at z=12. Sidestep the player on the left lane.
    local steps = {}
    if player and pos.x == player.x then steps[#steps + 1] = Move.right(1) end
    if pos.z < 12 then steps[#steps + 1] = Move.down(12 - pos.z) end
    Scene.walk(blue, steps)
    if not blue:Despawn() then blue:Stop() end
end

local function approachPlayer()
    local player = G.GetPlayer().position
    if not player then return end
    local chen = Scene.actor("chen", CHEN)
    if not chen then return end
    local pos = chen:Inspect()
    if pos then
        -- Blue occupies (6, 10) when the player is in the left lane.
        -- In that case Chen stands beside the player instead of behind them.
        local beside = player.x < DESK_X
        local targetZ = beside and player.z or player.z - 1
        local steps = {}
        if pos.z < targetZ then steps[#steps + 1] = Move.down(targetZ - pos.z) end
        if player.x > DESK_X then steps[#steps + 1] = Move.right(1) end
        Scene.walk(chen, steps)
        chen:Face(beside and LEFT or DOWN)
    end
    chen:Stop()
end

local function returnToDesk()
    local chen = Scene.actor("chen", CHEN)
    if not chen then return end
    local pos = chen:Inspect()
    if pos then
        local steps = {}
        if pos.x > DESK_X then steps[#steps + 1] = Move.left(pos.x - DESK_X) end
        if pos.z > DESK_Z then steps[#steps + 1] = Move.up(pos.z - DESK_Z) end
        Scene.walk(chen, steps)
        chen:Face(DOWN)
    end
    chen:Stop()
end

local function challenge()
    Scene.message("Blue : Hé, attends !")
    local blue = Scene.actor("blue", BLUE)
    if blue then
        local pos = blue:Inspect()
        local player = G.GetPlayer().position
        local target = player and player.x > 6 and 11 or 10
        if pos and pos.z < target then Scene.walk(blue, {Move.down(target - pos.z)}) end
        blue:Face(player and player.x > 6 and RIGHT or DOWN)
        blue:Stop()
    end
    Scene.message("Blue : Avant de partir, voyons un peu comment tu te débrouilles avec ton Pokémon !")
    Scene.message("Allez, " .. rival().name .. " ! Montre-moi ce que tu sais faire !")
    outcome = nil
    while not G.StartTrainerDuel(TRAINER, "Blue", CLASS) do Scene.wait() end
    while not outcome do coroutine.yield() end
    Scene.ready()
    Scene.message(outcome == G.OUTCOME_WIN and "Blue : Quoi ?! J'ai perdu ?! La prochaine fois, tu verras !"
        or "Blue : Et voilà ! La prochaine fois, je veux un vrai défi !")
    approachPlayer()
    Scene.message("Chen : Quel premier combat ! Laissez-moi soigner vos Pokémon avant de partir.")
    while not G.HealParty() do Scene.wait() end
    state.blueBattleCompleted = true
    Scene.message("Chen : Et voilà ! Vos Pokémon sont en pleine forme.")
    returnToDesk()
    Scene.message("Blue : Direction la Route 1 ! Le dernier à Jadielle a perdu !")
    leaveLab()
end

-- The entrance and exit share the same tiles. Only interrupt a southbound step.
Mod.On("player.step", function(e)
    if e.zone ~= LAB or state.blueBattleCompleted or not state.starterChoice1g then return end
    if e.z == 11 and e.x >= 6 and e.x <= 8 and e.dir == DOWN then
        Scene.run("blue", challenge)
    end
end)

return function()
    if not checkBlue or not G.FieldReady() then return end
    checkBlue = false
    if G.Zone() ~= LAB or state.activeScene == "blue" then return end
    local _, reason = G.DespawnNPC(BLUE)
    checkBlue = reason == "busy"
end
