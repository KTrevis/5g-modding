local L = require("campaign.kanto_text")
local Q = require("mods.scenario-kit.quest")

-- Present only after the gift and its one-time state have been committed.
return function(species, name, level)
    Q.reward({species = species}, name, L("partner_reward.lv_1", level), 1304)
end
