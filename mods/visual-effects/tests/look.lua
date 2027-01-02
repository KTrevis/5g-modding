local sent, zone, hour, at, callback = {}, 1, 12, {fineX=0, fineZ=0}, nil
Mod = {OnFrame = function(f) callback = f end, Game = {
    SetLook = function(part, data, frames) sent[#sent+1] = {part=part, data=data, frames=frames} return true end,
    Zone = function() return zone end,
    ClockHour = function() return hour end,
    GetCameraTarget = function() return at end,
}}
local look = require("mods.visual-effects.look")

local floats = 0
for _, p in ipairs(look.order) do floats = floats + p[2] end
look.define("plain", {})
look.define("day", {sun={from=0, height=45}, sunColor={0xff0000, 2}, bloom=.5, lift={.1, 0, .2}})
look.define("dusk", {extends="day", bloom=.75})
look.define("held", {extends="day", exposure=2})
assert(#look.pack("day") == floats*4)
local function value(name, key)
    local at = 1
    for _, p in ipairs(look.order) do
        if p[1] == key then return string.unpack(p[2] == 1 and "<f" or "<fff", look.pack(name), at) end
        at = at + p[2]*4
    end
end
local function near(a, b) return math.abs(a-b) < 1e-5 end
local x, y, z = value("day", "sunDir")
assert(near(x, 0) and near(y, math.sqrt(.5)) and near(z, -math.sqrt(.5)), "a bearing of 0 is the north, -z")
local r, g = value("day", "sunColor")
assert(near(r, 2) and g == 0)
assert(near(value("dusk", "bloom"), .75) and near(value("dusk", "sunColor"), 2) and near(value("day", "bloom"), .5))
assert(value("plain", "exposure") == 1 and value("plain", "bloom") == 0)
assert(not pcall(look.define, "bad", {sunColour=1}) and not pcall(look.define, "bad", {bloom="1"}))
assert(not pcall(look.define, "bad", {extends="none"}) and not pcall(look.zones, {1}, "none"))

look.zones({1, 2}, {day="day", dusk="dusk"})
look.area(2, function(_, v) return v >= 10 end, "plain")
look.lamp(2, {x=1, y=2, z=3, radius=4, color=0xffffff})
look.texture({0xFFFFFFFF, 1}, {emit={0xffffff, 2}, from=0xff0000, radius=2})
look.texture({1}, {emit={0x0000ff, 1}}, "dusk")
assert(not pcall(look.texture, {1}, {}, "none"))
local hours = {}
for h = 0, 23 do hours[h] = h < 12 and "day" or "dusk" end
look.zones({3}, {hours=hours})
assert(look.at(3, 11) == "day" and look.at(3, 12) == "dusk" and look.at(3, 0) == "day")
hours = {[0]="day"}
assert(not pcall(look.zones, {4}, {hours=hours}), "each hour has its ambience")
look.define("hall", {room={16, 0, 32, 48}, ceiling=64})
assert(look.pack("hall"):sub(-32) == string.pack("<ffffffff", 16, 0, 32, 48, 64, 0, 0, 32))
assert(not pcall(look.define, "bad", {room={1, 2, 3}}))
assert(look.at(1, 6) == "dusk" and look.at(1, 23) == "day" and look.at(9, 12) == nil)

look.start()
local function run(n) for _ = 1, n do callback() end end
local function last(part)
    for i = #sent, 1, -1 do if sent[i].part == part then return sent[i] end end
end
run(1)
assert(last(0).data == look.pack("day") and #last(2).data == 96 and last(1).data == "")
local calls = #sent
run(200)
assert(#sent == calls, "nothing is sent while nothing moves")
hour = 18
run(20)
assert(last(0).data == look.pack("dusk") and last(0).frames == 900)
assert(#last(2).data == 144 and string.unpack("<I4", last(2).data) == 1, "the ambience's own rule comes first")
zone, hour = 2, 12
run(1)
assert(last(0).data == look.pack("day") and last(0).frames == 60 and #last(1).data == 32)
assert(#last(2).data == 96, "the usual rules come back")
at.fineZ = 12
run(20)
assert(last(0).data == look.pack("plain"))
look.hold("held", 30)
assert(last(0).data == look.pack("held") and last(0).frames == 30)
run(40)
assert(look.current() == "held")
look.release(30)
assert(look.current() == "plain")
zone = 9
run(1)
assert(last(0).data == "" and look.current() == nil)
look.define("glass", {})
look.texture({7}, {pane=true, water=true}, "glass")
look.hold("glass", 1)
local _, kind = string.unpack("<I4I4", last(2).data)
assert(kind == 10, "glass and water are bits of one number")
look.release(1)
print("look: ok")
