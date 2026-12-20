local Q = Mod.Quest()

-- Upgrade the existing kanto-lab namespace to independent Q1 fields.
Q.state({
    fields = {
        metChen = "boolean", starterChoice1g = "number",
        blueBattleCompleted = "boolean", chenParcel = "string",
    },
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

-- Restore the regional catalog even for older saves with the National Dex.
Q.onReady(function()
    assert(Mod.Game.SetPokedexRegions({"kanto"}))
end)

require("intro")
require("starter")
require("blue")
require("parcel")
Q.register()
