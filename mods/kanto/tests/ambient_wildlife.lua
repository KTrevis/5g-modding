-- Exercise the registered sites, including both ends of Route 2.
package.path = "mods/kanto/?.lua;"..package.path
local maps, live, p, zone, calls, full = {}, {}, {}, nil, {}, false
local rolls, outcomes
math.random = function(n)
    assert(n == 2)
    rolls = rolls + 1
    return outcomes[rolls] or 1
end
local function map(id)
    if not maps[id] then
        local m = {entries={}, idles={}}
        function m:onEnter(f) table.insert(self.entries, f) end
        function m:onIdle(f) table.insert(self.idles, f) end
        maps[id] = m
    end
    return maps[id]
end
package.loaded["mods.scenario-kit.quest"] = {
    map=map, player={position=function() return p end},
}
Mod = {Game={PoseDecoration=function() end, PlayCry=function(id) calls[#calls+1] = id end}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(s)
        assert(s.zone == zone and s.decoration and not live[s.id])
        if full then return nil, "full" end
        local actor = {spec=s}
        function actor:Pose(dir, dx, dy, dz, animate)
            assert(dir >= 0 and dir < 4)
            assert(math.type(dx) == "integer" and math.type(dy) == "integer" and math.type(dz) == "integer")
            if s.sprite == 0x3703 then
                assert(dir == ((self.frames or 0) < 8 and 0 or 1))
                self.frames = (self.frames or 0) + 1
                self.height = dy
                assert(dy > 0)
            elseif s.sprite == 4115 then
                if animate then assert(not live["rattata-alert"]) end
                if not animate and dy > 0 then self.startled = true end
                if animate and dx*dx+dz*dz > 512*512 and dy < -100 then self.hidden = true end
            end
        end
        function actor:Despawn()
            if s.sprite == 0x3703 then assert(self.frames == (s.id == "rattata-alert" and 20 or 18)) end
            if s.sprite == 4115 then assert(self.startled and self.hidden) end
            live[s.id] = nil
        end
        live[s.id] = actor
        return actor
    end,
}
require("systems.wildlife.ambient_wildlife")

local function enter(id, ...)
    rolls, outcomes = 0, {...}
    zone, calls, live = id, {}, {}
    for _, f in ipairs(maps[id].entries) do f() end
end
local function idle(x, z)
    p.x, p.z = x, z
    for _, f in ipairs(maps[zone].idles) do f() end
end
local function check(id, x, z, species)
    enter(id)
    idle(0, 0)
    assert(not next(live) and #calls == 0)
    for _ = 1, 120 do idle(x, z) end
    assert(#calls == 1 and calls[1] == species and not next(live))
    full = true
    enter(id)
    for _ = 1, 120 do idle(x, z) end
    assert(not next(live) and #calls == 0)
    full = false
end

check(440,44,87,19)
check(451,106,45,19)
check(518,138,177,19)
check(521,192,275,19)
check(748,29,183,19)
check(440,38,146,16)
check(471,169,112,16)
check(495,202,183,16)
check(533,154,373,16)
check(434,40,180,129)
check(458,145,77,129)
check(515,140,242,129)
check(575,97,200,129)
check(620,85,361,129)

enter(440)
idle(44,90)
assert(live["shy-rattata"] and #calls == 0)
idle(44,87)
assert(live["rattata-alert"].height > 0)
for _ = 1, 90 do idle(44,87) end
for _ = 1, 90 do idle(38,146) end
assert(#calls == 2 and calls[1] == 19 and calls[2] == 16 and not next(live))
-- Two independent rolls on Route 2. A missed encounter stays absent until re-entry.
for _, first in ipairs({1, 2}) do
    enter(440, first, 3-first)
    for _ = 1, 120 do idle(44,87) end
    for _ = 1, 120 do idle(38,146) end
    assert(rolls == 2 and #calls == 1 and calls[1] == (first == 1 and 16 or 19))
end

require("systems.wildlife.ambient_tentacool")
require("systems.wildlife.ambient_meowth")
require("zones.forest.forest_butterfree")
require("zones.lavender.lavender_gastly")
require("zones.fuchsia.safari_tauros")
require("zones.vermilion.vermilion_krabby")
require("zones.routes.burrow")
local sites = 0
for id, m in pairs(maps) do
    enter(id, 2, 2)
    for _ = 1, 120 do idle(0,0) end
    assert(rolls == #m.idles and not next(live) and #calls == 0)
    sites = sites + rolls
end
assert(sites == 28)
print("Wildlife sites, proximity, hiding, cleanup and actor limits OK")
