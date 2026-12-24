local Patrol = require("mods.actors.patrol")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("actors")
Q.map(509):onInteract(271, 115, function()
    Q.say("Power Plant - Maintenance notice: If a capsule starts humming, step back!")
end)

local groundItem = require("pickup")
local function pickup(key, x, z, id, label)
    groundItem(511, key, x, z, id, label)
end
pickup("plantHeal", 10, 42, 23, "a Full Restore")
pickup("plantStone", 15, 27, 83, "a Thunder Stone")
pickup("plantCandy", 32, 34, 50, "a Rare Candy")
pickup("plantElixir", 49, 21, 40, "an Elixir")
pickup("plantRope", 23, 21, 78, "an Escape Rope")

local fx = require("scene_fx")
local onEnd = require("mods.scenario-kit.scene").onEnd

-- The disguise leaves its tile for a short arc. Never move a collision
-- object onto the player or let it block the way back after a knockout.
local function tumble(rect, x, y, angle)
    local sn, cs = math.sin(angle), math.cos(angle)
    for i = -4, 4 do
        for j = -4, 4 do
            local r = i*i+j*j
            if r <= 20 then
                local band = i*sn + j*cs
                local color = 0x251d28
                if r <= 12 and math.abs(band) > .6 then
                    color = band < 0 and 0xe83930 or 0xf3f4fc
                end
                rect(x+i,y+j,1,1,color)
            end
        end
    end
    rect(x-1,y-1,3,3,0x211c24)
    rect(x,y,1,1,0xffffff)
    rect(x-2,y-2,2,1,0xffdddd)
end

local function reveal(actor, x, z, species)
    local player = assert(G.GetPlayer().position, "missing player position")
    local dx, dz = player.x-x, player.z-z
    local dir = dx < 0 and 2 or dx > 0 and 3 or dz < 0 and 0 or 1
    local removed, wild
    fx.shot({
        frames=108, onEnd=onEnd, sound=1351,
        focus={x=x, z=z, frames=12},
        back={x=player.x, z=player.z, at=96},
        cues={[34]=function() G.PlaySound(1710) end, [65]=function() G.PlayCry(species) end},
    }, function(t, rect)
        if t == 14 then removed = actor:Despawn() end
        if t >= 14 and t < 57 and removed then
            local u = math.max(0, (t-34)/23)
            local hop = math.sin(u*math.pi)
            local jitter = t < 34 and 1.5*math.sin(t*.85) or 0
            local px, py = 192+jitter+dx*10*hop, 106+dz*8*hop
            rect(px-5,py+2,10,3,0x191128,95)
            tumble(rect,px,py-15*hop,2*math.pi*u+jitter*.33)
        end
        if t == 55 and removed then
            local sprite = species == 100 and 4197 or 4198
            wild = Patrol.SpawnNPC {id="plantReveal", zone=511, sprite=sprite, x=x, z=z, dir=dir}
        end
        if t >= 57 then
            local age = t-57
            rect(-256,0,896,216,0xfffadd,155-age*15)
            fx.star(rect,192,103,10,0xffffff,255-age*12)
            fx.ring(rect,192,109,6+age,.33,0xffdb53,210-age*10)
            for i = 1, 8 do
                local a, r = i*math.pi/4, 8+age*.9
                fx.star(rect,192+math.cos(a)*r,101+math.sin(a)*r,2,0xffff8c,240-age*10)
            end
        end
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

-- A stepped white core inside an amber glow. The changing kinks are
-- deterministic so the discharge never consumes encounter RNG.
local function arc(rect, x, y, dx, dy, phase, alpha)
    local steps = math.ceil(math.max(math.abs(dx), math.abs(dy)) / 2)
    for pass = 1, 2 do
        local glow = pass == 1
        local width = glow and 6 or 2
        local lastX, lastY = x, y
        for i = 1, steps do
            local u = i/steps
            local kink = math.sin(math.pi*u) * (8*math.sin(17*u+phase) + 3*math.sin(51*u-phase))
            local px, py = x+dx*u-dy*kink/(steps*2), y+dy*u+dx*kink/(steps*2)
            rect(math.min(px,lastX)-width/2,math.min(py,lastY)-width/2,
                width+math.abs(px-lastX),width+math.abs(py-lastY),
                glow and 0xffae08 or 0xffffce,glow and alpha*.42 or alpha)
            lastX, lastY = px, py
        end
    end
end

local function blackout(actor)
    local target, player = actor:Inspect(), G.GetPlayer().position
    fx.shot({
        frames=114, onEnd=onEnd, sound=1710, -- Thunder Shock
        focus={x=target.x, z=target.z, frames=18},
        back=player and {x=player.x, z=player.z, at=96},
        cues={
            [36]=function() G.PlaySound(1710) end,
            [64]=function() G.PlaySound(1710) end,
            [72]=function() G.PlayCry(145) end,
        },
    }, function(t, rect)
        local power = math.min(1,t/16,(102-t)/34)
        rect(-256,0,896,216,0x030921,212*power)
        if t < 18 then return end
        local phase = (t//4)*1.7
        local alpha = math.min(240,(t-18)*10,(78-t)*18)
        if alpha > 0 then
            for side = -1, 1, 2 do
                arc(rect,192+side*12,91,side*(t-12)*1.6,-40,phase+side,alpha)
                fx.star(rect,192+side*12,91,4,0xffed55,alpha)
            end
        end
        if t >= 64 then
            local age = t-64
            rect(-256,0,896,216,0xfff9cd,205-age*13)
            if age < 14 then arc(rect,192,89,13,-92,phase,255-age*12) end
            fx.ring(rect,192,108,10+age*3,.35,0xffef79,235-age*6)
            for i = 1, 16 do
                local a, r = i*math.pi/8, 15+age*(1+i%3)
                fx.star(rect,192+r*math.cos(a),96+r*math.sin(a),2,0xffdb37,245-age*6)
            end
        end
    end)
end

require("legendary") {
    zone = 511, id = "plantZapdos", sprite = 4242, x = 12, z = 15,
    species = 145, level = 50, flag = "plantZapdos",
    prompt = "Lightning runs between its wings. Approach the bird?",
    intro = blackout,
}
