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


function fx.radialLight(spec)
    if not spec then return G.SetRadialLight(0, 0, 0, "") end
    local opacity = spec.opacity or 205
    assert(math.type(opacity) == "integer" and opacity >= 0 and opacity <= 255, "invalid opacity")
    local ramp = {}
    for i = 0, 256 do
        local t = i / 256
        if spec.smooth ~= false then t = t * t * (3 - 2 * t) end
        if spec.glow then t = 1 - t end
        ramp[i+1] = string.char(floor(floor(t * 256) * opacity / 256))
    end
    return G.SetRadialLight(spec.radius, spec.radius + spec.falloff, spec.edge, table.concat(ramp), spec.offsetX, spec.offsetY)
end

-- Export the full range. An earlier mod may have a longer approach.
function fx.doors(spec)
    local near = floor(spec.openAt * 256 + .5)
    local far = floor(spec.closedAt * 256 + .5)
    assert(near >= 0 and near < far and far <= 4096, "expected 0 <= openAt < closedAt <= 16")
    assert(math.type(spec.travel) == "integer" and spec.travel >= 0 and spec.travel <= 4096,
        "expected door travel 0..4096")
    local samples = {}
    for d = 0, far do
        local t = math.min(1, math.max(0, (far - d) / (far - near)))
        if spec.smooth then t = t * t * (3 - 2 * t) end
        samples[d] = floor(t * spec.travel + .5)
    end
    for d = far + 1, 4096 do samples[d] = 0 end
    Mod.ExportTable("door_travel", samples)
end

function fx.current(spec)
    return G.SetWaterCurrent(spec.x, spec.z, spec.width, spec.height, spec.dir,
        spec.period or 4, spec.sheetWidth or 32, spec.sheetHeight or 16)
end

-- Map idle callback. Advance only when drawn, independently of gameplay RNG.
function fx.particles(spec)
    local count = spec.count
    assert(count >= 1 and count <= 128 and count % 1 == 0, "expected 1..128 particles")
    local t, commands = 0, {}
    return function()
        if not G.FieldOverlay then return end
        t = t + 1
        for i = 1, count do
            local phase = i * 2.4 + t * .035
            local depth = .6 + (i % 5) * .15
            local x = (i * 149 + t * spec.dx * depth + 6 * sin(phase)) % 396 - 6
            local y = (i * 83 + t * spec.dy * depth + 3 * cos(phase)) % 228 - 6
            local alpha = 115 + 85 * sin(phase + i)
            local size = depth > 1 and 2 or 1
            local offset = (i-1)*2
            commands[offset+1] = string.pack("<i2i2I2I2>I3B", floor(x)-1, floor(y)-1,
                size+2, size+2, spec.color, floor(alpha*.2))
            commands[offset+2] = string.pack("<i2i2I2I2>I3B", floor(x), floor(y),
                size, size, spec.color, floor(alpha))
        end
        G.FieldOverlay(table.concat(commands), true)
    end
end

return fx --[[@as FieldEffects]]
