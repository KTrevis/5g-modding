-- Run from the repository root with lua mods/quality-of-life/tests/candy.lua.
local handlers, count, stored, rewards, ready, full = {}, 0, "", 0, false, false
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
        ItemCount = function(id) assert(id == 677) return count end,
        ItemAdd = function(id, n)
            assert(id == 677 and n == 1)
            if full then return -1 end
            count = count + n
            return 0
        end,
        ShowReward = function(id) assert(id == 677) rewards = rewards + 1 end,
    },
}
dofile("mods/quality-of-life/main.lua")
assert(not handlers["egg.shiny.roll"])
handlers["save.load"]()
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
