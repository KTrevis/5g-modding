package.path = "mods/kanto/?.lua;" .. package.path
local rules = require("mods.adventure.safari_rules")
-- A failed last throw still animates before the player leaves. A capture
-- takes priority, and wild flight belongs to the opposite side.
local function outcome(action, stock, caught, fled, expectedBall, expectedSide)
    local ball, side = rules.resolve(action, stock, caught, fled)
    assert(ball == expectedBall and side == expectedSide)
end
outcome(1, 0, true, false, 5, 0)
outcome(1, 0, false, false, 5, 1)
outcome(1, 3, false, true, 5, 2)
outcome(2, 1, false, true, 0, 2)
outcome(3, 1, false, false, 0, 0)
outcome(4, 1, false, false, 0, 1)

local random = math.random
local rolls = {}
math.random = function(n)
    local value = assert(table.remove(rolls, 1))
    assert(value >= 1 and value <= n)
    return value
end

local function encounter(rate)
    rolls = {1,1}
    local s = rules.new({hp=100, speed=40, catchRate=rate}, 25)
    assert(s.speed == 25 and s.factor == 86)
    return s
end

local s = encounter(30)
rolls = {2,13,13}
rules.throw(s, 2)
assert(s.rate == 15 and s.mood == "eating")
assert(not rules.flees(s) and s.turns == 1)
assert(rules.flees(s) and s.mood == "watching" and s.rate == 15)

rolls = {2,100,51}
rules.throw(s, 3)
assert(s.rate == 30 and s.mood == "angry")
assert(rules.flees(s))
assert(not rules.flees(s) and s.mood == "watching" and s.rate == 30)

s = encounter(180)
rolls = {5,2,1,1}
rules.throw(s, 3)
rules.throw(s, 3)
assert(s.rate == 255 and s.turns == 7)
rules.throw(s, 2)
assert(s.rate == 127 and s.turns == 1 and s.mood == "eating")
rules.throw(s, 3)
assert(s.rate == 254 and s.turns == 1)
rolls = {256}
assert(not rules.flees(s) and s.rate == 180)
rolls = {151,87,151,88}
assert(rules.throw(s, 1))
assert(not rules.throw(s, 1))
s = encounter(30)
rolls = {32}
assert(not rules.throw(s, 1) and #rolls == 0)
math.random = random
print("Safari: capture, escape thresholds, stacking and mood expiry OK")
