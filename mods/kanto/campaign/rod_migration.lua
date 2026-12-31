-- Previously the anglers gave out Black's unused, discardable rods. Upgrade
-- only Kanto gifts. Reissue discarded gifts and retry a full Bag on load.
local Q, items = require("mods.scenario-kit.quest"), require("data.items")
local upgrade = require("mods.adventure.upgrade_gift")

Q.onReady(function()
    upgrade(Q.data.gotOldRod, nil, items.oldRod)
    upgrade(Q.data.gotGoodRod, nil, items.goodRod)
end)
