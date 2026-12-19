local Q = Mod.Quest()

-- Keep the kanto-lab namespace and its compact wire format.
Q.state({
    fields = {
        metChen = "boolean", starterChoice1g = "number",
        blueBattleCompleted = "boolean", chenParcel = "string",
    },
    decode = function(saved)
        local intro, lab = saved:match("^([012]):(.*)$")
        if not intro then intro, lab = saved ~= "" and "1" or "0", saved end
        local parcel = (lab == "carrying" or lab == "delivered") and lab or nil
        return {
            metChen = intro == "2" or lab ~= "",
            starterChoice1g = tonumber(lab),
            chenParcel = parcel,
            blueBattleCompleted = lab == "done" or lab == "waiting" or parcel ~= nil,
        }
    end,
    encode = function(state)
        local lab = state.chenParcel or (state.blueBattleCompleted and "done")
            or tostring(state.starterChoice1g or "")
        if lab ~= "" then return "1:" .. lab end
        return state.metChen and "2:" or "0:"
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
