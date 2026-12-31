-- Simulate the single native map bank. Isolated gym tests skip main.lua,
-- so publish their geography here instead of installing the Fly picker.
return function(fullCampaign)
    local badges
    Mod.ReadTable = Mod.ReadTable or function() end
    function Mod.Field.mapMarkers(id)
        assert(id == "kanto")
        local points = {}
        for line in io.lines("mods/kanto/kanto.txt") do
            local zone, x, y = line:match("^(%d+) (%d+) (%d+) ")
            points[#points+1] = {zone=tonumber(zone), x=tonumber(x), y=tonumber(y)}
        end
        return points
    end
    function Mod.Field.setMapRegions(entries)
        local entry = entries[1]
        badges = entry and entry.badges or 0
        if entry and entry.dex then
            assert(Mod.Game.SetPokedexRegions({entry.dex}))
            assert(entry.points[1].zone == 428 and entry.points[1].style == 0)
            assert(entry.points[2].zone == 429 and entry.points[2].style == 1)
        end
        return true
    end
    function Mod.Field.regionState(index)
        assert(index == 0)
        return badges
    end
    if not fullCampaign then
        local registry = require("mods.regions.registry")
        local Q = require("mods.scenario-kit.quest")
        Q.onReady(function()
            registry.SetRegions({{id="kanto", name="Kanto", zones=require("campaign.region").zones}})
        end)
    end
end
