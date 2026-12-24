-- Run from repository root with lua mods/kanto/tests/exploration.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local s, steps, placements, answer, choices, said = {}, {}, {}, 2, {}, {}
local space, rewards = false, 0
local Q = {
    data = s,
    map = function(zone)
        return {onStep = function(_, callback) steps[zone] = callback end}
    end,
    say = function(text) said[#said+1] = assert(text) end,
    ask = function() return answer end,
    choose = function(_, labels)
        assert(#labels <= 6)
        local index = table.remove(choices, 1)
        if index then assert(labels[index]) end
        return index
    end,
    player = {receiveItem = function(_, id) assert(id == 50) return space end},
    reward = function(id) assert(id == 50) rewards = rewards + 1 end,
}
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded.actors = {place = function(p) placements[p.id] = p end}
require("exploration")
local journal = require("field_journal")
local first = placements["journal-1"].talk
first()
assert(not s.fieldNotes)
s.beatCeruleanRival = true
first()
first()
assert(s.fieldNotes == 1)
journal.interview(6)()
assert(s.fieldNotes == 1)
s.leagueChampion = true
for i=2,12 do journal.interview(i)() end
assert(s.fieldNotes == 4095 and not s.journalPrize and rewards == 0)
space, answer, choices = true, 1, {6,6,2}
first()
assert(s.journalPrize and rewards == 1 and said[#said] == journal.notes[12][6])
choices = {6,6,3,1}
first()
assert(said[#said] == journal.notes[1][6])
first() -- cancel
assert(rewards == 1)
local rematches = require("rematches")
rematches.register()
local trainer = rematches.install({place = function(spec) return spec, 42 end})
local calls = 0
local route, result = trainer.place {zone=451, party={{25,18,9,84},{26,96,9,85}}, onVictory=function() calls = calls + 1 end}
assert(result == 42 and not route.rematch())
assert(not trainer.place({zone=756}).rematch and not trainer.place({zone=451,leader="badge"}).rematch)
local coach = placements["vs-coach"].talk
answer = 2
coach()
assert(not s.vsSeeker)
answer = 1
coach()
s.leagueChampion = false
route.onVictory(false)
assert(calls == 1 and route.rematch() and not s.returnWins)
assert(route.party[1][2] == 18 and route.rematchParty[1][2] == 23 and route.rematchParty[2][2] == 100)
route.onVictory(true)
assert(calls == 2 and s.returnWins == 1 and s.seekerSteps == 100)
for i=1,99 do steps[451]() end
coach()
assert(s.seekerSteps == 1 and not route.rematch() and not steps[756])
steps[747]()
steps[747]()
answer = 2
assert(s.seekerSteps == 0 and not route.rematch())
answer = 1
s.leagueChampion = true
assert(route.rematch() and route.rematchParty[1][2] == 28)
s.seviiComplete = true
assert(route.rematch() and route.rematchParty[1][2] == 33 and route.party[1][2] == 18)
print("Journal, unique prize, ferry retry and VS Seeker recharge OK")
