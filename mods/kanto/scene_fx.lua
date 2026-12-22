-- Transient effects over the live field. No sprites, flags or RNG state survive a scene.
local G = Mod.Game
local fx = {}
local floor, sin, cos, tau = math.floor, math.sin, math.cos, 2 * math.pi

-- Call draw(t, rect) once per game tick. Rectangles are in 384x216 screen units.
function fx.run(frames, draw)
    if not G.FieldOverlay then return false end
    for t = 1, frames do
        local commands = {}
        local function rect(x,y,w,h,color,alpha)
            if w < 1 or h < 1 or (alpha and alpha < 1) then return end
            commands[#commands+1] = string.pack("<i2i2I2I2>I3B", floor(x+.5), floor(y+.5),
                floor(w), floor(h), color, math.min(255, floor(alpha or 255)))
        end
        draw(t, rect)
        G.FieldOverlay(table.concat(commands))
        coroutine.yield()
    end
    G.FieldOverlay("")
    return true
end

function fx.star(rect,x,y,r,color,a)
    rect(x-r,y,2*r+1,1,color,a)
    rect(x,y-r,1,2*r+1,color,a)
    rect(x-1,y-1,3,3,0xffffff,a*.8)
end

function fx.ring(rect,x,y,r,ratio,color,a)
    for i=0,47 do
        local angle = i*tau/48
        rect(x+r*cos(angle),y+r*ratio*sin(angle),2,1,color,a)
    end
end

local function restore(t,rect,x,y)
    local k = math.abs(t-40)
    rect(-256,0,896,216,0x073553,math.min(80,4*t,3*(84-t)))
    rect(-256,0,896,216,0xe2fff8,225-k*17)
    local radius = 4 + k*.95
    for i=1,16 do
        local angle = i*tau/16 + t*.056
        local r = radius*(1+(i%3)*.33)
        local alpha = math.min(t*9, (84-t)*9, 220)
        local px,py = x+r*cos(angle), y+r*.82*sin(angle)
        if i%3==0 then fx.star(rect,px,py,2,0xffffbf,alpha)
        else rect(px,py,2,2,0x6ef8ee,alpha) end
    end
    if t<40 then
        fx.ring(rect,x,y+18-t,19,.25,0x95fff7,math.min(t*12,200))
    else
        fx.ring(rect,x,y+14,(t-40)*1.6,.32,0xc0fff5,220-5*(t-40))
    end
end

local function wake(t,rect,x,y)
    if t < 40 then
        for i=0,1 do
            local u = (t + 17*i)%34
            local px,py = x+15+sin(u*.12)*7,y-13-u*.6
            local a = math.min(230,u*24,(34-u)*24,(40-t)*24)
            for _,off in ipairs({1,0}) do
                local c = off==0 and 0xf6faff or 0x20346f
                rect(px,py+off,6,2,c,a)
                for j=1,4 do rect(px+5-j,py+j+off,2,2,c,a) end
                rect(px,py+5+off,6,2,c,a)
            end
        end
    else
        local u = t-40
        for i=0,10 do
            local angle = math.pi+i*math.pi/10
            local r = 18+math.min(18,u)
            for j=0,6 do
                rect(x+cos(angle)*(r+j),y+sin(angle)*(r+j),2,2,
                    j<4 and 0xffc552 or 0xfff8ca,255-u*9)
            end
        end
        fx.ring(rect,x,y+18,10+u*1.35,.27,0xffefcf,215-u*5)
    end
end

local effects = {restore=restore, wake=wake}
function fx.play(kind, species, x, y, onFlash)
    local effect = assert(effects[kind])
    local function reveal()
        if onFlash then onFlash() end
        if G.PlayCry and species then G.PlayCry(species) end
    end
    if not fx.run(84, function(t,rect)
        if t==40 then reveal() end
        effect(t,rect,x or 192,y or 96)
    end) then reveal() end
end

return fx
