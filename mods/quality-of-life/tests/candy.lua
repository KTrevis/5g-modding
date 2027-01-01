-- Run from the repository root with lua mods/quality-of-life/tests/candy.lua.
local handlers, count, stored, rewards, ready, full = {}, 0, "", 0, false, false
local blocked = false
local held = false
local bag = {}
function bag:IsHeld(id) assert(id == 677) return held end
function bag:Count(id) assert(id == 677) return count end
function bag:Add(id, n)
    assert(id == 677 and n == 1)
    if full then return false end
    count = count + n
    return true
end
function bag:Remove(id, n)
    assert(id == 677 and n == 1 and count >= n)
    if blocked then return false end
    count = count - n
    return true
end
Mod = {
    Settings = {infiniteCandy = true, masuda = false},
    Session = {},
    On = function(name, fn) handlers[name] = fn end,
    OnFrame = function(fn) handlers.frame = fn end,
    Storage = {
        Load = function() return stored end,
        Store = function(data) stored = data return true end,
    },
    SceneLock = function() return true end,
    Field = {playerIdle = function() return true end},
    Game = {
        FieldReady = function() return ready end,
        GetInventory = function() return bag end,
        ShowReward = function(id) assert(id == 677) rewards = rewards + 1 end,
    },
}
local function restart(enabled)
    handlers, Mod.Session = {}, {}
    Mod.Settings.infiniteCandy = enabled
    dofile("mods/quality-of-life/main.lua")
    handlers["save.load"]()
end
restart(false)
assert(not handlers["battle.exp"])
handlers.frame()
handlers["save.begin"]()
assert(stored == "" and count == 0)
restart(true)
assert(not handlers["egg.shiny.roll"])
handlers.frame()
assert(count == 0)
ready, full = true, true
handlers.frame()
assert(count == 0)
full = false
handlers.frame()
handlers.frame()
assert(count == 1 and rewards == 1)
count, held = 0, true
handlers["save.begin"]()
handlers["save.load"]()
handlers.frame()
assert(count == 0 and rewards == 1)
held = false
handlers["game.new"]()
handlers.frame()
assert(count == 1 and rewards == 2)
stored = ""
handlers["save.load"]()
handlers.frame()
assert(count == 1 and rewards == 2)

-- Existing delivery markers survive an unsuccessful removal.
handlers["save.begin"]()
assert(stored == "677")
restart(false)
blocked = true
handlers.frame()
handlers["save.begin"]()
assert(count == 1 and stored == "677")
blocked = false
handlers.frame()
handlers.frame()
handlers["save.begin"]()
assert(count == 0 and stored == "removed")
restart(false)
handlers.frame()
handlers["save.begin"]()
assert(count == 0 and stored == "removed")
restart(true)
handlers.frame()
handlers.frame()
handlers["save.begin"]()
assert(count == 1 and rewards == 3 and stored == "677")

-- Toggling with the candy outside the bag must never duplicate it.
count, held = 0, true
restart(false)
handlers.frame()
handlers["save.begin"]()
assert(stored == "677")
restart(true)
handlers.frame()
assert(count == 0 and rewards == 3)
restart(false)
handlers.frame()
count, held = 1, false
handlers.frame()
handlers["save.begin"]()
assert(count == 0 and stored == "removed")

-- Legacy sale, saved with the old delivery marker. Do not infer absence
-- when the engine is outdated or a storage location is unavailable.
stored = "677"
restart(true)
local scan = bag.IsHeld
bag.IsHeld = nil
handlers.frame()
bag.IsHeld, held = scan, nil
handlers.frame()
assert(count == 0 and rewards == 3)
held, full = false, true
handlers.frame()
handlers["save.begin"]()
assert(stored == "677" and count == 0)
full = false
handlers.frame()
handlers.frame()
handlers["save.begin"]()
assert(stored == "677" and count == 1 and rewards == 4)
restart(true)
handlers.frame()
assert(count == 1 and rewards == 4)

-- A holder takes precedence even if the delivery marker was lost or stale.
for _, marker in ipairs({"", "removed", "677"}) do
    count, held, stored = 0, true, marker
    restart(true)
    handlers.frame()
    handlers["save.begin"]()
    assert(stored == "677" and count == 0 and rewards == 4)
    restart(false)
    handlers.frame()
    handlers["save.begin"]()
    restart(true)
    handlers.frame()
    count, held = 1, false
    handlers.frame()
    assert(count == 1 and rewards == 4)
end
