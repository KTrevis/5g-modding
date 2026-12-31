-- Install the field primitives used by the real module in standalone Lua tests.
return function(register, field, setBlocked)
    Mod.Field = field or {}
    Mod.Field.Register = register
    Mod.Field.setMapRoamers = Mod.Field.setMapRoamers or function(rows) return #rows == 0 end
    Mod.Manifest = {dependencies = {"actors", "scenario-kit", "battle-kit", "shop-kit"}}
    Mod.Game.control = Mod.Field.control
    -- Scenario fixtures identify a copied intro by its original personality seed.
    Mod.Game.CopyTrainer = Mod.Game.CopyTrainer or function(_, source, _, _, _, seed) return seed or source end
    package.loaded["mods.actors.patrol"] = Mod.Game
    Mod.Storage = Mod.Storage or {}
    Mod.Storage.SetBlocked = setBlocked
    for _, name in ipairs({"scene", "dialogue", "interactions", "combat", "quest", "services"}) do
        package.loaded["mods.scenario-kit." .. name] = nil
    end
    local services = require("mods.scenario-kit.services")
    services.patrol = require("mods.actors.patrol")
    services.combat = require("mods.battle-kit.orchestrate")
    services.shop = require("mods.shop-kit.shop")
end
