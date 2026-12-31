-- Plan coordinates are model pivots. A door can have several moving faces,
-- and each tile in the opening uses the same lock and interaction.
local G, Q = Mod.Game, require("mods.scenario-kit.quest")
local kit = require("mods.puzzle-kit.puzzle")
local puzzle = kit.bind(Q, require("characters.actors").onEnter)
local cutscene = require("mods.cutscene-kit.cutscene")
local onEnd = require("mods.scenario-kit.scene").onEnd

return function(spec)
    local x, z = spec.x, spec.z
    local function closed()
        return not Q.data[spec.key] and not (spec.cleared and Q.data[spec.cleared])
    end
    local function move(from, to)
        for _, panel in ipairs(spec.panels) do
            local px, pz, dx, dz = table.unpack(panel)
            -- Hide the leaf completely once inside the wall. A low partition
            -- would otherwise expose the top of the retracted model.
            local endZ = to == 1 and pz+64 or pz+dz*to
            G.MoveProp(px+dx*from, pz+dz*from, px+dx*to, endZ)
        end
    end
    local leaves = {}
    for i=1,spec.width or 1 do
        leaves[i] = puzzle.gate(spec.zone, x+i-1, z, closed, i==1 and move, spec.inspect)
    end
    if spec.back then
        local back = spec.back
        leaves[#leaves+1] = puzzle.gate(spec.zone, back.x, back.z, closed, nil, back.inspect)
    end
    if spec.reader then
        Q.map(spec.zone):onInteract(spec.reader[1], spec.reader[2], spec.inspect, closed)
    end
    return function()
        if not closed() then return end
        local player = spec.focus and Q.player:position()
        local camera = player and cutscene.camera(x, z, 18, onEnd)
        if not spec.silentLatch then G.PlaySound(1367) end
        cutscene.wait(camera and 40 or 10)
        G.PlaySound(1365)
        Q.data[spec.key] = true
        kit.slide(leaves, 24, cutscene.animate)
        if spec.focus then G.PlaySound(1370) end
        if camera then
            cutscene.wait(12)
            camera.pan(player.x, player.z, 18)
            cutscene.wait(28)
            camera.release()
        end
    end
end
