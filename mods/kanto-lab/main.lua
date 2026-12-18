local G, Move, state = Mod.Game, Mod.Game.Move, Mod.Session
local LAB, BLUE, TRAINER, CLASS = 433, 1, 1, 103
local UP, DOWN, RIGHT = 0, 1, 3
local starters = {
    { id = 1, name = "Bulbizarre", ability = 65, moves = {33, 45} },
    { id = 4, name = "Salamèche", ability = 66, moves = {10, 45} },
    { id = 7, name = "Carapuce", ability = 67, moves = {33, 39} },
}

local function load()
    local saved = Mod.Storage.Load()
    state.phase = nil
    state.done = saved == "done"
    state.choice = tonumber(saved)
end

if state.done == nil then load() end
Mod.On("save.load", load)
Mod.On("game.new", function()
    state.phase, state.choice, state.done = nil, nil, false
end)
Mod.On("save.begin", function()
    Mod.Storage.Store(state.done and "done" or tostring(state.choice or ""))
end)
Mod.On("menu.open", function() return state.phase ~= nil end)

local function full()
    state.phase = nil
    G.ShowMessage("Chen : Ton équipe est complète.\nLibère une place et reviens !")
end

Mod.On("route.change", function(e)
    if e.zone ~= LAB then state.phase = nil return end
    if state.done or state.choice or state.phase then return end
    if G.PartyCount() >= 6 then full() return end
    G.ShowMessage("Blue : Enfin ! Je croyais que\ntu allais dormir toute la journée !")
    G.ShowMessage("Chen : Venez tous les deux.\nJ'ai quelque chose pour vous.")
    state.phase = "walk"
end)

Mod.On("starter.choices", function(e)
    if state.phase ~= "case" then return end
    for i, mon in ipairs(starters) do e.species[i] = mon.id end
end)

local function rival()
    return starters[state.choice % 3 + 1]
end

local function give(choice)
    local mon = starters[choice]
    if not G.AddPartyMember(mon.id, 5) then full() return end
    G.HoldDirections()
    state.choice, state.phase = choice, "finish"
    G.ShowMessage(mon.name .. " rejoint ton équipe !")
    G.ShowMessage("Blue : Alors moi, je prends\n" .. rival().name .. " !")
    G.ShowMessage("Chen : Prenez soin d'eux.\nIls comptent sur vous !")
end

-- The entrance and exit share the same tiles. Only interrupt a southbound step.
Mod.On("player.step", function(e)
    if e.zone ~= LAB or state.done or not state.choice or state.phase then return end
    if e.z == 11 and e.x >= 6 and e.x <= 8 and e.dir == DOWN then
        state.phase = "challenge"
        G.ShowMessage("Blue : Hé, attends !")
    end
end)

local function challenge(blue)
    if blue then
        local player = G.GetPlayer().position
        blue:Face(player and player.x > 6 and RIGHT or DOWN)
        blue:Stop()
    end
    G.ShowMessage("Blue : Tu ne vas pas partir\nsans me défier, quand même ?")
    G.ShowMessage("Allez, " .. rival().name .. " !\nMontre-moi ce que tu sais faire !")
    state.phase = "duel"
end

Mod.On("battle.trainer_mon", function(e)
    if state.phase ~= "fight" or e.trainer_id ~= TRAINER then return end
    local mon = rival()
    e.species, e.level, e.ability = mon.id, 5, mon.ability
    e.move1, e.move2, e.move3, e.move4 = mon.moves[1], mon.moves[2], 0, 0
end)

Mod.On("battle.end", function(e)
    if state.phase ~= "fight" or e.trainer_id[1] ~= TRAINER then return end
    state.phase = e.outcome == G.OUTCOME_WIN and "win" or "loss"
end)

Mod.OnFrame(function()
    local phase = state.phase
    if not phase or phase == "fight" then return end
    if phase == "case" then
        local choice = G.TakeStarterChoice()
        if choice then give(choice) end
        return
    end
    if G.Zone() ~= LAB then return end
    G.HoldDirections()
    if phase == "walk" then
        local pos = G.GetPlayer().position
        if not pos then return end
        if pos.z > 5 then
            G.HoldDirections(pos.x == 6 and RIGHT or UP)
            return
        end
        G.ShowMessage("Chen : Dans cette mallette,\nil y a trois Pokémon.")
        G.ShowMessage("Blue : Vas-y, choisis en premier.\nJe sais déjà qui je vais prendre !")
        G.ShowMessage("Chen : Avec qui veux-tu\npartir à l'aventure ?")
        state.phase = "open"
    elseif phase == "open" then
        if G.OpenStarterCase() then state.phase = "case" end
    elseif phase == "challenge" then
        if G.GetNPC("blue") then return end
        local blue, reason = G.ControlNPC("blue", BLUE)
        if not blue then
            if reason ~= "busy" then challenge(nil) end
            return
        end
        local pos = blue:Inspect()
        local player = G.GetPlayer().position
        local target = player and player.x > 6 and 11 or 10
        if not pos or pos.z >= target then challenge(blue) return end
        blue:On("sequence.done", challenge)
        if not blue:Play(Move.sequence({Move.down(target - pos.z)})) then challenge(blue) end
    elseif phase == "duel" then
        if G.StartTrainerDuel(TRAINER, "Blue", CLASS) then state.phase = "fight" end
    elseif phase == "finish" then
        if G.FieldReady() then state.phase = nil end
    elseif (phase == "win" or phase == "loss") and G.HealParty() then
        state.done, state.phase = true, "finish"
        G.ShowMessage(phase == "win" and "Blue : Quoi ?! J'ai perdu ?!\nLa prochaine fois, tu verras !"
            or "Blue : Et voilà ! La prochaine\nfois, je veux un vrai défi !")
        G.ShowMessage("Chen : Beau combat ! J'ai soigné\nvos Pokémon. Bonne route !")
    end
end)
