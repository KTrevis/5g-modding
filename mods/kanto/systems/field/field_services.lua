-- Preserve the tagged IDs already recorded in Kanto saves. The house
-- is a fallback only. Visiting it must not replace the last nurse.
local centers = assert(Mod.ReadTable(require("campaign.region").centers))
local sites = {
    [0x8000] = {zone=centers[0], town=centers[-1], x=centers[-2], z=centers[-3],
        onVisit=false, nurse=false},
}
for zone, town in pairs(require("campaign.centers")) do
    assert(zone < 0x8000, "Center exceeds tagged checkpoint range")
    sites[0x8000 | zone] = {zone=zone, town=town, x=7, z=12, onVisit=true, nurse=true}
end
require("mods.adventure.checkpoints")(sites, 0x8000)

require("mods.adventure.rods")({
    native = require("data.items").superRod,
    members = assert(Mod.ReadTable("kanto_rods")),
    shortcuts = assert(Mod.ReadTable("kanto_shortcuts")),
    weights = assert(Mod.ReadTable("kanto_weights")),
    pick = require("mods.adventure.fishing"),
})

Mod.ExportTable("encounter_grace", assert(Mod.ReadTable("encounter_grace")))
Mod.ExportTable("field_margins", assert(Mod.ReadTable("field_margins")))

local L = require("campaign.kanto_text")
require("mods.adventure.repel")(function(same, name)
    name = name or L("repel.name")
    return same and L("repel.again", name) or L("repel.instead", name)
end)
Mod.Game.SetMoveReminder(true)

-- Only advertise a charm when the campaign registers one with Eidos.
local charm = Mod.ReadTable("shiny_charm")
if charm and charm[0] and Mod.Publish then Mod.Publish("shiny.charm", tostring(charm[0])) end
