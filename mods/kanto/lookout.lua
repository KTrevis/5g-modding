-- Tiny panoramas for the five gatehouses. Keep the player on the original
-- tile so that looking across a route never triggers its entrance scripts.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local floor, sin, abs = math.floor, math.sin, math.abs
local colors = {
    0x091322,0x263855,0x54698b,0x98cbe0,0xe6fcff,0xfffcdb,
    0x6495db,0x80bde9,0xa0def4,0xc0f4f4,0x97c6d3,0x699cbb,
    0x55bfcf,0x329bbf,0x2975a7,0x235388,0x7ce0dd,
    0x21546a,0x2d836e,0x52ad68,0x8ed569,0xcde581,
    0x553f51,0x8c6255,0xc2875a,0xe9b86f,0xffe6aa,
    0xbf4752,0xf8805d,0x8f4161,0x575187,0x8271b0,0xc2a2cf,
}
local palette = {"\0\0\0"}
for _, rgb in ipairs(colors) do palette[#palette+1] = string.pack(">I3", rgb) end
palette = table.concat(palette)..string.rep("\0",768-#palette*3)

-- Compose a 208x92 landscape, then pan a 192x92 crop behind the lenses.
local function box(rows,x,y,w,h,c)
    local fill = string.rep(string.char(c),w)
    for i=y,y+h-1 do
        local row = rows[i]
        rows[i] = row:sub(1,x)..fill..row:sub(x+w+1)
    end
end
local function oval(rows,x,y,w,h,c)
    for j=-h,h do
        local r = floor(w*math.sqrt(1-(j/(h+.5))^2))
        box(rows,x-r,y+j,r*2+1,1,c)
    end
end
local function tree(rows,x,y)
    box(rows,x-1,y-6,3,7,23)
    oval(rows,x,y-9,7,7,18)
    oval(rows,x,y-11,6,6,19)
    oval(rows,x-1,y-13,5,4,20)
    box(rows,x-3,y-16,4,2,21)
    box(rows,x-5,y-14,2,2,21)
    box(rows,x+1,y-10,3,2,19)
end
local function building(rows,x,y,w,floors,c)
    box(rows,x-w-1,y,2*w+4,2,20)
    for level=1,floors do
        box(rows,x-w,y-10,2*w,10,23)
        box(rows,x-w+1,y-9,2*w-2,8,27)
        box(rows,x-w+1,y-10,2*w-2,3,26)
        for i=x-w+3,x+w-5,6 do
            box(rows,i,y-7,4,6,24)
            box(rows,i,y-6,3,4,18)
            box(rows,i,y-6,2,2,4)
        end
        for j=0,3 do
            box(rows,x-w-3+j,y-11-j,w*2+6-j*2,1,j==0 and 23 or c)
        end
        box(rows,x-w,y-14,2*w,1,c+1)
        if level==1 then
            box(rows,x-3,y-8,6,8,23)
            box(rows,x-2,y-7,4,7,24)
            box(rows,x-1,y-6,2,2,4)
        end
        if floors==1 then
            for i=0,5 do box(rows,x-w+i,y-15-i,2*(w-i),1,i%3==0 and c+1 or c) end
            box(rows,x-6,y-23,3,6,23)
            box(rows,x-6,y-23,2,4,24)
        end
        y = y-12
    end
end
local function landscape(view)
    local rows = {}
    local village = view=="pallet" or view=="store" or view=="tower"
    for y=0,91 do
        local c = y<36 and 7+y//10 or y<38 and 5 or 13+(y-38)//17
        rows[y] = string.rep(string.char(c),208)
    end
    for _, x in ipairs({40,70,133,164}) do
        local y = 16+x%11
        oval(rows,x,y,15,2,10)
        oval(rows,x-4,y-2,6,3,5)
        oval(rows,x+3,y-1,5,2,5)
        box(rows,x-10,y,22,1,5)
    end
    for i=0,103 do
        local y = floor(31+4*sin(i*.19)+2*sin(i*.45))
        box(rows,2*i,y,2,37-y,11)
        box(rows,2*i,34+floor(2*sin(i*.33)),2,3-floor(2*sin(i*.33)),12)
    end
    if village or view=="cave" then
        box(rows,0,38,208,54,20)
        box(rows,0,50,208,42,21)
        box(rows,0,66,208,4,26)
        box(rows,0,66,208,3,27)
        for x=8,198,12 do tree(rows,x,50+x%5) end
        for i=1,50 do
            local x,y=13+(i*29)%183,51+(i*23)%14
            box(rows,x,y,2,1,i%3==0 and 22 or 20)
        end
        if village then
            building(rows,59,61,13,1,28)
            building(rows,153,60,12,1,31)
            building(rows,104,64,view=="store" and 26 or 14,
                view=="tower" and 4 or view=="store" and 3 or 1,view=="tower" and 31 or 28)
            if view=="store" then
                box(rows,87,18,34,8,23)
                box(rows,88,19,32,6,13)
                for x=88,118,6 do box(rows,x,19,3,6,5) end
            end
        else
            oval(rows,130,49,32,22,24)
            oval(rows,127,47,29,21,25)
            oval(rows,126,37,24,10,19)
            oval(rows,125,34,22,9,20)
            oval(rows,126,55,14,13,23)
            oval(rows,126,56,11,11,1)
            box(rows,87,58,80,10,21)
            for x=58,126,13 do
                local y=70-(x-58)//6
                oval(rows,x,y,5,2,24)
                box(rows,x-3,y-2,5,1,26)
            end
        end
        for x=18,192,11 do tree(rows,x,89-x%4) end
    elseif view=="island" then
        oval(rows,104,62,38,7,17)
        oval(rows,104,60,36,7,27)
        oval(rows,104,57,31,7,20)
        for i=1,5 do tree(rows,68+i*12,56+i%2*4) end
    elseif view=="road" then
        for i=0,53 do
            local w=6+i
            box(rows,104-w,38+i,2*w,1,2)
            box(rows,106-w,38+i,2*w-4,1,3)
            if i%7<4 then box(rows,103,38+i,2,1,6) end
            for _,x in ipairs({104-w,102+w}) do
                box(rows,x,36+i,2,2,4)
                if i%6==0 then box(rows,x,34+i,2,4,5) end
            end
        end
    elseif view=="sleep" or view=="pier" or view=="fish" then
        for x=12,193,18 do box(rows,x,53,4,23,23) end
        box(rows,0,57,208,12,23)
        for x=0,203,5 do
            box(rows,x,57,4,9,26)
            box(rows,x,57,4,1,27)
            box(rows,x,66,4,2,25)
        end
        box(rows,0,52,208,2,24)
        box(rows,0,52,208,1,27)
        for x=12,193,18 do
            box(rows,x,49,4,10,24)
            box(rows,x,49,4,2,27)
        end
    end
    return rows
end

local function person(rows,x,y,cap,step)
    box(rows,x-3,y-10,7,9,23)
    box(rows,x-2,y-9,6,3,27)
    box(rows,x-2,y-5,5,4,cap)
    box(rows,x-3,y-11,6,3,cap)
    box(rows,x-4,y-9,9,1,cap)
    box(rows,x-2-step,y-1,2,2,2)
    box(rows,x+1+step,y-1,2,2,2)
end
local function animate(rows,view,t,pan)
    for i=1,46 do
        local x,y = 5+(i*29+t//5)%193,40+(i*23)%45
        local c=rows[y]:byte(x+1)
        if c>=13 and c<=16 then
            box(rows,x,y,3+i%6,1,(i+t//12)%7==0 and 5 or 17)
        end
    end
    local x,y = 104,46
    local pose = (t//24)%2
    local function icon(id,w)
        return string.pack("<BBI2i2i2I2I2",pose,w,id,2*(x-pan)-w//2,2*y-w//2,0,184)
    end
    if view=="sleep" then
        oval(rows,x,63,18,3,23)
        for i=0,1 do
            local u = (t//3+i*14)%28
            local a,b = x+19+u//5,44-u
            for j=1,0,-1 do
                local c=j==1 and 2 or 5
                box(rows,a,b+j,5,1,c)
                for k=1,3 do box(rows,a+4-k,b+k+j,1,1,c) end
                box(rows,a,b+4+j,5,1,c)
            end
        end
        return icon(143,84)
    elseif view=="cave" then
        x,y = 88,58+floor(3*sin(t*.06))
        return icon(50,41)
    elseif view=="bird" then
        x,y = 104+floor(32*sin(t*.026)),41+floor(8*sin(t*.046))
        for i=1,11 do
            local a,b = x+8+(i*7+t//3)%36,y+i%5*4
            box(rows,a-1,b,3,1,5)
            box(rows,a,b-1,1,3,5)
        end
        return icon(144,72)
    elseif view=="pier" then
        for i=1,3 do person(rows,49+i*21+floor(16*sin(t*.025)),63,i==1 and 28 or 16,pose) end
    elseif view=="fish" then
        person(rows,95,63,28,0)
        for i=0,22 do box(rows,99+i,59-i+(i*i)//28,2,2,1) end
        box(rows,122,54,1,18,5)
        box(rows,121,71+pose,3,2,28)
        x,y=126,72+pose
        return icon(129,31)
    elseif view=="swim" then
        for i=1,4 do
            local a,b=49+i*19+floor(10*sin(t*.03)),47+i%2*13
            person(rows,a,b+5+pose,i%2==1 and 28 or 6,0)
            oval(rows,a,b+4,10,3,13)
            box(rows,a-9,b+1,15,1,5)
        end
    elseif view=="road" then
        local v=(t//2)%40
        for i=0,1 do
            local a,b=i==1 and 109+v//2 or 81+v//2,i==1 and 45+v or 85-v
            oval(rows,a,b,2,3,1)
            person(rows,a,b-3,28+i*3,pose)
        end
    elseif view=="island" then
        x,y=136+floor(9*sin(t*.033)),66+pose
        return icon(86,42)
    else
        x,y=104+floor(19*sin(t*.033)),24+floor(3*sin(t*.063))
        return icon(16,36)
    end
    return ""
end

-- Two intersecting round fields of view with an enamel and brass rim.
local function lens(row,y,pan)
    local dy=abs(46-y)
    local w=floor(math.sqrt(math.max(0,43^2-dy^2)))
    local function pad(c,n) return string.rep(string.char(c),n) end
    if dy>=46 then return pad(1,768) end
    local rim=floor(math.sqrt(44^2-math.min(44,dy)^2))
    local outer=floor(math.sqrt(46^2-dy^2))
    local edge=pad(1,66-outer)..pad(2,outer-rim)..pad(26,rim-w)
    local middle
    if w>=30 then
        middle=row:sub(pan+67-w,pan+126+w)
    else
        local trim=math.min(30,rim)
        local inner=pad(26,trim-w)..pad(2,math.min(30,outer)-trim)..pad(1,math.max(0,30-outer))
        middle=row:sub(pan+67-w,pan+66+w)..inner..inner:reverse()..row:sub(pan+127-w,pan+126+w)
    end
    local line=(edge..middle..edge:reverse()):gsub(".","%0%0")
    return line..line
end

return function(view,caption)
    if not G.PixelScreen then Q.say(caption) return end
    local bg,zone,previous,t=landscape(view),G.Zone(),0xfff,0
    local labels = string.pack("<BBBBi2i2I2I2I2c34",3,1,0,5,180,198,0,216,310,caption)
        ..string.pack("<BBBBi2i2I2I2I2c34",4,1,0,0,355,198,0,216,28,"B")
    G.PlaySound(1351)
    while G.Zone()==zone do
        local rows,frame = {},{palette}
        for i=0,91 do rows[i]=bg[i] end
        local pan=8+floor(6*sin(t*.023))
        local subject=animate(rows,view,t,pan)
        for y=0,91 do frame[#frame+1]=lens(rows[y],y,pan) end
        frame[#frame+1]=string.rep("\1",384*32)
        local data=table.concat(frame)..subject..labels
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
