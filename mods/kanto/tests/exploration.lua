-- Run from repository root with lua mods/kanto/tests/exploration.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local s, placements, answer, choices, said = {}, {}, 2, {}, {}
local space, rewards = false, 0
local Q = {
    data = s,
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
package.loaded["characters.actors"] = {place = function(p) placements[p.id] = p end}
require("campaign.exploration")
local journal = require("systems.field.field_journal")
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
print("Journal and unique prize OK")
