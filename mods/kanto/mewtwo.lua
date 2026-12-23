local Q, G, fx = require("mods.scenario-kit.quest"), Mod.Game, require("scene_fx")
local sin, cos, min = math.sin, math.cos, math.min
local onEnd = require("mods.scenario-kit.scene").onEnd

local function awakening(actor)
    local target = actor:Inspect()
    local player = G.GetPlayer().position
    fx.shot({
        frames=144, onEnd=onEnd, sound=1461, -- Hypnosis
        focus={x=target.x, z=target.z, frames=18},
        back=player and {x=player.x, z=player.z, at=126},
        cues={[54]=function() G.PlaySound(1462) end, [94]=function() G.PlayCry(150) end},
    }, function(t, rect)
        local x, y = 192, 96
        local power = min(1, t/48, (144-t)/50)
        rect(-256,0,896,216,0x170933,72*power)
        -- Close the darkness around the island, then release it with the cry.
        for layer = 1, 4 do
            local radius = 158*(1-power)+24+layer*11
            for i = 0, 35 do
                local dy = (6*i-y)/radius
                local width = radius*math.sqrt(math.max(0,1-dy*dy))
                rect(-256,6*i,448-width,6,0x100525,72*power)
                rect(x+width,6*i,448-width,6,0x100525,72*power)
            end
        end
        if t < 94 then
            local pull = (94-t)/94
            for i = 1, 28 do
                local angle = i*2.4 + t*.025 + t*t*.00036
                local r = 9 + (30+i%7*17)*pull
                local px, py = x+cos(angle)*r, y+sin(angle)*r*.76
                if i%4 == 0 then fx.star(rect,px,py,3,0xf6cbff,240*power)
                else rect(px,py,2,2,0xc485ff,220*power) end
            end
            for i = 0, 1 do
                local phase = (t+23*i)%46
                fx.ring(rect,x,y+19-phase,22+5*sin(phase*.1),.29,0xf0acff,
                    min(215*power,phase*18,(46-phase)*18))
            end
        else
            local age = t-94
            rect(-256,0,896,216,0xf4ddff,210-age*13)
            for i = 0, 2 do
                local r = 8+age*5-i*21
                if r > 0 then fx.ring(rect,x,y,r,.8,0xe5a7ff,230*power) end
            end
        end
    end)
end

local P = require("mods.progression-kit.progression")
require("legendary") {
    zone = 765, id = "mewtwo", sprite = 4247, x = 19, z = 17,
    species = 150, level = 70, flag = "beatMewtwo",
    unlocked = P.define("cerulean.mewtwo", {P.flag(Q.data, "leagueChampion", "Enter the Hall of Fame")}),
    intro = awakening,
    prompt = "The water is perfectly still. A voice echoes in your head. Face Mewtwo?",
}
