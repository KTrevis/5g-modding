-- Load each domain without Kanto, with alternate save fields and zone IDs.
local balance, state = 30, {}
Mod = {Game = {
    Money = function() return balance end,
    MoneySet = function(n) balance = n return 0 end,
}}
local visit = require("mods.adventure.safari_visit")
local ticket = visit(state, "time", "balls")
assert(not ticket.active() and not ticket.expired())
assert(not ticket.admit(12, 2, 4, function() return false end))
assert(balance == 30 and not state.time and not state.balls)
assert(ticket.admit(12, 2, 4, function() return true end))
assert(ticket.active() and balance == 18)
assert(ticket.step() and not ticket.step() and ticket.expired())
assert(visit(state, "time", "balls").expired())
assert(not ticket.admit(12, 2, 4, function() error("duplicate entry") end))
ticket.clear()
assert(balance == 18 and not ticket.active() and not ticket.expired())

local enter, step, idle, busy, blocked, story, battles = nil, nil, nil, false, false, false, 0
local topics, found = {}, nil
Mod.Publish = function(topic, data) topics[topic] = data end
Mod.Published = function(topic) return topics[topic] and {{source="navdex", data=topics[topic]}} or {} end
Mod.Game.Zone = function() return 103 end
local map = {
    onEnter = function(_, fn) enter = fn end,
    onStep = function(_, fn) step = fn end,
    onIdle = function(_, fn) idle = fn end,
}
package.loaded["mods.scenario-kit.quest"] = {
    active = function() return busy end,
    map = function(zone) assert(zone == 103) return map end,
    run = function(id, fn) assert(id == "grove") fn() end,
}
require("mods.adventure.step_encounters"){
    id = "grove", zone = 103, slots = {{25,11}}, limits = {1},
    scale = 1, rate = 1, minimum = 2,
    eligible = function() return not blocked end,
    override = function() return story end,
    battle = function(species, level, _, _, traits)
        found = traits
        assert(species == 25 and level == 11)
        battles = battles + 1
    end,
}
step()
enter()
busy = true
step()
busy, blocked = false, true
step()
blocked = false
step()
assert(battles == 0)
story = true
step()
story = false
step()
assert(battles == 0)
step()
assert(battles == 1 and not found)

-- A search halves the random encounter rate after the usual grace period.
assert(topics.wild == "103 floor 25 0 11 11 100")
topics["navdex.search"] = "103"
local random = math.random
math.random = function(n) assert(n == 2) return 2 end
step() step()
assert(battles == 1)
math.random = function(n) assert(n == 2 or n == 1) return 1 end
step()
math.random = random
assert(battles == 2 and not found)
topics["navdex.spot"] = "103 4 5"
step({x=4, z=5}) step({x=4, z=5})
assert(battles == 2, "the searched Pokemon wins on its tile")
topics["navdex.spot"] = "103 4 6"
math.random = function() return 1 end
step({x=4, z=5})
math.random = random
assert(battles == 3, "other tiles still roll")
battles = 2
topics["navdex.search"], topics["navdex.spot"] = nil, nil
topics["navdex.battle"] = "7 104 25 11 0 1 0 1 2 3 4 5 6"
idle()
assert(battles == 2, "another zone's battle")
topics["navdex.battle"] = "8 103 25 11 0 3 1 1 2 3 4 5 31"
idle() idle()
assert(battles == 3 and found.ability == 3 and found.shiny and found.ivs[6] == 31)
local searches, known = require("mods.adventure.searches"), false
searches.list(200, "grass", {{1,5},{2,6}}, {51,256}, function() return known end)
searches.publish()
assert(not topics.wild:find("200 "))
known = true
searches.publish()
assert(topics.wild:find("\n200 grass 1 0 5 5 20\n200 grass 2 0 6 6 80", 1, true))
print("Adventure: independent ticket counters, refunds, encounter grace and overrides OK")
