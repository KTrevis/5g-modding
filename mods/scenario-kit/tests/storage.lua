-- Two unrelated features can use the same local field name.
Mod = {Session={}}
local storage = require("mods.scenario-kit.storage")
local visited = {fields={count="number", open="boolean"}, defaults={count=0, open=true}}
local fish = {fields={count="number", label="string"}, version=1}
local both = storage({map=visited, fishing=fish})
local fresh = both.decode("")
assert(fresh["map.count"] == 0 and fresh["map.open"] and not fresh["fishing.count"])
fresh["fishing.count"], fresh["fishing.label"], fresh["map.open"] = 7, "a\0b", false
local raw = both.encode(fresh)
local unversioned = storage({fishing={fields=fish.fields}})
assert(not pcall(unversioned.decode, raw))
assert(not raw:find("_qLayout") and not raw:find("_qExtra"))
local disabled = storage({map=visited})
local saved = disabled.decode(raw)
assert(not saved["fishing.count"] and saved["map.open"] == false)
saved["map.count"] = 3
local back = both.decode(disabled.encode(saved))
assert(back["fishing.count"] == 7 and back["fishing.label"] == "a\0b" and back["map.count"] == 3)
local calls = 0
fish.version = 2
fish.migrate = function(data, old)
    calls = calls + 1
    assert(old == 1)
    data.count = data.count + 1
end
local upgraded = storage({map=visited, fishing=fish})
local moved = upgraded.decode(raw)
assert(moved["fishing.count"] == 8 and calls == 1)
assert(upgraded.decode(upgraded.encode(moved))["fishing.count"] == 8 and calls == 1)
assert(not pcall(both.decode, upgraded.encode(moved)))
-- A change to the set of fields may happen before the next disk write.
Mod.Session = moved
moved._questLoaded, moved["fishing.count"] = true, 11
local mapOnly = storage({map=visited})
assert(not Mod.Session["fishing.count"])
local interim = mapOnly.encode(Mod.Session)
storage({map=visited, fishing=fish})
assert(Mod.Session["fishing.count"] == 11 and calls == 1)
assert(upgraded.decode(interim)["fishing.count"] == 11)
Mod.Session = {}
local flat = {flat=true, fields={won="boolean"}}
assert(not pcall(storage, {a=flat, b=flat}))
assert(not pcall(storage, {a={fields={won="boolean"}, defaults={won=1}}}))
local original = storage({a=flat}, function(bytes) return {won=bytes=="yes"} end)
assert(original.decode("yes").won)
assert(original.encode(original.decode("yes")) == "Q1" .. string.pack("<s2s2","won","true"))
assert(not pcall(original.decode,"Q1\1"))
print("Save domains OK")
