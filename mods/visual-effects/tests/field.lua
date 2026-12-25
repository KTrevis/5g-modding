local frame
Mod = {Game = {FieldOverlay = function(data, passive)
    assert(passive == true and #data == 24*12*2)
    frame = data
end}}
local effects = require("mods.visual-effects.field")
local spec = {count=24, dx=.19, dy=.09, color=0xfff594}
local draw = effects.particles(spec)
draw()
local first = frame
for _ = 1, 120 do
    draw()
    for i = 1, #frame, 12 do
        local x,y,w,h,color = string.unpack("<i2i2I2I2>I3B", frame, i)
        assert(x >= -7 and x < 390 and y >= -7 and y < 222)
        assert(w == h and w <= 4 and color == spec.color)
    end
end
assert(first ~= frame)
effects.particles(spec)()
assert(first == frame)
assert(not pcall(effects.particles, {count=129}))

local samples
Mod.ExportTable = function(name, values)
    assert(name == "door_travel")
    samples = values
end
effects.doors{openAt=1, closedAt=2.5, travel=1536}
for d=0,640 do
    assert(samples[d] == math.min(1536, (640-d)*4))
end
effects.doors{openAt=.5, closedAt=1.5, travel=1024, smooth=true}
assert(samples[0] == 1024 and samples[128] == 1024 and samples[192] == 864)
assert(samples[256] == 512 and samples[384] == 0 and samples[640] == 0 and samples[4096] == 0)
assert(not pcall(effects.doors, {openAt=1, closedAt=1, travel=256}))
assert(not pcall(effects.doors, {openAt=0, closedAt=17, travel=256}))

local ramp
Mod.Game.SetRadialLight = function(_, _, _, bytes) ramp = bytes end
effects.radialLight{radius=32, falloff=40, edge=0x203040}
assert(#ramp == 257)
for t=0,256 do
    assert(ramp:byte(t+1) == ((t*t*(768-2*t) >> 16)*205 // 256))
end
effects.radialLight{radius=32, falloff=40, edge=0x203040, opacity=160, smooth=false}
assert(ramp:byte(65) == 40 and ramp:byte(257) == 160)
Mod.Game.SetRadialLight = function(_, outer, _, bytes, x, y)
    if outer > 0 then assert(x == -22 and y == 7) end
    ramp = bytes
end
effects.radialLight{radius=3, falloff=12, edge=0x203040, opacity=162, glow=true, offsetX=-22, offsetY=7}
assert(#ramp == 257 and ramp:byte(1) == 162 and ramp:byte(129) == 81 and ramp:byte(257) == 0)
effects.radialLight()
assert(ramp == "")

local current
Mod.Game.SetWaterCurrent = function(...) current = {...} end
effects.current{x=0, z=1, width=3, height=2, dir=1}
assert(table.concat(current, ",") == "0,1,3,2,1,4,32,16")
effects.current{x=0, z=1, width=3, height=2, dir=1, period=2, sheetWidth=16, sheetHeight=64}
assert(table.concat(current, ",") == "0,1,3,2,1,2,16,64")
