-- Preserve the tagged IDs already recorded in Kanto saves. The house
-- is a fallback only. Visiting it must not replace the last nurse.
local centers = assert(Mod.ReadTable("kanto_centers"))
local sites = {
    [0x8000] = {zone=centers[0], town=centers[-1], x=centers[-2], z=centers[-3],
        onVisit=false, nurse=false},
}
for zone, town in pairs(centers) do
    if zone > 0 then
        sites[0x8000 | zone] = {zone=zone, town=town, x=7, z=12, onVisit=true, nurse=true}
    end
end
require("mods.adventure.checkpoints")(sites, 0x8000)

require("mods.adventure.rods")({
    native = require("items").superRod,
    members = assert(Mod.ReadTable("kanto_rods")),
    shortcuts = assert(Mod.ReadTable("kanto_shortcuts")),
    weights = assert(Mod.ReadTable("kanto_weights")),
    pick = require("mods.adventure.fishing"),
})

Mod.ExportTable("encounter_grace", assert(Mod.ReadTable("encounter_grace")))
require("mods.adventure.repel")()
Mod.Game.SetMoveReminder(true)
