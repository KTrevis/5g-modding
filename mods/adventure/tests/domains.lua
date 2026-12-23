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

local enter, step, busy, blocked, story, battles = nil, nil, false, false, false, 0
local map = {
    onEnter = function(_, fn) enter = fn end,
    onStep = function(_, fn) step = fn end,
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
    battle = function(species, level)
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
assert(battles == 1)
print("Adventure: independent ticket counters, refunds, encounter grace and overrides OK")
