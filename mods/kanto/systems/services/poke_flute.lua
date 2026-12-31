local G = Mod.Game
local kit = require("mods.cutscene-kit.cutscene")
local scene = require("mods.scenario-kit.scene")
local retry = require("systems.field.scene_retry")(30)
local flute = 2104 -- HGSS radio, SEQ_GS_HUE

return function(actor, x, z)
    local facing, zone = G.GetPlayerFacing(), G.Zone()
    local previous = G.FieldMusic()
    local playing = previous and retry(G.ChangeMusic, flute, 10, 0)
    scene.onEnd(function()
        if playing and G.Zone() == zone then G.ChangeMusic(previous, 4, 0) end
    end)
    local camera = kit.camera(x, z, 22, scene.onEnd)
    -- Stand up, look for the sound, then turn to the player. Keep the whole
    -- sleeping footprint occupied until the battle takes over. It lies
    -- asleep to the north, so face the camera instead.
    kit.wait(112)
    actor:Face(facing == 2 and 2 or 3)
    kit.wait(34)
    actor:Face(facing == 3 and 3 or 2)
    kit.wait(28)
    if facing then actor:Face(facing == 1 and 1 or facing ~ 1) end
    actor:Alert()
    kit.wait(32)
    G.PlayCry(143)
    if playing and retry(G.ChangeMusic, previous, 16, 120) then playing = false end
    kit.wait(42)
    if camera then camera.release() end
end
