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

-- Ambient particles tied to the ground. Each shape draws one particle from its
-- screen position, a slow phase, its opacity and its color.
local shapes = {}

-- A petal turning on itself, seen flat, tilted, then edge on.
function shapes.petal(rect, x, y, phase, a, color)
    local side = floor(phase * 2.2) % 4
    if side == 0 then rect(x,y,4,2,color,a) rect(x+1,y,2,1,0xffffff,a*.45)
    elseif side == 1 then rect(x,y,3,2,color,a) rect(x+2,y+2,1,1,color,a*.7)
    elseif side == 2 then rect(x+1,y,2,3,color,a*.9)
    else rect(x,y+1,3,2,color,a) rect(x+2,y,2,1,color,a*.8) end
end

function shapes.leaf(rect, x, y, phase, a, color)
    local side = floor(phase * 1.7) % 4
    if side == 0 then rect(x,y+1,5,1,color,a) rect(x+1,y,3,3,color,a*.8)
    elseif side == 1 then rect(x,y,3,2,color,a) rect(x+1,y+1,3,2,color,a*.8)
    elseif side == 2 then rect(x+1,y,2,4,color,a*.9)
    else rect(x+1,y,3,2,color,a) rect(x,y+1,3,2,color,a*.8) end
end

-- Lit for half of its cycle. The halo keeps the light readable on dark grass.
function shapes.firefly(rect, x, y, phase, a, color)
    local glow = sin(phase * 1.6)
    if glow <= 0 then return end
    a = a * glow
    rect(x-3,y-2,7,5,color,a*.1)
    rect(x-2,y-3,5,7,color,a*.1)
    rect(x-1,y-1,3,3,color,a*.45)
    rect(x,y,1,1,0xffffe0,a)
end

function shapes.mote(rect, x, y, phase, a, color)
    a = a * (.55 + .45 * sin(phase))
    rect(x-1,y-1,3,3,color,a*.2)
    rect(x,y,1,1,color,a)
end

-- A round flake. One in three is a smaller one further away.
function shapes.snow(rect, x, y, phase, a, color, seed)
    if seed % 3 == 0 then rect(x,y,2,1,color,a*.8) return end
    rect(x-1,y,4,2,color,a*.6)
    rect(x,y-1,2,4,color,a*.6)
    rect(x,y,2,2,color,a)
end

-- Flickers between its color and white heat. One in three is a larger cinder.
function shapes.ember(rect, x, y, phase, a, color, seed)
    local heat = .5 + .5*sin(phase*3.1)
    local w = seed % 3 == 0 and 3 or 2
    a = a * (.65 + .35*sin(phase*.9))
    rect(x-2,y-1,w+4,w+2,color,a*.16)
    rect(x-1,y-2,w+2,w+4,color,a*.16)
    rect(x,y,w,w,color,a)
    rect(x+w-2,y,1,1,0xfff0b0,a*heat)
end

-- A grain stretched by its speed, with a fading tail.
function shapes.sand(rect, x, y, phase, a, color, seed)
    local w = 6 + seed % 5 * 2
    a = a * (.65 + .35*sin(phase))
    rect(x,y,w,1,color,a*.35)
    rect(x+w//2,y,w - w//2,1,color,a*.5)
    rect(x+w-1,y,2,seed % 4 == 0 and 2 or 1,color,a)
end

-- A slow bank with soft edges: thin layers add up toward its middle.
function shapes.mist(rect, x, y, phase, a, color, seed)
    a = a * (.55 + .45*sin(phase*.5)) * .07
    local w = 44 + seed % 4 * 12
    for i = 0, 4 do rect(x-24 + i*5,y-6 + i,w - i*10,13 - i*2,color,a) end
end

-- Spring hours of the native lighting table: the night light starts at 20.
local function night()
    local hour = G.ClockHour and G.ClockHour()
    return hour ~= nil and (hour >= 20 or hour < 5)
end

-- Map idle callback for several layers. The area repeats around the camera, and
-- tileX and tileZ are the screen size of one ground tile, so particles stay in
-- place in the world while the player walks. A layer with a `where` shows only
-- while it accepts the tile at the center of the view, and fades at its border.
local areaX, areaY, tileX, tileZ = 420, 252, 20, 15
function fx.ambient(layers)
    assert(#layers >= 1, "expected a layer")
    local total = 0
    for _, layer in ipairs(layers) do
        assert(shapes[layer.shape], "unknown shape " .. tostring(layer.shape))
        assert(math.type(layer.count) == "integer" and layer.count >= 1, "expected a particle count")
        assert(#layer.colors >= 1, "expected a color")
        assert(not layer.time or layer.time == "day" or layer.time == "night", "expected day or night")
        total = total + layer.count
    end
    assert(total <= 128, "expected at most 128 particles")
    local shown = {}
    local t, fade, dark, look, last, camera = 0, 0, false, false, nil, {fineX=0, fineZ=0}
    return function()
        if not G.FieldOverlay then return end
        local fresh = false
        if t % 60 == 0 then dark, look = night(), G.LookShown ~= nil and G.LookShown() end
        t = t + 1
        -- Dialogue and battles stop the callback. Ease back in afterwards.
        local now = G.TicksMs and G.TicksMs()
        if now and (not last or now - last > 500) then fade, fresh = 0, true end
        last, fade = now, math.min(1, fade + 1/45)
        camera = G.GetCameraTarget and G.GetCameraTarget() or camera
        local commands = {}
        local function rect(x,y,w,h,color,alpha)
            if alpha >= 1 then
                commands[#commands+1] = string.pack("<i2i2I2I2>I3B", floor(x), floor(y), w, h,
                    color, math.min(255, floor(alpha)))
            end
        end
        -- Two slow waves: a breeze that swells and drops but never turns back.
        local wind = t + 38*sin(t*.012) + 14*sin(t*.027)
        for n, layer in ipairs(layers) do
            local there = (not layer.time or (layer.time == "night") == dark)
                and not (look and layer.shape == "mist")    -- the look has a mist of its own
                and (not layer.where or layer.where(camera.fineX, camera.fineZ))
            local level = there and 1 or 0
            if not fresh and shown[n] then
                level = shown[n] + math.max(-1/90, math.min(1/90, level - shown[n]))
            end
            shown[n] = level
            if level > 0 then
                local sway = layer.sway or 6
                for i = 1, layer.count do
                    local seed = i*7 + n*31
                    local depth = .85 + (seed % 5)*.1
                    local phase = seed*2.4 + t*.035
                    local x = seed*149 + wind*(layer.dx or 0)*depth + sway*sin(phase*.7)
                        - camera.fineX*tileX*depth
                    local y = seed*83 + t*(layer.dy or 0)*depth + sway*.5*cos(phase)
                        - camera.fineZ*tileZ*depth
                    shapes[layer.shape](rect, x % areaX - 18, y % areaY - 18, phase,
                        (layer.alpha or 200)*fade*level, layer.colors[seed % #layer.colors + 1], seed)
                end
            end
        end
        G.FieldOverlay(table.concat(commands), true)
    end
end

return fx --[[@as FieldEffects]]
