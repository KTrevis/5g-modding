local L = require("campaign.kanto_text")
local Patrol = require("mods.actors.patrol")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
Q.map(509):onInteract(271, 115, function()
    Q.say(L("plant.power_plant_maintenance_notice_if_a"))
end)

local groundItem = require("systems.field.pickup")
local function pickup(key, x, z, id, label)
    groundItem(511, key, x, z, id, label)
end
pickup("plantHeal", 10, 42, 23, L("plant.a_full_restore"))
pickup("plantStone", 15, 27, 83, L("plant.a_thunder_stone"))
pickup("plantCandy", 32, 34, 50, L("plant.a_rare_candy"))
pickup("plantElixir", 49, 21, 40, L("plant.an_elixir"))
pickup("plantRope", 23, 21, 78, L("plant.an_escape_rope"))

local lighting = require("systems.field.field_lighting")
local kit = require("mods.cutscene-kit.cutscene")

-- Keep the real item actor until the reveal. Turn the Pokémon in place
-- so neither the collision tile nor the approach direction changes.
local function reveal(actor, x, z, species)
    local player = G.GetPlayer().position
    local dx, dz = player.x-x, player.z-z
    local dir = dx < 0 and 2 or dx > 0 and 3 or dz < 0 and 0 or 1
    local wild
    lighting.shot(x, z, 12, function(camera, light)
        G.PlaySound(1351)
        kit.animate(84, function(t)
            if t == 24 and actor:Despawn() then
                G.PlaySound(1710)
                wild = Patrol.SpawnNPC {id="plantReveal", zone=511, sprite=4097+species,
                    x=x, z=z, dir=dir ~ 1}
            end
            if t == 32 and wild then wild:Face(dir < 2 and 3 or 1) end
            if t == 40 then
                if wild then wild:Face(dir) end
                G.PlayCry(species)
            end
            if t % 2 == 0 then
                local power = math.min(1, t/24, (84-t)/32)
                light(t >= 24 and t < 32 and 0xffeaaa or 0x12213c, 28, math.floor(108*power))
            end
            if t == 72 and camera then camera.pan(player.x, player.z, 12) end
        end)
    end)
    return wild
end

local function encounter(key, x, z, species, level)
    local refresh
    refresh = actors.place {zone = 511, id = key, sprite = 110, x = x, z = z, dir = 1,
        when = function() return not state[key] end,
        talk = function(actor)
            local wild = reveal(actor, x, z, species)
            local result = Q.wildBattle(species, level)
            if wild then wild:Despawn() end
            if result == G.OUTCOME_WIN or result == G.OUTCOME_CAUGHT or result == G.OUTCOME_FLED then
                state[key] = true
            end
            refresh()
        end}
end

encounter("plantBall1", 14, 42, 100, 40)
encounter("plantBall2", 10, 36, 100, 40)
encounter("plantBall3", 23, 31, 100, 40)
encounter("plantBall4", 34, 41, 101, 34)
encounter("plantBall5", 48, 34, 100, 40)
encounter("plantBall6", 53, 32, 100, 40)
encounter("plantBall7", 44, 21, 101, 34)
encounter("plantBall8", 32, 20, 100, 40)

local function blackout(actor)
    local target, player = actor:Inspect(), G.GetPlayer().position
    lighting.shot(target.x, target.z, 18, function(camera, light)
        G.PlaySound(1710)
        kit.animate(124, function(t)
            -- Each discharge briefly lights the room. Keep the bird visible
            -- through the power failure, then open the light with its cry.
            if t == 36 or t == 72 then G.PlaySound(1710) end
            if t == 80 then G.PlayCry(145) end
            if t % 2 == 0 then
                local power = math.min(1, t/32, (124-t)/44)
                local age = t >= 72 and t-72 or t-36
                if age >= 0 and age < 10 then
                    light(0xffe88a, 18, 146-age*14)
                else
                    light(0x040a24, math.floor(18+88*(1-power)), math.floor(210*power))
                end
            end
            if t == 106 and camera then camera.pan(player.x, player.z, 18) end
        end)
    end)
end

require("quests.legendary") {
    zone = 511, id = "plantZapdos", sprite = 4242, x = 12, z = 15,
    species = 145, level = 50, flag = "plantZapdos",
    prompt = L("plant.lightning_runs_between_its_wings_approa"),
    intro = blackout,
}
