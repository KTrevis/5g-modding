package.path = "mods/kanto/?.lua;" .. package.path
local G = {}
Mod = {Game = G}
local fx = require("scene_fx")
for _, kind in ipairs({"wake", "restore"}) do
    local ticks, cries, reveals, overlay = 0, 0, 0
    G.FieldOverlay = function(data)
        assert(#data%12 == 0 and #data <= 512*12)
        overlay = data
    end
    G.PlayCry = function(species)
        assert(species == 143 and ticks == 39 and reveals == 1)
        cries = cries + 1
    end
    local co = coroutine.create(function()
        fx.play(kind, 143, nil, nil, function() reveals = reveals + 1 end)
    end)
    while coroutine.status(co) ~= "dead" do
        assert(coroutine.resume(co))
        if coroutine.status(co) == "suspended" then ticks = ticks + 1 end
    end
    assert(ticks == 84 and overlay == "" and cries == 1 and reveals == 1)
    G.FieldOverlay, G.PlayCry = nil, nil
    fx.play(kind, 143, nil, nil, function() reveals = reveals + 1 end)
    assert(reveals == 2)
end
