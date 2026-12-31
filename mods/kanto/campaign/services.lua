local services = require("mods.scenario-kit.services")
services.patrol = require("mods.actors.patrol")
services.combat = require("mods.battle-kit.orchestrate")
services.shop = require("mods.shop-kit.shop")
if Mod.HasLibrary and Mod.HasLibrary("campaign-debugger") then
    services.inspector = require("mods.campaign-debugger.inspector")
    services.exploration = require("mods.campaign-debugger.exploration")
end
