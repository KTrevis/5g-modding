local Game, Move = Mod.Game, Mod.Game.Move
local BEDROOM, HOME = 431, 430
local MOM, TABLE_X, TABLE_Z = 0, 9, 6
local LANDING_Z = 3
local DOWN, RIGHT = 1, 3
local state = Mod.Session
if state.done == nil then state.done = Mod.Storage.Load() == "done" end

local function reset()
    state.phase = nil
    state.ticket = nil
end

Mod.On("game.new", function()
    reset()
    state.done = false
end)

Mod.On("save.load", function()
    reset()
    state.done = Mod.Storage.Load() == "done"
end)

Mod.On("save.begin", function()
    Mod.Storage.Store(state.done and "done" or "")
end)

Mod.On("route.change", function(event)
    reset()
    if event.prev_zone ~= BEDROOM or event.zone ~= HOME or state.done then return end
    if Game.ShowMessage("Maman : Ah, te voilà !\nAttends une seconde !") then
        state.phase = "approach"
    end
end)

local function talk(mom)
    mom:Face(RIGHT)
    mom:Stop()
    state.phase = nil
    Game.ShowMessage("Maman : Le Professeur Chen\na appelé.")
    Game.ShowMessage("Il t'attend au labo pour choisir\nton premier Pokémon !")
    state.ticket = Game.Ask("Tu sais où est son labo ?", 1)
end

Mod.On("confirm.done", function(event)
    if event.ticket ~= state.ticket then return end
    state.ticket = nil
    if event.answer == 0 then
        Game.ShowMessage("En sortant, va à droite, puis\ndescends vers le sud du village.")
    end
    Game.ShowMessage("Maman : Vas-y ! Et reviens\nme présenter ton Pokémon !")
    state.done = true
    state.phase = "return"
end)

local function finish(mom)
    mom:Face(DOWN)
    mom:Stop()
    state.phase = nil
end

-- Resume from the actual tile after a reload or an interrupted walk.
local function walk(mom, pos)
    local steps = {}
    if state.phase == "approach" then
        if pos.x == TABLE_X then steps[#steps + 1] = Move.right(1) end
        if pos.z > LANDING_Z then steps[#steps + 1] = Move.up(pos.z - LANDING_Z) end
        mom:On("sequence.done", talk)
    else
        if pos.z < TABLE_Z then steps[#steps + 1] = Move.down(TABLE_Z - pos.z) end
        if pos.x > TABLE_X then steps[#steps + 1] = Move.left(pos.x - TABLE_X) end
        mom:On("sequence.done", finish)
    end
    if #steps > 0 then
        mom:Play(Move.sequence(steps))
    elseif state.phase == "approach" then
        talk(mom)
    else
        finish(mom)
    end
end

-- Do not allow saving while Mom is away from her starting tile.
Mod.On("menu.open", function()
    return state.phase ~= nil or state.ticket ~= nil
end)

Mod.OnFrame(function()
    if not state.phase and not state.ticket then return end
    if Game.Zone() ~= HOME then return end
    if state.ticket then
        -- Cover the gap before the message takes over. Native actors disappear
        -- from ListNPCs while the dialogue and its yes/no menu own the field.
        if #Game.ListNPCs() > 0 then Game.HoldDirections() end
        return
    end

    Game.HoldDirections()
    if Game.GetNPC("mom") then return end
    -- A message pauses native actors. Reclaim Mom after its window closes.
    local mom, reason = Game.ControlNPC("mom", MOM)
    if not mom then
        if reason ~= "busy" then reset() end
        return
    end
    local pos = mom:Inspect()
    if pos then walk(mom, pos) end
end)
