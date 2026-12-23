-- Exercise the full-screen path, including exit and the native icon payload.
package.path = "mods/kanto/?.lua;" .. package.path
local G = {Zone = function() return 523 end, PlaySound = function(seq) assert(seq == 1351) end}
package.loaded["mods.scenario-kit.quest"] = {}
Mod = {Game=G}
local observe = require("lookout")
local size = 768 + 384*216
for view, id in pairs({sleep=143, pier=0, cave=50, fish=129, tower=16, bird=144,
                      island=86, road=0, swim=0, store=16, pallet=16}) do
    local frames, first, changed = 0, nil, false
    function G.PixelScreen(w,h,data)
        assert(w == 384 and h == 216)
        local extra = id == 0 and 0 or 12
        assert(#data == size+extra+96)
        if id > 0 then assert(string.unpack("<I2",data,size+3) == id) end
        assert(data:byte(size+extra+1) == 3 and data:byte(size+extra+49) == 4)
        first = first or data
        changed = changed or first ~= data
        frames = frames+1
        if frames <= 2 then return 1,-1 end
        if frames == 20 and view == "swim" then return 0,100 end
        return frames>=20 and frames<23 and (view=="sleep" and 1 or 2) or 0,-1
    end
    local scene = coroutine.create(function() observe(view, "A view") end)
    while coroutine.status(scene) ~= "dead" do
        assert(coroutine.resume(scene))
        assert(frames <= 23)
    end
    assert(changed and frames == (view=="swim" and 20 or 23))
end
