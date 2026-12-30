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

-- Ambient layers follow the clock and stay in place while the camera moves.
local hour, camera, ticks = 12, {fineX=40, fineZ=30}, 0
local function rects()
    local list = {}
    for i = 1, #frame, 12 do list[#list+1] = {string.unpack("<i2i2I2I2>I3B", frame, i)} end
    return list
end
Mod.Game.FieldOverlay = function(data, passive) assert(passive == true) frame = data end
Mod.Game.ClockHour = function() return hour end
Mod.Game.GetCameraTarget = function() return camera end
Mod.Game.TicksMs = function() return ticks end
local layers = {
    {shape="mote", count=9, colors={0x112233}, time="day", sway=0},
    {shape="firefly", count=6, colors={0x445566}, time="night"},
    {shape="petal", count=3, colors={0x778899, 0x99aabb}, dx=.3, dy=.2},
    {shape="leaf", count=3, colors={0x336633}, dx=.3, dy=.2},
}
local function has(color)
    for _, r in ipairs(rects()) do if r[5] == color then return true end end
    return false
end
local function run(update, n) for _ = 1, n do ticks = ticks + 16 update() end end
local update = effects.ambient(layers)
run(update, 1)
local faint = frame
run(update, 59)
assert(has(0x112233) and not has(0x445566) and frame ~= faint)
for _, r in ipairs(rects()) do
    assert(r[1] >= -22 and r[1] < 408 and r[2] >= -22 and r[2] < 240 and r[3] <= 7 and r[4] <= 7)
end
hour = 21
run(update, 120)
assert(has(0x445566) and not has(0x112233))
-- After a dialogue the layer comes back faint, then eases in.
local function peak() local a = 0 for _, r in ipairs(rects()) do a = math.max(a, r[6]) end return a end
run(update, 60)
local full = peak()
ticks = ticks + 5000
run(update, 1)
assert(peak() < full / 10)
-- Walking east shifts a still particle west by its own depth.
hour = 12
local function mote(x)
    camera = {fineX=x, fineZ=30}
    local still = effects.ambient{{shape="mote", count=1, colors={0x112233}, sway=0}}
    run(still, 40)
    return rects()[1][1]
end
local shift = (mote(40) - mote(41)) % 420
assert(shift >= 17 and shift <= 25)
-- Every shape stays within the overlay and draws in its own color.
for _, shape in ipairs{"petal", "leaf", "firefly", "mote", "snow", "ember", "sand", "mist"} do
    run(effects.ambient{{shape=shape, count=40, colors={0x102030}, dx=.5, dy=.2}}, 90)
    assert(has(0x102030) and #frame <= 512*12, shape)
end
-- A layer bound to a place fades at its border, but starts whole on arrival.
camera = {fineX=5, fineZ=30}
local local_layer = effects.ambient{{shape="sand", count=20, colors={0x102030}, where=function(x) return x < 10 end}}
run(local_layer, 60)
local whole = peak()
camera = {fineX=12, fineZ=30}
run(local_layer, 30)
assert(peak() > 0 and peak() < whole)
run(local_layer, 90)
assert(#frame == 0)
assert(not pcall(effects.ambient, {{shape="star", count=1, colors={0}}}))
assert(not pcall(effects.ambient, {{shape="leaf", count=129, colors={0}}}))
