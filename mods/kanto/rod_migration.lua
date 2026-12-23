-- Previously the anglers gave out Black's unused, discardable rods. Upgrade
-- only Kanto gifts. Reissue discarded gifts and retry a full Bag on load.
local Q, items = require("mods.scenario-kit.quest"), require("items")
local upgrade = require("mods.adventure.upgrade_gift")

Q.onReady(function()
    upgrade(Q.data.gotOldRod, 445, items.oldRod)
    upgrade(Q.data.gotGoodRod, 446, items.goodRod)
end)
