-- Center the native field light on the camera target. Release both before
-- the next dialogue or battle and on interruption, including map changes.
local effects = require("mods.visual-effects.field")
local kit = require("mods.cutscene-kit.cutscene")
local scene = require("mods.scenario-kit.scene")
local G = Mod.Game
local lighting = {}

function lighting.shot(x, z, frames, play)
    local camera = kit.camera(x, z, frames, scene.onEnd)
    local active = false
    local function clear()
        if active then effects.radialLight() active=false end
    end
    local function light(tint, radius, opacity)
        if not camera then return end
        effects.radialLight{radius=radius, falloff=86, edge=tint, opacity=opacity}
        active=true
    end
    local function glow(tint, radius, falloff, opacity, x, y)
        if not camera then return end
        effects.radialLight{radius=radius, falloff=falloff, edge=tint, opacity=opacity,
            glow=true, offsetX=x, offsetY=y}
        active=true
    end
    scene.onEnd(clear)
    play(camera,light,glow)
    clear()
    if camera then camera.release() end
end

function lighting.bird(spec)
    return function(actor)
        local bird, player = actor:Inspect(), G.GetPlayer().position
        lighting.shot(bird.x, bird.z, spec.pan, function(camera, light)
            G.PlaySound(spec.sound)
            kit.animate(126, function(t)
                local age=t-spec.cry
                if age==0 then G.PlayCry(spec.species) end
                -- Close in on the bird, then let its call push the light out.
                if t%2==0 then
                    local peak=math.min(1, t/spec.cry, (126-t)/48)
                    local radius=math.floor(22+84*(1-peak))
                    local tint=age>=0 and age<10 and spec.flare or spec.tint
                    light(tint,radius,math.floor(peak*158))
                end
                if camera and player and t==126-spec.pan then
                    camera.pan(player.x,player.z,spec.pan)
                end
            end)
        end)
    end
end

return lighting
