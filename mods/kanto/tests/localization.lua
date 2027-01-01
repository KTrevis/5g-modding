-- Run from the repository root with lua mods/kanto/tests/localization.lua.
local base = require("mods.kanto.tests.support.strings")
local translations = {
    ["intro.1_yo_2_gramps_isnt_around"] = "{2}, where is Gramps? — {1}",
    ["vs_leaders.brock"] = "Stone",
    ["elite_four.lorelei"] = "Frost",
    ["town.428"] = "Test Town",
    ["sevii_west.name.Amara"] = "Alix",
}
Mod = {GetString = function(key) return translations[key] or base(key) end}
local L = dofile("mods/kanto/campaign/kanto_text.lua")
assert(L("intro.1_yo_2_gramps_isnt_around", "Blue", "A%{1}") == "A%{1}, where is Gramps? — Blue")
assert(L("parcel.you_delivered_oaks_parcel") == "You delivered Oak's Parcel.")
assert(L("vs_view.beaten_1_8", 3) == "Beaten 3/8")

-- A missing translation must not interrupt zone setup or a badge scene.
local lookup = Mod.GetString
Mod.GetString = function() return nil end
local missing = dofile("mods/kanto/campaign/kanto_text.lua")
assert(missing("passages.theres_no_room_in_your_bag", "Potion") == "passages.theres_no_room_in_your_bag")
Mod.GetString = lookup
assert(L("pewter.1_received_the_boulder_badge", "A%{2}") == "A%{2} received the Boulder Badge!")
assert(L("passages.theres_no_room_in_your_bag", "Full Restore") == "There's no room in your Bag for the Full Restore.")

-- Register translated names with the same actor IDs and persistent fields.
package.loaded["campaign.kanto_text"] = L
dofile("mods/kanto/tests/campaign.lua")
assert(require("campaign.region").towns[1].name == "Test Town")
local brock = require("systems.trainers.vs_leaders")[1]
assert(brock.id == "vs-brock" and brock.name == "Stone")
