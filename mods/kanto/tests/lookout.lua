-- Each gatehouse sends a camera target and native sprite identifiers.
package.path = "mods/kanto/?.lua;" .. package.path
local zone, fallback = 523, nil
local G = {Zone = function() return zone end, PlaySound = function(seq) assert(seq == 1351) end}
package.loaded["mods.scenario-kit.quest"] = {say=function(text) fallback=text end}
Mod = {Game=G}
local observe = require("zones.routes.lookout")
local size = 768 + 384*216
local views = {
    sleep={524,12566}, pier={524,63,63}, cave={521,50}, fish={524,63,129},
    tower={496,16}, bird={741,40,144}, island={741,86}, road={539,62,61},
    swim={740,40,41,40}, store={575,16}, pallet={428,16},
}
for view, spec in pairs(views) do
    local frames, first, changed, cries = 0, nil, false, 0
    function G.PlayCry(species) assert(species==144) cries=cries+1 end
    function G.PixelScreen(w,h,data)
        assert(w == 384 and h == 216)
        local extra = #spec*12
        assert(#data == size+extra+96)
        local kind,_,target,x,z,pan = string.unpack("<BBI2I2I2i2",data,size+1)
        assert(kind==5 and target==spec[1] and x>0 and z>0)
        if view=="bird" then assert(x==44 and z==432) end
        local mask = data:sub(769,size)
        assert(mask:byte(1)==1 and mask:byte(92*w+192)==0)
        first = first or mask
        assert(first==mask)
        changed = changed or pan~=0
        for i=2,#spec do
            local offset = size+12*(i-1)
            assert(string.unpack("<I2",data,offset+3)==spec[i])
            local layer=data:byte(offset+1)
            assert(layer<=1 or layer>=6 and layer<=9)
        end
        assert(data:byte(size+extra+1) == 3 and data:byte(size+extra+49) == 4)
        local ink = data:byte(size+extra+4)
        assert(data:byte(ink*3+1)>200)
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
    assert(cries == (view=="bird" and 1 or 0))
    assert(changed and frames == (view=="swim" and 20 or 23))
end

-- Map changes and unavailable renderers both return control.
local frames = 0
function G.PixelScreen() frames=frames+1 return 0,-1 end
local scene = coroutine.create(function() observe("island","Island") end)
assert(coroutine.resume(scene))
zone=716
assert(coroutine.resume(scene))
assert(coroutine.status(scene)=="dead" and frames==1)
function G.PixelScreen() return nil end
observe("island","Island")
assert(fallback=="Island")
