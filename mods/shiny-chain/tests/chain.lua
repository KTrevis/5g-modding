-- Run from the repository root with lua mods/shiny-chain/tests/chain.lua.
local hooks, topics, frame = {}, {}
local texts, icon, bars, shown, busy, owned = {}, nil, {}, 0, false, false
local panel = {
    box = function() end,
    pokemon = function(_, _, _, id) icon = id end,
    fill = function(_, _, _, _, h, color) if h == 4 then bars[#bars+1] = color end end,
    text = function(_, _, _, s) texts[s] = true end,
    show = function(_, pass)
        assert(pass == true)
        shown = shown + 1
        return {width=640, top=0}
    end,
}
Mod = {
    Game = {SHINY_ROLL=2, OUTCOME_WIN=0, OUTCOME_CAUGHT=3,
        ItemCount=function(id) assert(id == 679) return owned and 1 or 0 end,
        FieldReady=function() return true end, FieldPanel=function() return panel end},
    SceneLock = function() return not busy end,
    On = function(name, fn) hooks[name] = fn end,
    OnFrame = function(fn) frame = fn end,
    Publish = function(k, v) topics[k] = v end,
    Published = function(k) return topics[k] and {{source=k == "chain.state" and "shiny-chain" or "navdex", data=topics[k]}} or {} end,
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
    texts, bars, icon = {}, {}, nil
    frame()
    return result, topics["chain.state"]
end

for n=0,44 do
    local odds, label = wild(16, n % 2 == 0 and 0 or 3, n % 3 == 0)
    assert(odds == (n < 10 and 0 or 8192 >> math.min(4, n // 10)))
    assert(label == "16 " .. (n+1))
    if n == 0 then
        assert(shown == 0 and not icon)
    else
        assert(texts["x" .. (n+1)] and icon == 16 and #bars == 10)
    end
    for i, color in ipairs(bars) do
        assert(color == (n >= 39 and 0xffcc39 or i <= (n+1)%10 and 0x47e6d3 or 0x53555c))
    end
    if n == 27 then
        local chain = require("mods.ui-kit.chain")
        assert(texts["1/2048"] and chain.search(16, 50).odds == "1/1639")
        topics["shiny.charm"] = "679"
        assert(chain.search(16, 49).odds == "1/2048")
        owned = true
        frame()
        assert(texts["1/1366"] and chain.search(16, 50).odds == "1/1171")
        assert(chain.search(25, 50).count == 0 and chain.search(25, 50).odds == "1/2048")
    end
end
local chain = require("mods.ui-kit.chain")
assert(chain.search(16, 50).odds == "1/431" and texts["1/455"])
local before = shown
topics["navdex.panel"] = "1"
frame()
topics["navdex.panel"], busy = nil, true
frame()
assert(shown == before)
busy = false
frame()
assert(shown == before + 1)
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
assert(odds == 0 and label == "25 1" and not icon)
wild(25, 2)
assert(not icon and not topics["chain.result"] and topics["chain.state"] == "0 0")
for _ = 1, 10 do wild(25, 0) end
hooks["route.change"]({prev_zone=40, zone=40})
assert(topics["chain.state"] == "25 10")
hooks["route.change"]({prev_zone=40, zone=41})
local lastShown = shown
frame()
assert(shown == lastShown and topics["chain.state"] == "0 0")
assert(wild(25, 0) == 0 and not icon)
for _, outcome in ipairs({1, 2, 4}) do
    wild(25, 0)
    assert(texts["x2"])
    local _, broken = wild(25, outcome, true)
    assert(broken == "0 0" and topics["chain.result"] == "broken" and not icon)
    local _, first = wild(25, 0)
    assert(first == "25 1")
end
wild(25, 0)
wild(25, 2)
assert(texts["Chain broken"] and icon == 25)
for _, event in ipairs({"save.load", "game.new"}) do
    hooks[event]()
    local last = shown
    frame()
    assert(shown == last and topics["chain.state"] == "0 0")
    local _, first = wild(25, 0)
    assert(first == "25 1")
end
print("Shiny Chain: odds, exclusions, NavDex, outcomes and resets OK")
