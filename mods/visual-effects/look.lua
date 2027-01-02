-- The look of the field: sun, shadows, lamps, mist and camera (eidos/docs/look.md).
-- An ambience is a table of the settings below. It names only what it changes
-- from the ambience it extends, so a place takes a line or two.
local G = Mod.Game
local look = {}

-- Same names, order and sizes as LOOK_PARAMS in eidos/engine/g3d/look.h.
-- The defaults leave the picture as the game draws it.
local order = {
    {"sunDir", 3, {0, 1, 0}}, {"sunColor", 3, {0, 0, 0}}, {"shadow", 1, 0}, {"shadowSoft", 1, 2},
    {"skyColor", 3, {1, 1, 1}}, {"groundColor", 3, {1, 1, 1}}, {"tint", 1, 1}, {"relief", 1, 0},
    {"cookie", 1, 0}, {"cookieSize", 1, 200}, {"cookieSpeed", 1, .05}, {"cookieLeaves", 1, 0},
    {"lamps", 1, 0}, {"glow", 1, 0}, {"halo", 1, 0}, {"playerColor", 3, {0, 0, 0}}, {"playerRadius", 1, 0},
    {"fogColor", 3, {.5, .5, .5}}, {"fogDensity", 1, 0}, {"mist", 1, 0}, {"mistHeight", 1, 20},
    {"shafts", 1, 0}, {"rim", 1, 0}, {"bloom", 1, 0}, {"bloomThreshold", 1, 1}, {"focusBlur", 1, 0},
    {"focusNear", 1, 4}, {"focusFar", 1, 6}, {"occlusion", 1, 0}, {"exposure", 1, 1}, {"contrast", 1, 1},
    {"saturation", 1, 1}, {"gain", 3, {1, 1, 1}}, {"lift", 3, {0, 0, 0}}, {"vignette", 1, 0}, {"water", 1, 0},
    {"room", 4, {0, 0, 0, 0}}, {"ceiling", 1, 0}, {"beams", 1, 0}, {"beamAt", 1, 0}, {"beamStep", 1, 32},
}
local size = {}
for _, p in ipairs(order) do size[p[1]] = p[2] end
look.order = order

-- 0xRRGGBB, or {0xRRGGBB, strength}, or three numbers of linear light.
local function light(value)
    if type(value) == "table" and #value == 3 then return value end
    local hex, strength = value, 1
    if type(value) == "table" then hex, strength = value[1], value[2] end
    local out = {}
    for i = 0, 2 do out[i+1] = ((hex >> (16 - 8*i) & 255) / 255) ^ 2.2 * strength end
    return out
end
look.light_of = light

-- `sun={from=315, height=48}`: the compass bearing the light comes from (0 north,
-- 90 east) and its height above the horizon, in degrees.
local function direction(sun)
    local a, h = math.rad(sun.from), math.rad(sun.height)
    return {math.sin(a) * math.cos(h), math.sin(h), -math.cos(a) * math.cos(h)}
end

local ambiences = {}

