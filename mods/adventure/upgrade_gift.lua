-- Only for unique gifts with an ownership flag. A full Bag may delay the
-- upgrade. Call again on the next save load to retry.
local Q = require("mods.scenario-kit.quest")
local function upgradeGift(received, old, new)
    if not received then return end
    local bag = Mod.Game.GetInventory()
    if not Q.player:hasItem(new) and not bag:Add(new, 1) then return end
    -- A failed removal is safe: the next load sees the copy and only retries
    -- the removal. Never remove the old rod until ownership is confirmed.
    if old and Q.player:hasItem(new) and Q.player:hasItem(old) then bag:Remove(old, 1) end
end

return upgradeGift --[[@as UpgradeGift]]
