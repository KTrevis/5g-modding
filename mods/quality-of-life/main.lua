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

if not Mod.Settings.infiniteCandy then return end

-- Track delivery per save, even if the candy is later held or discarded.
local G = Mod.Game
local function restore(fresh)
    local data = fresh and "" or Mod.Storage.Load()
    Mod.Session.candyReceived = data == "677"
    Mod.Session.pendingCandy = data == ""
end
Mod.On("game.new", function() restore(true) end)
Mod.On("save.load", function() restore(false) end)
Mod.On("save.begin", function()
    if Mod.Session.candyReceived then assert(Mod.Storage.Store("677")) end
end)

Mod.OnFrame(function()
    if not Mod.Session.pendingCandy or not G.FieldReady() or not Mod.Field.playerIdle() then return end
    if not Mod.SceneLock(true) then return end
    Mod.SceneLock(false)
    local count = G.ItemCount(CANDY)
    if not count then return end
    if count == 0 then
        if G.ItemAdd(CANDY, 1) ~= 0 then return end
        G.ShowReward(CANDY, "Infinite Rare Candy", "Medicine")
    end
    Mod.Session.pendingCandy = false
    Mod.Session.candyReceived = true
end)
