-- From the repository root, run lua mods/kanto/tests/vs_seeker.lua
package.path = "mods/kanto/?.lua;" .. package.path
local s, zones, actors, below, path = {}, {}, {}, false
local ready, use, room, said = nil, nil, true, {}
local bag, outcome, healed, rewards, left, active, zone = {}, true, 0, {}, 0, nil, 456
local frames, drawn, moved = {}, nil, {}
local function map(id)
    zones[id] = zones[id] or {onIdle = function(self, fn) self.idle = fn end, npc = function() return {} end}
    return zones[id]
end
local function finish()
    active = nil
end
local Q = {data = s, map = map, onReady = function(fn) ready = fn end, active = function() return active end,
    run = function(name, fn) active = name fn() finish() end, say = function(line) said[#said+1] = line end,
    reward = function(id) rewards[#rewards+1] = id end,
    player = {position = function() return {x = 0, z = below and 99 or 0} end, heal = function() healed = healed + 1 end, hasItem = function(_, id) return bag[id] ~= nil end,
        receiveItem = function(_, id) if room then bag[id] = (bag[id] or 0) + 1 end return room end}}
-- Each queued frame is a set of buttons or {hit=card}. Closing drains them.
local panel = setmetatable({}, {__index = function(_, name) return function(_, ...) if name == "text" then drawn[select(3, ...)] = true end end end})
Mod = {OnFieldItem = function(fn) use = fn end,
    Game = {PlaySound = function() end, FieldPanel = function()
        drawn = {}
        return setmetatable({show = function()
            local f = table.remove(frames, 1) or 0
            return {buttons = type(f) == "number" and f or 0, hit = type(f) == "table" and f.hit or nil, width = 640, height = 360}
        end}, {__index = panel})
    end}}
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.actors.patrol"] = {Move = setmetatable({}, {__index = function(_, dir) return function(n) return dir .. n end end})}
package.loaded["characters.actors"] = {place = function(p) actors[p.id] = p return function() moved[p.id] = (moved[p.id] or 0) + 1 return room end end,
    leave = function(_, steps)
        left, path = left + 1, steps
        assert(actors[({"vs-brock", "vs-misty", "vs-ltsurge"})[s.vsLast]].when(), "the Leader vanishes before the farewell")
    end}
local fought
package.loaded["systems.trainers.trainer"] = {fight = function(_, name, class, party, spec)
    fought = {name = name, class = class, party = party, spec = spec}
    if not outcome then spec.onDefeat() end
    return outcome
end}
local Seeker = require("systems.trainers.vs_seeker")
local leaders = require("systems.trainers.vs_leaders")
Seeker.register()

local A, B, RIGHT, DOWN = 1, 2, 16, 128
local function seek(...)
    frames = {0}
    for _, f in ipairs({...}) do frames[#frames+1] = f frames[#frames+1] = 0 end
    assert(use({item = 674}))
    -- The window yields each frame.
    local job = coroutine.wrap(function() zones[zone].idle() return "done" end)
    local n, last = 0, nil
    repeat
        if #frames == 1 then last = drawn end
        n = n + 1
        assert(n < 60, "the VS Seeker never closes")
    until job() == "done"
    return last
end
local actor = {Inspect = function() return {object = 9} end}
local function talk(id)
    drawn, frames = {}, {}
    frames = {0, A}
    local job = coroutine.wrap(function() active = "talk" actors[id or "vs-brock"].talk(actor) finish() return "done" end)
    local n, last = 0, nil
    repeat if next(drawn or {}) then last = drawn end n = n + 1 assert(n < 60) until job() == "done"
    return last
end

-- Every declared team is legal, reachable and named for the reward window.
for _, leader in ipairs(leaders) do
    assert(leader.face >= 4 and leader.face <= 12 and leader.beaten)
    assert(#leader.party == 6 and leader.item and #leader.prize > 0 and leader.level >= 75)
    for _, mon in ipairs(leader.party) do assert(#mon == 7 and mon[2] <= leader.level) end
end

-- A VS Seeker from an older save finds nobody until Celio links it.
s.vsSeeker, bag[674] = true, 1
s.beatBrock, s.beatMisty = true, true
use({item = 674}) zones[zone].idle()
assert(said[#said]:find("No one answers") and not s.vsChallenge)
assert(Seeker.fromCelio() and s.vsLinked and bag[674] == 1 and #rewards == 0 and not Seeker.fromCelio())
-- Without one, the gift can wait for room, and comes once.
s.vsSeeker, s.vsLinked, bag[674], room = nil, nil, nil, false
assert(not use({item = 674}) and Seeker.fromCelio() and not s.vsLinked)
room = true
assert(Seeker.fromCelio() and s.vsSeeker and s.vsLinked and bag[674] == 1 and rewards[1] == 674 and not Seeker.fromCelio())
bag[674] = nil ready() assert(bag[674] == 1)
assert(not use({item = 673}))

-- Nothing can be chosen for a Leader without a Badge. Giovanni comes last.
s.beatBrock = nil
seek(A, B) assert(not s.vsChallenge)
s.beatBrock, s.beatSurge, s.beatGiovanniGym = true, true, true
assert(seek({hit = 8}, A, B)["Giovanni: Beat the others first. Don't waste my time."] and not s.vsChallenge)
s.vsBeaten, s.vsPrizes = 0x7f, 0x7f
seek({hit = 8}, A, B) assert(s.vsChallenge == 8)
seek(A, B) s.vsBeaten, s.vsPrizes = nil, nil assert(not s.vsChallenge)
-- Lt. Surge fights two against two.
seek({hit = 3}, A, B) talk("vs-ltsurge")
assert(fought.spec.double and fought.class == 107 and s.vsBeaten == 4 and bag[322] == 1 and left == 1)
left = 0
s.vsBeaten, s.vsPrizes, s.vsLast, s.returnWins = nil, nil, nil, nil
-- Choose, reopen on the Leader who waits, cancel, choose with the mouse.
assert(Seeker.home(1)())
seek(A, B) assert(s.vsChallenge == 1 and actors["vs-brock"].when() and not Seeker.home(1)())
zones[456].idle() assert(moved["vs-brock"] == 1)
zones[456].idle() assert(moved["vs-brock"] == 1)
seek(A, B) assert(not s.vsChallenge and not actors["vs-brock"].when())
seek({hit = 2}, {hit = 1}, A, B) assert(s.vsChallenge == 1)
-- A blocked placement is retried until the player moves away.
room = false zones[456].idle() zones[456].idle() assert(moved["vs-brock"] == 3)
room = true zones[456].idle() zones[456].idle() assert(moved["vs-brock"] == 4)

-- A loss costs nothing, keeps the appointment and does not tire the Leader.
outcome = false talk()
assert(healed == 1 and s.vsChallenge == 1 and not s.vsBeaten and not s.vsLast and left == 0)
-- The first win: the Badge as a check mark and the reward. Brock leaves.
outcome = true
local screen = talk()
assert(fought.class == 105 and fought.spec.id == "vs-brock" and #fought.party == 6)
assert(s.vsBeaten == 1 and not s.vsChallenge and bag[321] == 1 and s.returnWins == 1 and left == 1 and not actors["vs-brock"].when())
assert(screen["Brock defeated!"] and screen["Protector"] and screen["Leaders beaten: 1/8"])
-- Never the same Leader twice in a row.
screen = seek(A, B)
assert(not s.vsChallenge and screen["Resting"] and screen["Face another Leader first."])
-- Misty walks around a player who stands below her. A full Bag keeps her reward aside.
seek(RIGHT, A, B) assert(s.vsChallenge == 2 and not Seeker.home(2)())
room, below = false, true talk("vs-misty")
assert(path[1] == "up3" and s.vsBeaten == 3 and not bag[270])
seek(B) assert(not bag[270])
room, below = true, false seek(B) assert(bag[270] == 1 and rewards[#rewards] == 270)
seek(B) assert(bag[270] == 1)
-- A rematch brings the same team, without another reward or window.
seek(A, B) assert(s.vsChallenge == 1)
screen = talk()
assert(not screen and s.vsBeaten == 3 and bag[321] == 1 and fought.party == leaders[1].party)
seek(RIGHT, A, B) talk("vs-misty") assert(path[1] == "down2" and s.vsBeaten == 3)
seek(A, B) screen = talk()
assert(not screen and s.vsBeaten == 3 and s.returnWins == 5 and bag[321] == 1 and bag[270] == 1)
-- The count at the top.
assert(seek(B)["Beaten 2/8"])
s.vsBeaten = 0xff assert(seek(B)["Beaten 8/8"])
print("VS Seeker: Celio, grid, mouse, meeting, loss, no repeat, owed rewards and replay OK")
