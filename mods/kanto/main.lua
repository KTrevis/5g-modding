local state = Mod.Session

local function load(saved)
    -- Keep the old kanto-lab namespace. A starter implies Mom's intro is over.
    local intro, lab = saved:match("^([01]):(.*)$")
    if not intro then
        intro, lab = saved ~= "" and "1" or "0", saved
    end
    state.momIntroCompleted = intro == "1"
    state.starterChoice1g = tonumber(lab)
    state.chenParcel = (lab == "carrying" or lab == "delivered") and lab or nil
    state.blueBattleCompleted = lab == "done" or lab == "waiting" or state.chenParcel ~= nil
end

local function restore()
    load(Mod.Storage.Load() or "")
end

if state.blueBattleCompleted == nil then restore() end
Mod.On("save.load", restore)
Mod.On("game.new", function() load("") end)
Mod.On("save.begin", function()
    local intro = state.momIntroCompleted and "1" or "0"
    local lab = state.chenParcel or (state.blueBattleCompleted and "done")
        or tostring(state.starterChoice1g or "")
    Mod.Storage.Store(intro .. ":" .. lab)
end)

local Scene = require("scene")
require("intro")
local checkLab = require("lab")
local checkBag = require("parcel")
Mod.OnFrame(function()
    checkLab()
    checkBag()
    Scene.update()
end)
