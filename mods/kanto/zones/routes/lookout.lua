-- Only the 3D presentation changes. The player, NPC scheduler and event
-- triggers all stay in the gatehouse. Coordinates are outdoor matrix tiles.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local floor, sin, abs = math.floor, math.sin, math.abs
local views = {
    tower={496,272,167}, store={575,83,191}, pallet={428,48,259},
    sleep={524,268,256}, pier={524,263,239}, fish={524,273,217},
    road={539,31,242}, island={741,10,431}, swim={740,94,400},
    cave={521,176,271}, bird={741,44,432},
}

-- Index zero lets the map show through. The native icon and overworld
-- sprite layers are clipped by the same mask as the moving camera.
local palette = string.pack(">I3I3I3I3",0,0x091322,0x263855,0xffe9aa)..string.rep("\0",252*3)
local function subject(view,t,pan)
    local function sprite(id,w,x,y,dir)
        local kind = dir and 6+dir or (t//24)%2
        return string.pack("<BBI2i2i2I2I2",kind,w,id,floor(x-pan-w/2),floor(y-w/2),0,184)
    end
    local bob = 2*sin(t*.08)
    if view=="sleep" then return sprite(12566,76,196,83,0) end
    if view=="pier" then return sprite(63,40,192,96,3)..sprite(63,40,278,30,2) end
    if view=="cave" then return sprite(50,40,176,139+2*bob) end
    if view=="bird" then
        return sprite(40,40,155+14*sin(t*.012),126+bob,1)
            ..sprite(144,70,194+66*sin(t*.026),64+12*sin(t*.046))
    end
    if view=="fish" then
        return sprite(63,40,152,90,3)..sprite(129,32,262,123-20*math.max(0,sin(t*.08)))
    end
    if view=="island" then return sprite(86,40,256+16*sin(t*.033),136+bob) end
    if view=="swim" then
        return sprite(40,40,120+16*sin(t*.02),65+bob,3)..sprite(41,40,211,119-bob,1)
            ..sprite(40,40,263-17*sin(t*.02),73+bob,2)
    end
    if view=="road" then return sprite(62,40,172,40+(t*.6)%100,1)..sprite(61,40,222,72,2) end
    return sprite(16,34,192+64*sin(t*.033),50+6*sin(t*.063))
end

-- Two intersecting round fields of view with an enamel and brass rim.
local function lens(y)
    local dy=abs(46-y)
    local w=floor(math.sqrt(math.max(0,43^2-dy^2)))
    local function pad(c,n) return string.rep(string.char(c),n) end
    if dy>=46 then return pad(1,768) end
    local rim=floor(math.sqrt(44^2-math.min(44,dy)^2))
    local outer=floor(math.sqrt(46^2-dy^2))
    local edge=pad(1,66-outer)..pad(2,outer-rim)..pad(3,rim-w)
    local middle
    if w>=30 then
        middle=pad(0,60+2*w)
    else
        local trim=math.min(30,rim)
        local inner=pad(3,trim-w)..pad(2,math.min(30,outer)-trim)..pad(1,math.max(0,30-outer))
        middle=pad(0,2*w)..inner..inner:reverse()..pad(0,2*w)
    end
    local line=(edge..middle..edge:reverse()):gsub(".","%0%0")
    return line..line
end

local function mask()
    local rows={palette}
    for y=0,91 do rows[#rows+1]=lens(y) end
    rows[#rows+1]=string.rep("\1",384*32)
    return table.concat(rows)
end
local frame

return function(view,caption)
    if not G.PixelScreen then Q.say(caption) return end
    local target,zone,previous,t=assert(views[view]),G.Zone(),0xfff,0
    local labels = string.pack("<BBBBi2i2I2I2I2c34",3,1,0,3,180,198,0,216,310,caption)
        ..string.pack("<BBBBi2i2I2I2I2c34",4,1,0,0,355,198,0,216,28,"B")
    frame = frame or mask()
    G.PlaySound(1351)
    if view=="bird" then G.PlayCry(144) end
    while G.Zone()==zone do
        local pan=floor(144*sin(t*.023))
        local camera=string.pack("<BBI2I2I2i2i2",5,0,target[1],target[2],target[3],pan,0)
        local data=frame..camera..subject(view,t,pan/13)..labels
        local held,x=G.PixelScreen(384,216,data)
        if not held then Q.say(caption) return end
        if held & ~previous & 3 ~= 0 or x>=0 then
            -- Consume the closing press before the field checks this tile again.
            while held and held & 3 ~= 0 do
                coroutine.yield()
                held=G.PixelScreen(384,216,data)
            end
            return
        end
        previous,t=held,t+1
        coroutine.yield()
    end
end
