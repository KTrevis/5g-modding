-- Run from the repository root with lua mods/regions/tests/region_badges.lua.
-- Exercise the real quest and game libraries against a disposable native bank.
local hooks, frame, saved = {}, nil, ""
local first = {id="first", name="First", zones={100}, badges="one", badgeNames={"Stone"}}
local second = {id="second", name="Second", zones={200}, badges="two", badgeNames={"Ice"}}
local regions = {first}
local zone, banks, refuse, presentations = 100, {}, false, 0
local sdk = {}
for line in io.lines("eidos/sdk/region_limits.h") do
    local name, limit = line:match("#define BW_(REGION_%u+) (%d+)")
    if name then sdk[name] = tonumber(limit) end
end
local catalogs, visitIndex, visitFlags, reject
function sdk.MapMarkers() return {} end
function sdk.SetMapRegions(bytes, length)
    if reject then return 0 end
    catalogs = bytes:sub(#bytes-length+1)
    bytes = bytes:sub(1, #bytes-length)
    banks = {}
    if #bytes > 0 then
        local stride = #bytes // #regions
        local mask = string.packsize("<c24c24I2I2I2") + sdk.REGION_TOWNS*8 + 1
        for i = 1, #regions do
            banks[i] = string.unpack("<I2", bytes, mask + (i-1)*stride)
        end
    end
    return 1
end
function sdk.RegionState(i, flags)
    if flags then visitIndex, visitFlags = i, flags end
    return banks[i+1]
end
function sdk.FieldReady() return 1 end
function sdk.HoldDpad() end
local function active()
    for i, r in ipairs(regions) do
        if r.zones[1] == zone then return i end
    end
end
local game, _, field = assert(loadfile("eidos/sdk/lua/objects.lua"))({
    Zone = function() return zone end,
    BadgeHas = function(slot) return (banks[active()] >> slot) & 1 end,
    BadgeSet = function(slot)
        local i = assert(active())
        if not refuse then banks[i] = banks[i] | (1 << slot) end
    end,
    ShowReward = function(sprite, title, caption)
        assert(sprite.badge == 0 and title == "Stone Badge" and caption == "First")
        presentations = presentations + 1
        return true
    end,
}, sdk, {})
Mod = {
    ReadTable = function() end, Game = game, Session = {}, DeferReload = function() end,
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Storage = {
        Load = function() return saved end,
        Store = function(s) saved = s return true end,
    },
}
local function emit(event)
    for _, fn in ipairs(hooks[event]) do fn() end
end
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, _, update) frame = update end, field)
local Q = require("mods.scenario-kit.quest")
local data = Q.state{fields={one="number", two="number"}}
local registry = require("mods.regions.registry")
for _, invalid in ipairs({
    {{id='a', name='A', native=true}, {id='b', name='B', native=true}},
    {{id='unova', name='A', zones={1}, towns={{zone=1}}}},
    {{id='a', name='A', native=true, zones={1}, towns={{zone=2}}}},
    {{id='a', name='A', zones={1}}, {id='b', name='B', zones={1}}},
}) do
    assert(not pcall(registry.SetRegions, invalid))
end
local function publish() assert(registry.SetRegions(regions, data)) end
Q.onReady(publish)
frame()

-- A failed grant can be retried, a successful one is presented exactly once.
local function award(granted, received)
    assert(Q.run("grant", function()
        local ok, new = registry.receiveBadge(first, 0)
        assert(ok == granted and new == received)
    end))
    frame()
    frame()
    assert(not Q.active())
end
refuse = true
award(false, false)
assert(presentations == 0)
refuse = false
award(true, true)
award(true, false)
assert(presentations == 1 and data.one == 1)

-- Engine-only change, then unlock another region and reorder the same table.
-- No manual synchronization is allowed between the award and publication.
game.BadgeSet(2)
table.insert(regions, 1, second)
publish()
assert(banks[2] == 5 and banks[1] == 0 and data.one == 5)
zone = 200
award(false, false)
game.BadgeSet(7)
table.remove(regions, 1)
publish()
assert(data.two == 128 and banks[1] == 5)
regions[2] = second
publish()
assert(banks[1] == 5 and banks[2] == 128)
emit("save.begin")
local snapshot = saved

-- Both a new game and loading a save reuse Mod.Session. An outstanding bank
-- must never be copied over the next save, even before its first idle frame.
game.BadgeSet(3)
emit("game.new")
assert(#banks == 0 and not registry.GetRegion())
frame()
assert(banks[1] == 0 and banks[2] == 0)
game.BadgeSet(4)
saved = snapshot
emit("save.load")
assert(#banks == 0 and data.one == 5 and data.two == 128)
emit("save.begin")
frame()
assert(banks[1] == 5 and banks[2] == 128)
-- Edits to the caller's tables must not change the snapshot in the engine.
first.dex, second.dex = "kanto", "unova"
first.towns = {{zone=100, bit=32, x=1, z=2}}
second.towns = {{zone=200, bit=2, x=3, z=4}}
publish()
assert(catalogs == "kanto\0unova\0")
regions[1], regions[2] = second, first
first.towns[1].bit = 4
assert(registry.SetRegionVisits("first",32) and visitIndex == 0 and visitFlags == 1)
regions = {first}
first.dex = nil
reject = true
assert(not pcall(publish))
assert(registry.GetRegionForZone(200) == "second" and catalogs == "kanto\0unova\0")
assert(registry.SetRegionVisits("second",2) and visitIndex == 1 and visitFlags == 1)
reject = false
publish()
assert(catalogs == "" and not registry.GetRegionForZone(200))
assert(registry.SetRegionVisits("first",4) and visitIndex == 0 and visitFlags == 1)
first.dex = "kanto"
publish()
assert(catalogs == "kanto\0")
emit("game.new")
assert(catalogs == "" and not registry.SetRegionVisits("first",4))
print("Regional badges OK")