---Name an ambience. `extends` starts from another one, already defined.
function look.define(name, spec)
    local out = {}
    if spec.extends then
        local from = assert(ambiences[spec.extends], "unknown ambience " .. tostring(spec.extends))
        for k, v in pairs(from) do out[k] = v end
    end
    for k, v in pairs(spec) do
        if k == "sun" then out.sunDir = direction(v)
        elseif k ~= "extends" then
            assert(size[k], "unknown look setting " .. tostring(k) .. " in " .. name)
            out[k] = size[k] == 3 and k ~= "sunDir" and light(v) or v
            assert(size[k] > 1 or type(v) == "number", k .. " expects a number in " .. name)
            assert(size[k] < 4 or type(v) == "table" and #v == 4, k .. " expects four numbers in " .. name)
        end
    end
    ambiences[name] = out
    return name
end

function look.pack(name)
    local spec, out = assert(ambiences[name], "unknown ambience " .. tostring(name)), {}
    for i, p in ipairs(order) do
        local v = spec[p[1]]
        if v == nil then v = p[3] end
        out[i] = p[2] == 1 and string.pack("<f", v) or string.pack("<" .. ("f"):rep(p[2]), table.unpack(v))
    end
    return table.concat(out)
end

-- Phases of the day, from the clock that lights the field.
local function phase(hour)
    if hour >= 5 and hour < 8 then return "dawn" end
    if hour >= 8 and hour < 17 then return "day" end
    if hour >= 17 and hour < 20 then return "dusk" end
    return "night"
end
-- What a place uses when it does not name the phase.
local fallback = {dawn="dusk", dusk="day", night="day", day="day"}

local places, areas, lamps, textures, own = {}, {}, {}, {}, {}

local function by_phase(spec)
    if type(spec) == "string" then spec = {day=spec} end
    for _, name in pairs(spec.hours or spec) do assert(ambiences[name], "unknown ambience " .. tostring(name)) end
    if spec.hours then
        for hour = 0, 23 do assert(ambiences[spec.hours[hour]], "no ambience at " .. hour .. ":00") end
        return spec
    end
    assert(spec.day, "an ambience for the day is required")
    return spec
end

---Give zones an ambience: a name for every hour, or names by phase
---(`dawn`, `day`, `dusk`, `night`), or `{hours=names}` with one for each hour 0..23.
function look.zones(zones, spec)
    spec = by_phase(spec)
    for _, zone in ipairs(zones) do places[zone] = spec end
end

---Give a part of a large map its own. `where(x, z)` says whether the tile
---the camera looks at is in it. The first area that answers yes wins.
function look.area(zone, where, spec)
    areas[zone] = areas[zone] or {}
    table.insert(areas[zone], {where=where, spec=by_phase(spec)})
end

---Stand a light in a zone. x, y and z are in tiles of the map matrix.
function look.lamp(zone, spec)
    local c = light(spec.color)
    lamps[zone] = lamps[zone] or {}
    table.insert(lamps[zone], string.pack("<ffffffff", spec.x*16, spec.y*16, spec.z*16,
        spec.radius*16, c[1], c[2], c[3], spec.halo or 1))
end

---Say that a texture glows, lights what is round it, or is water. `keys` are
---the names EIDOS_LOOK_DUMP gives. `pane` lets the sun through. With `ambience`, the rule holds only in
---that ambience, over the texture's usual one.
function look.texture(keys, spec, ambience)
    assert(ambience == nil or ambiences[ambience], "unknown ambience " .. tostring(ambience))
    local rules = textures
    if ambience then
        own[ambience] = own[ambience] or {}
        rules = own[ambience]
    end
    local from, emit = light(0), light(spec.emit or 0)
    if spec.from then
        for i = 0, 2 do from[i+1] = (spec.from >> (16 - 8*i) & 255) / 255 end
    end
    for _, key in ipairs(keys) do
        rules[#rules+1] = string.pack("<I4I4ffffffffff", key, (spec.water and 2 or 0) | (spec.pane and 8 or 0),
            from[1], from[2], from[3], spec.from and (spec.range or .25) or 0,
            emit[1], emit[2], emit[3], spec.keep or 0, (spec.radius or 0)*16, spec.halo or 0)
    end
end

local current, forced, zone_seen, sent_textures

-- The engine takes the first rule that names a texture.
local function send_textures(name)
    local rules = own[name] or textures
    if rules == sent_textures then return end
    sent_textures = rules
    G.SetLook(2, (rules == textures and "" or table.concat(rules)) .. table.concat(textures))
end

local function show(name, frames)
    if name == current then return end
    current = name
    send_textures(name)
    G.SetLook(0, name and look.pack(name) or "", frames or 0)
end

---Hold one ambience over the place's own, for a scene. Without a name, or on
---`look.release`, the place's comes back.
function look.hold(name, frames)
    assert(name == nil or ambiences[name], "unknown ambience " .. tostring(name))
    forced = name
    if name then show(name, frames or 60) end
end
function look.release(frames)
    if not forced then return end
    forced = nil
    show(look.at(zone_seen, G.ClockHour() or 12, G.GetCameraTarget()), frames or 60)
end

---The ambience of a zone at an hour, or nil. Without a place in it, its main one.
function look.at(zone, hour, at)
    local spec = places[zone]
    for _, area in ipairs(at and areas[zone] or {}) do
        if area.where(at.fineX, at.fineZ) then spec = area.spec break end
    end
    if not spec then return nil end
    if spec.hours then return spec.hours[hour] end
    local p = phase(hour)
    while not spec[p] do p = fallback[p] end
    return spec[p]
end

function look.current() return current end

-- Call once each frame (look.start). It looks again when the zone changes, and
-- otherwise once in a while: for the hour, or for an area to walk into.
local ticks, hour_seen = 0, nil
function look.tick()
    local zone = G.Zone()
    ticks = ticks + 1
    if zone == zone_seen and ticks % 20 ~= 0 then return end
    if not sent_textures then send_textures(current) end
    local entered = zone ~= zone_seen
    if entered then
        G.SetLook(1, table.concat(lamps[zone] or {}))
        zone_seen = zone
    end
    if forced then return end
    local hour = G.ClockHour() or 12
    -- The light turns slowly with the hour, and in a few steps between places.
    local turned = hour_seen and hour ~= hour_seen
    hour_seen = hour
    show(look.at(zone, hour, areas[zone] and G.GetCameraTarget()), not entered and turned and 900 or 60)
end

---Light the game. An Eidos without field looks keeps the original picture.
function look.start()
    if G.SetLook and Mod.OnFrame then Mod.OnFrame(look.tick) end
end

return look --[[@as LookEffects]]
