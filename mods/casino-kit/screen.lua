local function build(rules, panel, tiles, painter, labels, words)
    words = words or {}
    local function put(rows,x,y,pixels)
        rows[y] = rows[y]:sub(1,x)..pixels..rows[y]:sub(x+#pixels+1)
    end
    local function rect(rows,x,y,w,h,c)
        local pixels = string.rep(string.char(c),w)
        for j=y,y+h-1 do put(rows,x,j,pixels) end
    end
    local function sprite(rows,x,y,pic)
        for j,row in ipairs(pic) do
            local pos = 1
            while true do
                local l,r = row:find("[^~]+",pos)
                if not l then break end
                put(rows,x+l-1,y+j-1,row:sub(l,r))
                pos = r+1
            end
        end
    end
    local function label(list,x,y,text,c,w,font,scale)
        list[#list+1] = string.pack("<BBBBi2i2I2I2I2c34",3,scale or 1,font or 0,c,x,y,0,216,w,text)
    end
    local function keycap(list,x,y,key,w)
        list[#list+1] = string.pack("<BBBBi2i2I2I2I2c34",4,1,0,0,x,y,0,216,w,key)
    end

    local function near(r,g,b)
        local best,dist = 0,math.huge
        for i=1,#panel.palette//3-1 do
            local x,y,z = panel.palette:byte(i*3+1,i*3+3)
            local d = (x-r)^2+(y-g)^2+(z-b)^2
            if d<dist then best,dist = i,d end
        end
        return best
    end
    -- Face, highlight and shade of each button.
    local function tone(face,light,shade)
        return {near(table.unpack(face)),near(table.unpack(light)),near(table.unpack(shade))}
    end
    local green = tone({65,170,70},{140,230,110},{30,100,45})
    local blue = tone({60,120,220},{120,190,255},{35,70,140})
    local gold = tone({230,170,30},{255,225,90},{150,100,10})
    local red = tone({220,60,45},{255,130,100},{130,25,20})
    local off = tone({115,115,130},{150,150,165},{75,70,90})
    local steel,shine,shadow = near(91,98,115),near(197,197,197),near(20,18,30)
    local rivet,slot,coin = near(150,150,165),near(50,45,70),near(255,230,60)

    local function disc(rows,cx,cy,r,c)
        for j=-r,r do
            local w = math.floor(r*math.sqrt(1-(j/(r+.4))^2)+.5)
            rect(rows,cx-w,cy+j,w*2,1,c)
        end
    end

    local function button(rows,x,w,color)
        local face,light,shade = table.unpack(color)
        rect(rows,x+1,197,w,17,shadow)
        rect(rows,x+1,194,w-2,17,face)
        rect(rows,x,195,w,15,face)
        rect(rows,x+1,194,w-2,2,light)
        rect(rows,x+1,209,w-2,2,shade)
    end

    local function digits(rows,x,value)
        local text = string.format("%5d",math.min(99999,value))
        for j,row in ipairs(panel.digits) do
            local line = {}
            for i=1,5 do
                local n = tonumber(text:sub(i,i))
                local p = n and (n+2)*8 or 0
                line[i] = row:sub(p+1,p+8)
            end
            put(rows,x,163+j,table.concat(line))
        end
    end

    -- Assemble a half-size guide from the same cells that land on the reels.
    local function guide(starter)
        local rows = {}
        local target = rules.target(starter)
        for r=-1,1 do
            for y=1,24,2 do
                local line = ""
                for col=1,3 do
                    local tile = tiles["tile"..rules.symbol(col,target+r,true)]
                    line = line..tile[y]:gsub("(.).","%1")
                end
                rows[#rows+1] = line
            end
        end
        return rows
    end

    local function enlarge(pic)
        local result = {}
        for i=1,#pic*3//2 do
            result[i] = pic[(i-1)*2//3+1]:gsub("(.)(.)","%1%1%2")
        end
        return result
    end

    local function backdrop()
        local rows = {}
        for y=0,215 do rows[y] = (panel.panel[y+1] or ("\1"):rep(256))..("\1"):rep(128) end
        -- Continue the red cabinet around the painter and the pay table.
        for y=0,190 do
            put(rows,256,y,panel.panel[8]:sub(1,8)..("\13"):rep(112)..panel.panel[8]:sub(-8))
        end
        for i=0,5 do
            sprite(rows,274,92+i*16,painter["line"..(5-i)])
            rect(rows,333,99+i*16,6,1,7)
        end
        rect(rows,0,191,384,25,steel)
        rect(rows,0,191,384,2,shine)
        rect(rows,0,214,384,2,slot)
        for _,x in ipairs({7,376}) do
            disc(rows,x,203,3,rivet)
            rect(rows,x-2,203,5,1,slot)
        end
        return rows
    end

    local function monitor(rows,art,s,t)
        local pattern = painter["paint"..s.paint]
        for j=1,56 do put(rows,266,10+j,pattern[j]:rep(4):sub(1,108)) end
        sprite(rows,256,0,painter.rim)
        local pose = s.spinning and (t//14)%2 or s.win>0 and 2 or (t//48)%2
        sprite(rows,271,5,painter["actor"..pose])
        if (s.notes or 0)>0 then
            for i=1,s.notes do sprite(rows,322+9*i,13,painter.actor4) end
        elseif not s.spinning and s.mood~=0 then
            local bubble = s.mood<0 and (s.mood<-7 and 7 or 3) or s.mood>5 and 6 or 4
            sprite(rows,340,15,painter["actor"..bubble])
        end
        local status = s.buying and s.offer or s.leaving and (words.leave or "Forfeit and leave?")
            or s.notice or s.bonus and rules.starters[s.bonus.starter]
            or s.spinning and (words.reel and words.reel(math.min(3,s.next)) or "Stop reel "..math.min(3,s.next))
            or s.coins<s.cost and (words.buy or "Buy coins")
            or labels[s.paint+1]
        rect(rows,264,68,112,21,8)
        label(art,320,78,status,s.win>0 and 3 or 4,110,0)
    end

    local function reels(rows,s,offsets,t,faces,edge)
        for col=1,3 do
            local x,offset = 44+(col-1)*60,offsets[col]
            local position,phase = offset//24,offset%24*3//2
            for row=-1,2 do
                local tile = faces[rules.symbol(col,position+row,s.showBonus)]
                local start = 68+row*36-phase
                for y=math.max(start,32),math.min(start+35,139) do
                    put(rows,x,y,tile[y-start+1])
                end
            end
            sprite(rows,x,32,edge)
            if s.spinning and col==s.next then
                rect(rows,x,29,48,2,t%16<8 and 4 or 3)
                rect(rows,x,141,48,2,3)
            end
        end
        if t%32<20 then
            for i,count in pairs(s.wins) do
                for col=1,count do
                    local x,y = 44+(col-1)*60,68+36*rules.lines[i][col]
                    rect(rows,x,y,48,2,3)
                    rect(rows,x,y+34,48,2,3)
                    rect(rows,x,y,2,36,3)
                    rect(rows,x+46,y,2,36,3)
                end
            end
        end
    end

    local function controls(rows,art,s)
        local prompt = s.buying or s.leaving
        local active = not (s.spinning or prompt)
        local bet = active and not (s.pending or s.bonus or s.replay)
        local stoppable = not s.spinning or s.next<=3
        button(rows,16,112,stoppable and green or off)
        button(rows,134,88,bet and blue or off)
        button(rows,228,70,active and gold or off)
        button(rows,304,64,s.spinning and off or red)
        if stoppable then keycap(art,34,203,"A",24) end
        label(art,82,203,prompt and (words.yes or "YES") or s.spinning and (words.stop or "STOP") or (words.spin or "SPIN"),4,68)
        if bet then keycap(art,146,203,"LEFT",18) keycap(art,210,203,"RIGHT",18) end
        label(art,s.replay and 178 or 166,203,s.replay and (words.free or "FREE") or (words.bet or "BET"),4,s.replay and 44 or 24)
        if not s.replay then
            for i=1,3 do disc(rows,174+i*7,202,3,i<=s.cost and coin or slot) end
        end
        if active then keycap(art,241,203,"X",22) end
        label(art,273,203,(words.coins or "COINS"),active and 4 or 9,40)
        if not s.spinning then keycap(art,318,203,"B",22) end
        label(art,346,203,prompt and (words.no or "NO") or (words.exit or "EXIT"),s.spinning and 9 or 4,34)
    end

    return function()
        local base,faces,edge = backdrop(),{},enlarge(tiles.edge)
        for i=0,33 do faces[i] = enlarge(tiles["tile"..i]) end
        local guides = {guide(1),guide(2),guide(3)}
        return function(s,offsets,t)
            local rows, art = {},{}
            for y=0,215 do rows[y] = base[y] end
            monitor(rows,art,s,t)
            for i,y in ipairs({20,50,86,122,152}) do
                if math.abs(i-3)>=s.bet or s.showBonus then
                    sprite(rows,8,y-10,painter["lamp"..(i-1).."_0"])
                    sprite(rows,224,y-10,painter["lamp"..(i-1).."_1"])
                end
            end
            reels(rows,s,offsets,t,faces,edge)
            digits(rows,80,s.coins)
            digits(rows,184,s.win)
            if s.bonus then
                local bonus = s.bonus
                rect(rows,264,90,112,100,13)
                sprite(rows,296,95,guides[bonus.starter])
                label(art,320,143,rules.starters[bonus.starter],3,108)
                label(art,293,161,(words.left or "Left"),9,53)
                label(art,347,161,(words.prize or "Prize"),9,53)
                label(art,293,177,tostring(bonus.left),4,53,0)
                label(art,347,177,tostring(rules.bonusPrize(bonus)),3,53,0)
            else
                for i=0,5 do
                    local prize = rules.payouts[5-i]+math.max(0,2-i)*s.extra
                    label(art,356,100+i*16,i==5 and (words.freePrize or "Free") or tostring(prize),3,36,0)
                end
            end
            controls(rows,art,s)
            rows[-1],rows[216] = panel.palette,table.concat(art)
            return table.concat(rows,"",-1,216)
        end
    end
end

return build --[[@as BuildCasinoScreen]]
