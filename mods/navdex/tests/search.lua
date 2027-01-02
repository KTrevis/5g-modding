-- From the repository root, run lua mods/navdex/tests/search.lua
package.path = "mods/navdex/?.lua;" .. package.path
local ITEM, POKEDEX = 676, 0x962
local hooks, tables, topics, notes = {}, {}, {}, {}
local flags, bag, dex, seen = {}, {}, {}, {}
local saved, buttons, zone, ready, shown = "", 0, 40, true, nil
local spot, battle, cries, locked, receipts, ground = nil, nil, 0, false, 0, "grass"
local live, icons, box = nil, {}
local function emit(name, e) local r for _, fn in ipairs(hooks[name] or {}) do r = fn(e) or r end return r end
local KEYS = {A=1, B=2, right=16, left=32, up=64, down=128, R=256, L=512, X=1024, Y=2048}

local panel = setmetatable({}, {__index = function(_, name)
    if name == "show" then
        return function(_, take)
            if not ready then return nil end
            shown = {take=take, texts=notes, icons=icons, box=box}
            icons = {}
            notes = {}
            return {buttons=buttons, width=640, height=400, top=0, wheel=0}
        end
    end
    return function(_, ...)
        local args = {...}
        if name == "box" then box = {x=args[1], width=args[3]} end
        if name == "pokemon" then icons[#icons+1] = {species=args[3], form=args[4], silhouette=args[5]} end
        for _, v in ipairs(args) do if type(v) == "string" then notes[#notes+1] = v end end
        return 40
    end
end})
local frame, use
Mod = {
    HasLibrary = function(id) return id == "ui-kit" end,
    Field = {playerIdle = function() return ready end},
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(name, fn) hooks[name] = hooks[name] or {} table.insert(hooks[name], fn) end,
    OnFrame = function(fn) frame = fn end, OnFieldItem = function(fn) use = fn end,
    SceneLock = function(on) locked = on return true end,
    ExportTable = function(name, rows) tables[name] = rows end,
    Publish = function(topic, data) topics[topic] = data end,
    Published = function(topic) return topics[topic] and {{source=topic:match("^chain%.") and "shiny-chain" or "kanto", data=topics[topic]}} or {} end,
    Game = {
        Zone = function() return zone end, PlaceName = function() return "Route 1" end,
        FieldReady = function() return ready end, FieldPanel = function() return panel end,
        Flag = function(id) return flags[id] or 0 end, ItemCount = function(id) return bag[id] or 0 end,
        ItemAdd = function(id, n) bag[id] = (bag[id] or 0) + n return 0 end,
        ShowReward = function() receipts = receipts + 1 end,
        DexCaught = function(id) return dex[id] and 1 or 0 end,
        SeenSpeciesName = function(id) return seen[id] and "Species" .. id or nil end,
        GetSpecies = function() return {type1=0, type2=0} end,
        SpeciesAbility = function(_, _, slot) return ({"First", "Second", "Hidden"})[slot] end,
        PlayCry = function() cries = cries + 1 end,
        WildEncounters = function(rod) return rod == 665 and {fishing={rate=1, slots={
            {species=60, form=0, minLevel=5, maxLevel=5, share=100}}}} or not rod and live or nil end,
        WildGround = function() return ground end,
        StartWildSpot = function(method) if spot == false then return nil end spot = {method=method} return 10, 20, 1500 end,
        StopWildSpot = function() if spot then spot = nil end end,
        WildSpotActive = function() return spot ~= nil, .5, 1.2 end, PlaySound = function(id) assert(id == 1500) end,
        StartWildBattle = function(species, level, _, traits) battle = {species, level, traits} return true end,
    },
}
live = {grass={rate=21, slots={
        {species=16, form=0, minLevel=2, maxLevel=4, share=20}, {species=19, form=0, minLevel=3, maxLevel=3, share=30},
        {species=16, form=0, minLevel=5, maxLevel=6, share=20}, {species=25, form=0, minLevel=4, maxLevel=4, share=30}}},
    fishing={rate=1, slots={{species=129, form=0, minLevel=5, maxLevel=5, share=100}}}}
dofile("mods/navdex/main.lua")
local levels = require("levels")
local encounters = require("encounters")
local function frames(n) for _ = 1, n or 1 do frame() end end
local function press(key) buttons = KEYS[key] frames(2) buttons = 0 frames(2) end
local function shows(text)
    for _, v in ipairs(shown and shown.texts or {}) do if v:find(text, 1, true) then return true end end
    return false
end

-- The Y button code of the save points back at the item.
assert(tables.item_shortcuts[tables.item_codes[ITEM]] == ITEM)

-- The item arrives once, with the Pokédex.
local count = Mod.Game.ItemCount
Mod.Game.ItemCount = function() error("inventory read outside a stable field") end
frames(60)
ready = false
flags[POKEDEX] = 1
frames(2)
ready = true
Mod.Game.ItemCount = count
assert(not bag[ITEM])
assert(topics["navdex.item"] == tostring(ITEM))
topics["navdex.handover"] = tostring(zone)
frames(200)
assert(not bag[ITEM] and receipts == 0)
bag[ITEM] = 1
frames(2)
topics["navdex.handover"] = nil
emit("save.begin") emit("save.load") frames(60)
assert(bag[ITEM] == 1 and receipts == 0)
bag[ITEM] = nil
topics["navdex.handover"] = tostring(zone)
emit("game.new")
-- A failed lab gift releases the reservation. Retry until the Bag accepts it.
local add, attempts = Mod.Game.ItemAdd, 0
Mod.Game.ItemAdd = function(id, n)
    assert(id == ITEM and n == 1)
    attempts = attempts + 1
    if attempts == 1 then return -1 end
    return add(id, n)
end
topics["navdex.handover"] = nil
Mod.Game.ItemCount = function() return -1 end
frames(31)
assert(attempts == 0 and not bag[ITEM])
Mod.Game.ItemCount = count
for _ = 1, 200 do
    frame()
    if bag[ITEM] then break end
end
assert(attempts == 2 and bag[ITEM] == 1 and receipts == 1,
    ("Expected two attempts and one NavDex reward, got %d attempts, %s items and %d rewards")
        :format(attempts, tostring(bag[ITEM]), receipts))
Mod.Game.ItemAdd = add
receipts = 0
-- An older save without the item or a pending scene gets the automatic gift.
bag[ITEM], saved = nil, ""
emit("save.load")
frames(200)
assert(bag[ITEM] == 1 and receipts == 1)
emit("save.begin") emit("save.load") frames(200)
assert(bag[ITEM] == 1 and receipts == 1)
bag[ITEM] = 0 -- a lost copy comes back without a second announcement
emit("save.load") frames(60)
assert(bag[ITEM] == 1 and receipts == 1)

-- Slots of one species are merged and sorted by rate.
local area = encounters.read()
assert(#area.tabs == 2 and area.tabs[1].id == "grass" and area.tabs[2].id == "fishing")
local list = area.tabs[1].entries
assert(#list == 3 and list[1].species == 16 and list[1].share == 40 and list[1].minLevel == 2 and list[1].maxLevel == 6)
assert(not area.tabs[2].rod)
topics.rods, bag[665] = "665 666", 1
area = encounters.read()
assert(area.tabs[2].rod and #area.tabs[2].entries == 1 and area.tabs[2].entries[1].species == 60)
ground = "floor"
assert(encounters.read().tabs[1].label == "Walking")
ground = "grass"
for _ = 1, 50 do
    local level = encounters.level(list[1])
    assert(level >= 2 and level <= 6)
end

-- Every encounter kind keeps its own slots, including the two ripple tables.
local regular = live
live = {}
for i, id in ipairs({"grass","darkGrass","shakingGrass","surf","ripple","fishing","fishingRipple"}) do
    live[id] = {rate=1, slots={{species=i, minLevel=3, maxLevel=4, share=100}}}
end
bag[665], bag[447] = 0, 1
area = encounters.read()
assert(#area.tabs == 7)
for i, terrain in ipairs({"grass","darkGrass","grass","surf","surf","fishing","fishing"}) do
    local tab = area.tabs[i]
    assert(tab.terrain == terrain and tab.entries[1].species == i and tab.rod)
end
use({item=ITEM}) frames(3)
assert(shows("Grass") and shows("Rustling"))
press("L") assert(shows("Fish ripples") and not shows("Grass"))
press("R") assert(shows("Grass"))
press("B")
live = nil
assert(#encounters.read().tabs == 0)
live, bag[665], bag[447] = regular, 1, 0

-- An unknown Pokémon has no name, no rate and no search.
assert(use({item=1}) == nil and use({item=ITEM}))
frames(3)
assert(locked and shown.take == nil and not shows("40%"))
assert(#shown.icons == 4 and shows("0/4") and shows("Unseen"))
assert(shown.icons[4].species == 16 and not shows("Species16"))
for _, icon in ipairs(shown.icons) do assert(icon.silhouette) end
press("A") press("X") assert(not spot)
press("B")

-- Trainer and wild sightings both set seen, neither grants ownership.
seen[16], seen[19] = true, true
use({item=ITEM}) frames(3)
assert(#shown.icons == 4 and shows("0/4") and shows("Seen") and not shows("40%"))
for _, icon in ipairs(shown.icons) do assert(icon.silhouette) end
assert(shows("Obtain this Pokémon") and not shows("Species16"))
press("A") press("X") assert(not spot and not shows("Level rewards"))
press("right")
press("A") press("X")
assert(not spot and not shows("Level rewards"))
press("B")
assert(not locked)

-- Search, reach the spot, fight, gain a level.
dex[16] = true
local function open() use({item=ITEM}) frames(3) assert(locked) end
open()
assert(shows("40%") and shows("Species16") and not shown.icons[1].silhouette)
press("X") assert(shows("+1 level for each successful search"))
press("B") assert(shows("Species16"))
press("A")
assert(spot.method == "grass" and cries == 1 and not locked and topics["navdex.search"] == "40")
assert(topics["navdex.spot"] == "40 10 20")
local random = math.random
math.random = function(n) assert(n == 2) return 1 end
assert(emit("encounter.wild", {}) and spot)
math.random = random
assert(shows("Don't run!") and shows("Ability at level 10"))
-- Repeated item uses must neither replace the spot nor queue another search.
local firstSpot = spot
for _ = 1, 3 do
    assert(use({item=ITEM}))
    press("A")
    assert(spot == firstSpot and cries == 1 and not locked and topics["navdex.search"] == "40")
end
frames(30)
emit("player.step", {zone=40, x=14, z=20, mode=0})
emit("player.step", {zone=40, x=13, z=20, mode=0})
assert(spot)
emit("player.step", {zone=40, x=10, z=20, mode=0})
math.random = function() error("the target already owns this step") end
assert(emit("encounter.wild", {}))
math.random = random
frames(1)
assert(battle and battle[1] == 16 and battle[3].form == 0 and #battle[3].ivs == 6 and not battle[3].shiny)
assert(not spot and not topics["navdex.search"] and not topics["navdex.spot"] and levels.get(16) == 0)
assert(topics["navdex.target"] == "16")
ready = false
emit("battle.start", {wild=1}) emit("battle.start", {wild=1})
assert(levels.get(16) == 1 and not topics["navdex.target"])
topics["chain.state"] = "16 10"
frames(5) ready = true frames(2)
assert(shown.box.x == 640 - 155 and shown.box.width == 147 and shown.icons[1].species == 16)
assert(shows("Lv.1") and shows("+1") and shows("x10") and shows("1/4096") and topics["navdex.panel"])
frames(200)
assert(not topics["navdex.panel"])
emit("battle.start", {wild=1})
assert(levels.get(16) == 1, "an ordinary encounter gives nothing")

-- The device opens on the last Pokémon. Running scares it, Y searches again.
seen[25], dex[25] = true, true
open() press("right") assert(shows("???") == false)
press("right") press("A") frames(30)
local target = spot
assert(target and not shows("x0") and shows("1/8192") and topics["navdex.panel"])
emit("player.step", {zone=40, x=14, z=20, mode=1}) emit("player.step", {zone=40, x=13, z=20, mode=1})
frames(2)
assert(not spot and shows("It got away!") and shows("Search again"))
press("Y") assert(spot)
frames(30)
emit("player.step", {zone=40, x=30, z=20, mode=0}) frames(2)
assert(not spot and shows("It got away!"))
frames(320) assert(levels.get(25) == 0)
open() assert(shows("Species25")) press("B")

-- No reachable tile: the panel says so and stays open.
spot = false
open() press("A")
assert(locked and shows("No tall grass nearby"))
press("B") spot = nil

-- An ordinary battle interrupts a hunt without granting a search level.
open() press("A") assert(spot)
math.random = function(n) assert(n == 2) return 2 end
assert(not emit("encounter.wild", {}))
math.random = random
emit("battle.start", {wild=1})
assert(not spot and not topics["navdex.search"] and levels.get(25) == 0)

-- Leaving the zone drops the search without a word.
open() press("A") assert(spot)
emit("route.change", {}) frames(2)
assert(not spot and not topics["navdex.search"] and not emit("encounter.wild", {}))

-- A campaign that owns a zone lists it and starts its own battle.
topics.wild = "41 grass 111 0 25 25 20\n41 grass 111 0 26 26 30\n41 grass 32 0 22 22 50\n40 surf 1 0 1 1 100"
for _=1,9 do levels.gain(32) end
zone, seen[32], dex[32], battle = 41, true, true, nil
area = encounters.read()
assert(#area.tabs == 2 and area.tabs[1].owner == "kanto" and #area.tabs[1].entries == 2 and area.tabs[2].owner == "kanto")
open()
assert(shows("Species32") and shows("1/3"))
press("right") assert(shows("Unseen") and not shows("Search"))
press("left") assert(shows("Species32"))
press("A") assert(spot) frames(30)
emit("player.step", {zone=41, x=10, z=20, mode=0}) frames(1)
local n = {}
for v in topics["navdex.battle"]:gmatch("%d+") do n[#n+1] = tonumber(v) end
assert(topics["navdex.target"] == "32")
assert(not battle and #n == 13 and n[2] == 41 and n[3] == 32 and n[4] == 22)
emit("battle.start", {wild=1})
assert(levels.get(32) == 10 and not topics["navdex.battle"])
topics["chain.state"], topics["chain.result"] = "32 1", "broken"
for _=1,10 do
    frame()
    if shows("Chain broken") then break end
end
assert(shows("Chain broken") and not shows("x1"), "expected Chain broken, got " .. table.concat(shown.texts, ", "))
assert(shown.box.width == 147 and shown.icons[1].species == 32)
assert(shows("Lv.10") and shows("Ability unlocked!"))
for _=1,150 do
    frame()
    if shows("x1") then break end
end
assert(shows("x1") and not shows("Chain broken"), "expected x1, broken=" .. tostring(shows("Chain broken")))
assert(shows("Ability unlocked!"))
topics["chain.result"] = nil
for _=1,250 do
    if not topics["navdex.panel"] then break end
    frame()
end
assert(not topics["navdex.panel"], "expected closed panel, got " .. tostring(topics["navdex.panel"]))

-- A matching search includes both independent bonuses at the final tier.
topics["chain.state"], topics["shiny.charm"], bag[679] = "32 40", "679", 1
local stats = require("mods.ui-kit.chain").search(32, 50)
local hunt = {species=32, form=0, level=22, ability="First", search=50, stars=2, chain=stats}
require("view").banner(panel, {width=640, top=0}, hunt)
panel:show(true)
assert(shows("x40") and shows("1/431") and shows("First") and not shows("Don't run!"))

topics["chain.state"] = "32 1"
hunt.chain = require("mods.ui-kit.chain").search(32, 50)
require("view").banner(panel, {width=640, top=0}, hunt)
panel:show(true)
assert(not shows("x1") and shows("1/2048"))

-- The compact result also works without a chain and preserves the form.
require("view").result(panel, {width=640, top=0}, {species=32, form=1}, 65535)
panel:show(true)
assert(shown.box.width == 147 and shown.icons[1].form == 1 and shows("Lv.65535"))

-- Each reward starts exactly at its level.
local rolls = require("rolls")
local function many(level, n)
    levels.decode(level == 0 and "" or ("<c2BI2I2"):pack("N1", 1, 16, level))
    local best, hidden, shiny = true, 0, 0
    for _ = 1, n do
        local r = rolls.create(list[1], 5)
        local top = false
        for _, iv in ipairs(r.traits.ivs) do assert(iv >= 0 and iv <= 31) top = top or iv == 31 end
        best = best and top
        if r.traits.ability == 3 then hidden = hidden + 1 end
        if r.traits.shiny then shiny = shiny + 1 end
        assert(r.ability == ({"First", "Second", "Hidden"})[r.traits.ability])
    end
    return best, hidden, shiny
end
local best, hidden, shiny = many(29, 500)
assert(not best and hidden == 0 and shiny == 0)
best, hidden = many(30, 500) assert(best and hidden == 0)
best, hidden, shiny = many(49, 4000)
assert(best and hidden > 600 and hidden < 1000 and shiny == 0)
local real = math.random
math.random = function(a, b) if a == 8192 and not b then return 1 end if b then return real(a, b) end return real(a) end
assert(select(3, many(49, 10)) == 0 and select(3, many(50, 10)) == 10)
math.random = real
assert(rolls.stars({31,31,31,31,31,31}) == 3 and rolls.stars({0,0,0,0,0,0}) == 1)

-- Levels survive the save. Unreadable data is kept, not overwritten.
levels.decode("") levels.gain(300) levels.gain(300) levels.gain(5)
for _ = 1, 8 do levels.gain(5) end
local _, reward = levels.gain(5)
assert(reward.level == 10 and levels.next(10).level == 20 and not levels.next(50))
local bytes = levels.encode()
levels.decode("") assert(levels.get(5) == 0)
assert(levels.decode(bytes) and levels.get(300) == 2 and levels.get(5) == 10)
saved = "X9broken"
emit("save.load") emit("save.begin")
assert(saved == "X9broken")
print("NavDex: item, lists, search, escape, campaign zones, rewards and save OK")
