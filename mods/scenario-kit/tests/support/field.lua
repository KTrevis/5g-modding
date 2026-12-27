-- Install the field primitives used by the real module in standalone Lua tests.
return function(register, field, setBlocked)
    Mod.Field = field or {}
    Mod.Field.Register = register
    Mod.Field.setMapRoamers = Mod.Field.setMapRoamers or function(rows) return #rows == 0 end
    Mod.Manifest = {dependencies = {"actors", "scenario-kit", "battle-kit", "shop-kit"}}
    Mod.Game.control = Mod.Field.control
    package.loaded["mods.actors.patrol"] = Mod.Game
    Mod.Storage = Mod.Storage or {}
    Mod.Storage.SetBlocked = setBlocked
    for _, name in ipairs({"scene", "dialogue", "interactions", "combat", "quest"}) do
        package.loaded["mods.scenario-kit." .. name] = nil
    end
end
