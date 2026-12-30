-- From the repository root, run lua mods/adventure/tests/repel.lua
local steps, busy, scene, answer, bag, asked, used, ready, tick = 0, false, nil, 1, {}, nil, nil, nil, nil
package.loaded["mods.scenario-kit.quest"] = {
    onReady=function(fn) ready = fn end, active=function() return scene end,
    player={hasItem=function(_, id) return (bag[id] or 0) > 0 end},
    ask=function(text) asked = text return answer end,
    run=function(name, fn) scene = name fn() scene = nil end,
}
package.loaded["mods.scenario-kit.scene"] = {onDisplay=function(fn) tick = fn end}
Mod = {Game={
    FieldReady=function() return not busy end, RepelSteps=function() return steps end,
    ItemName=function(id) return ({[76]="Super Repel", [77]="Max Repel", [79]="Repel"})[id] end,
    PlaySound=function(id) assert(id == 1997) return true end,
    UseRepel=function(id)
        assert(steps == 0 and bag[id] > 0)
        bag[id], used, steps = bag[id]-1, id, ({[76]=200, [77]=250, [79]=100})[id]
        return true
    end,
}}
require("mods.adventure.repel")()
local function expire(from)
    asked, used, steps = nil, nil, from
    tick()
    steps = 0
    tick()
end
ready()
tick()
assert(not asked, "Never ask without a Repel")
bag = {[76]=1, [77]=1, [79]=2}
for _, case in ipairs({{100, 79}, {200, 76}, {250, 77}}) do
    expire(case[1])
    assert(used == case[2] and asked:find("^Use another ") and steps > 0)
end
bag = {[79]=1}
expire(250)
assert(asked == "Use a Repel instead?" and used == 79)
bag = {[77]=1}
expire(100)
assert(asked == "Use a Max Repel instead?" and used == 77)
bag = {}
expire(100)
assert(not asked, "An empty stock stays quiet")
bag, answer = {[79]=1}, 0
expire(100)
assert(asked and not used and bag[79] == 1)
asked = nil
tick()
assert(not asked, "Ask once per Repel")
answer, steps = 1, 40
tick()
steps, busy = 0, true
tick()
assert(not asked, "Wait for the native message")
busy, scene = false, "other"
tick()
assert(not asked, "Wait for a running scene")
scene = nil
tick()
assert(asked and used == 79)
bag[79], asked = 1, nil
tick()
ready()
steps = 0
tick()
assert(not asked, "A loaded save starts fresh")
steps = nil
tick()
print("Repel: kinds, stock, refusal, busy field and reload OK")
