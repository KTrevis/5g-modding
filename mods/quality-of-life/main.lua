local DITTO, CANDY = 132, 677

if Mod.Settings.masuda ~= false then
    Mod.On("egg.shiny.roll", function(event)
        for _, parent in ipairs(event.parents) do
            if parent.species == DITTO and parent.otId ~= event.playerId then
                event.extraRolls = math.max(event.extraRolls, 5)
                return
            end
        end
    end)
end

if Mod.Settings.partyExp ~= false then
    Mod.On("battle.exp", function(event)
        event.share = math.max(event.share, 50)
    end)
end

-- Older saves keep the delivery marker even after a sale. Reconcile it
-- with the bag and all possible holders once per load.
local enabled = Mod.Settings.infiniteCandy
local G = Mod.Game
local function restore(fresh)
    local data = fresh and "" or Mod.Storage.Load()
    Mod.Session.candyState = data
    Mod.Session.pendingCandy = enabled and (data == "" or data == "removed" or data == "677")
        or (not enabled and data == "677")
end
Mod.On("game.new", function() restore(true) end)
Mod.On("save.load", function() restore(false) end)
Mod.On("save.begin", function()
    local state = Mod.Session.candyState
    if state == "677" or state == "removed" then assert(Mod.Storage.Store(state)) end
end)

Mod.OnFrame(function()
    if not Mod.Session.pendingCandy or not G.FieldReady() or not Mod.Field.playerIdle() then return end
    local bag = G.GetInventory()
    local count = bag:Count(CANDY)
    -- A held or stored candy may return to the bag later.
    if not count or (not enabled and count == 0) then return end
    if enabled and count == 0 then
        -- Older engines cannot rule out a holder. Never guess.
        if not bag.IsHeld then return end
        local held = bag:IsHeld(CANDY)
        if held == nil then return end
        if held then
            Mod.Session.candyState = "677"
            Mod.Session.pendingCandy = false
            return
        end
    end
    if not Mod.SceneLock(true) then return end
    Mod.SceneLock(false)
    if enabled then
        if count == 0 then
            if not bag:Add(CANDY, 1) then return end
            G.ShowReward(CANDY, "Infinite Rare Candy", "Medicine")
        end
        Mod.Session.candyState = "677"
    else
        if not bag:Remove(CANDY, 1) then return end
        Mod.Session.candyState = "removed"
    end
    Mod.Session.pendingCandy = false
end)
