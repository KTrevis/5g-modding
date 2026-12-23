local Q = Mod.Quest()

-- Upgrade the existing kanto-lab namespace to independent Q1 fields.
local fields = {
    beatMewtwo = "boolean", flyTowns = "number", kantoBadges = "number",
    -- Current League attempt and permanent Hall of Fame admission are independent.
    leagueStage = "number", leagueChampion = "boolean", leagueReturn = "boolean",
    oakBalls = "boolean", beatRoute22Early = "boolean", beatRoute22Final = "boolean",
    beatTowerRival = "boolean", beatGhostMarowak = "boolean",
    metChen = "boolean", starterChoice1g = "number",
    blueBattleCompleted = "boolean", chenParcel = "string",
    rivalName = "string", townMapReceived = "boolean", bedroomPotion = "boolean", pcPotions = "number", pcItems = "string", route1Potion = "boolean",
    viridianTreeCut = "boolean", viridianPotion = "boolean",
    forestAntidote = "boolean", forestPotion = "boolean", forestBall = "boolean",
    beatPewterTrainer = "boolean", beatBrock = "boolean", gotTM34 = "boolean",
}
for _, module in ipairs({
    "bridges_fields", "cycling_fields", "safari_fields", "fuchsia_fields",
    "blaine_fields", "route23_fields", "viridian_gym_fields",
    "sabrina_fields", "silph_fields", "saffron_fields", "silph_office_fields",
    "tower_floors_fields", "tower_fuji_fields",
    "moon_fields", "cerulean_fields", "cerulean_cave_fields", "cape_fields",
    "passages_fields", "ship_fields", "harbor_fields", "vermilion_fields",
    "mansion_fields", "island_fields",
    "detour_fields", "east_fields", "tunnel_fields", "plant_fields", "seafoam_fields", "victory_fields",
    "west_fields", "garden_fields", "celadon_fields", "hideout_fields",
}) do
    local group = require(module)
    for name, kind in pairs(group) do
        assert(not fields[name], "Duplicate Kanto save field: " .. name)
        fields[name] = kind
    end
end

local editor = require("editor_actors")
editor.declare(fields)

Q.state({
    fields = fields,
    migrate = function(saved)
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
    end,
})

local runningShoes = 0x963
Q.onReady(function()
    if Mod.Game.Flag(runningShoes) == 0 then Mod.Game.FlagSet(runningShoes, 1) end
end)

require("intro")
require("starter")
require("blue")
require("parcel")
require("viridian")
require("route22")
require("forest")
require("pewter")
require("moon")
require("cerulean")
require("cerulean_cave")
require("cape")
require("passages")
require("ship")
require("harbor")
require("vermilion")
require("detour")
require("east")
require("tunnel")
require("plant")
require("seafoam")
require("victory")
require("mewtwo")
require("mansion")
require("west")
require("garden")
require("celadon")
require("diploma")
require("hideout")
require("casino")
require("tower_entry")
require("tower_floors")
require("tower_fuji")
require("tower_scope")
require("silph")
require("silph_office")
require("saffron")
require("sabrina")
require("blaine")
require("route23")
require("plateau")
require("elite_four")
require("viridian_gym")
require("fuchsia")
require("bridges")
require("cycling")
require("safari")
require("rod_migration")
require("island")
require("champion")
require("hall_of_fame")
require("fly")
editor.place()
Q.register()
