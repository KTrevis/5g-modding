-- Keep the existing kanto-lab keys on disk. A feature can be omitted
-- from this list without discarding its records on the next save.
local storage = require("mods.scenario-kit.storage")
local spaces = {}
for _, name in ipairs({
    "prologue", "league", "rivals", "pallet", "forest", "pewter", "travel",
    "bridges", "cycling", "safari", "fuchsia",
    "blaine", "route23", "viridian_gym",
    "sabrina", "silph", "saffron", "silph_office",
    "tower_floors", "tower_fuji",
    "eon", "moon", "cerulean", "cerulean_cave", "cape",
    "passages", "ship", "harbor", "vermilion",
    "mansion", "island",
    "detour", "east", "tunnel", "plant", "seafoam", "victory",
    "west", "garden", "celadon", "hideout",
    "sevii", "sevii_west", "sevii_east", "sevii_north", "sevii_tower", "sevii_lostelle", "sevii_ember", "sevii_tutors", "sevii_sapphire", "sevii_ruins", "sevii_resort", "mt_silver", "route_extras", "exploration",
}) do
    spaces[name] = {flat=true, fields=require("campaign.fields." .. name .. "_fields")}
end

local editorFields = {}
require("characters.editor_actors").declare(editorFields)
spaces.editor = {flat=true, fields=editorFields}

local function legacy(saved)
    local intro, lab = saved:match("^([012]):(.*)$")
    if not intro then intro, lab = saved ~= "" and "1" or "0", saved end
    assert(lab == "" or lab:match("^[123]$") or lab == "done" or lab == "waiting"
        or lab == "carrying" or lab == "delivered", "unknown Kanto save format")
    local parcel = (lab == "carrying" or lab == "delivered") and lab or nil
    return {
        metChen = intro == "2" or lab ~= "",
        starterChoice1g = tonumber(lab),
        chenParcel = parcel,
        blueBattleCompleted = lab == "done" or lab == "waiting" or parcel ~= nil,
    }
end

return storage(spaces, legacy)
