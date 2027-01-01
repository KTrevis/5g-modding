-- Run from the repository root with lua mods/shiny-chain/tests/chain.lua.
local hooks, topics, frame, text = {}, {}
local panel = {
    box = function() end,
    text = function(_, _, _, s) text = s end,
    show = function(_, pass) assert(pass) return {} end,
}
Mod = {
    Game = {SHINY_ROLL=2, OUTCOME_WIN=0, OUTCOME_CAUGHT=3,
        FieldReady=function() return true end, FieldPanel=function() return panel end},
    On = function(name, fn) hooks[name] = fn end,
    OnFrame = function(fn) frame = fn end,
    Publish = function(k, v) topics[k] = v end,
    Published = function(k) return topics[k] and {{source="navdex", data=topics[k]}} or {} end,
}
dofile("mods/shiny-chain/main.lua")

local function roll(id, mode, odds)
    local e = {species=id, level=0, shiny_mode=mode or 2, shiny=0, shiny_odds=odds or 0}
    hooks["mon.create"](e)
    assert(e.shiny_mode == (mode or 2) and e.shiny == 0)
    return e.shiny_odds
end

local function wild(id, outcome, search, mode, odds)
    if search then topics["navdex.target"] = tostring(id)
    else hooks["encounter.wild"]({species=id, double_=0, species2=0}) end
    local result = roll(id, mode, odds)
    topics["navdex.target"] = nil
    hooks["battle.start"]({wild=1})
    hooks["battle.start"]({wild=1})
    frame()
    hooks["battle.end"]({wild=1, outcome=outcome})
    text = nil
    frame()
    return result, search and topics["chain.result"] or text
end

for n=0,44 do
    local odds, label = wild(16, n % 2 == 0 and 0 or 3, n % 3 == 0)
    assert(odds == (n < 10 and 0 or 8192 >> math.min(4, n // 10)))
    assert(label:find("Chain " .. (n+1) .. " "))
end
assert(wild(16, 0, true, 0) == 0)
assert(wild(16, 0, false, 1) == 0)
assert(wild(16, 0, false, 2, 128) == 128)
assert(roll(16) == 0)
hooks["encounter.wild"]({species=16, double_=1, species2=25})
assert(roll(16) == 0)
hooks["battle.start"]({wild=1})
hooks["battle.end"]({wild=1, outcome=2})
hooks["encounter.wild"]({species=16, double_=0, species2=0})
frame() -- refused encounter
assert(roll(16) == 0)
hooks["battle.start"]({wild=0})
hooks["battle.end"]({wild=0, outcome=0})
assert(wild(16, 0) == 512)
local odds, label = wild(25, 3)
assert(odds == 0 and label:find("Chain 1 "))
for _, outcome in ipairs({1, 2, 4}) do
    local _, broken = wild(25, outcome, true)
    assert(broken == "Chain broken")
    local _, first = wild(25, 0)
    assert(first:find("Chain 1 "))
end
for _, event in ipairs({"save.load", "game.new"}) do
    hooks[event]()
    local _, first = wild(25, 0)
    assert(first:find("Chain 1 "))
end
print("Shiny Chain: odds, exclusions, NavDex, outcomes and resets OK")
