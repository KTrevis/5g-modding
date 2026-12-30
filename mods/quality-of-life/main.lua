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

-- Keep the original delivery marker for existing saves. Only a successful
-- removal by this option makes a delivered candy eligible for another grant.
local enabled = Mod.Settings.infiniteCandy
local G = Mod.Game
local function restore(fresh)
    local data = fresh and "" or Mod.Storage.Load()
    Mod.Session.candyState = data
    Mod.Session.pendingCandy = enabled and (data == "" or data == "removed")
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
