-- Run from the repository root with lua mods/quality-of-life/tests/candy.lua.
local handlers, count, stored, rewards, ready, full = {}, 0, "", 0, false, false
local blocked = false
local bag = {}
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
count = 0 -- held or discarded
handlers["save.begin"]()
handlers["save.load"]()
handlers.frame()
assert(count == 0 and rewards == 1)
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
count = 0
restart(false)
handlers.frame()
handlers["save.begin"]()
assert(stored == "677")
restart(true)
handlers.frame()
assert(count == 0 and rewards == 3)
restart(false)
handlers.frame()
count = 1
handlers.frame()
handlers["save.begin"]()
assert(count == 0 and stored == "removed")
