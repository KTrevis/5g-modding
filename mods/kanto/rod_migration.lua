-- Previously the anglers gave out Black's unused, discardable rods. Upgrade
-- only Kanto gifts. Reissue discarded gifts and retry a full Bag on load.
local Q, items = Mod.Quest(), require("items")
local function upgrade(received, old, new)
    if not received then return end
    local bag = Mod.Game.GetInventory()
    if not Q.player:hasItem(new) and not bag:Add(new, 1) then return end
    -- A failed removal is safe: the next load sees the copy and only retries
    -- the removal. Never remove the old rod until ownership is confirmed.
    if Q.player:hasItem(new) and Q.player:hasItem(old) then bag:Remove(old, 1) end
end

Q.onReady(function()
    upgrade(Q.data.gotOldRod, 445, items.oldRod)
    upgrade(Q.data.gotGoodRod, 446, items.goodRod)
end)
