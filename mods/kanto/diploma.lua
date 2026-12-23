local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local items, caught = require("items"), require("kanto_caught")

-- Parchment with a gold border and a wax seal, drawn at twice the grid size.
local function diploma()
    local palette = {
        ["."] = "\0\0\0\0", k = "\87\48\40\255", g = "\230\164\54\255",
        p = "\255\249\210\255", r = "\188\38\55\255", b = "\44\77\107\255",
    }
    local rows = {
        "kkkkkkkkkkkkkkkkkkkkkkkk", "kggggggggggggggggggggggk",
        "kgkppppppppppppppppppkgk", "kgppppppppppppppppppppgk",
        "kgppppbbbbbbbbbbbbppppgk", "kgppppppppppppppppppppgk",
        "kgppggggggggggggggggppgk", "kgppppppppppppppppppppgk",
        "kgpppbbbbbbbbbbbbbbpppgk", "kgppppppppppppppppppppgk",
        "kgppppbbbbbbbbbbbbppppgk", "kgpppppppppppppkkkppppgk",
        "kgppppppppppppkrrrkpppgk", "kgpppbbpbbpppkrgggrkppgk",
        "kgkppppppppppkrgggrkpkgk", "kgggggggggggggkrrrkggggk",
        "kkkkkkkkkkkkkkgkkkgkkkkk", ".............grr.rrg....",
        ".............gr...rg....",
    }
    local bytes = {}
    for _, row in ipairs(rows) do
        local line = row:gsub(".", function(c) return palette[c]:rep(2) end)
        bytes[#bytes + 1] = line .. line
    end
    return {width = 48, height = #rows * 2, rgba = table.concat(bytes)}
end

-- Indexed paper and native font, key glyphs and party icons.
local function certificate(name, count)
    local colors = {0x11253a, 0x213f55, 0xc98e39, 0xffdf8b, 0xfff2cd,
                    0xfff9e3, 0xb63c43, 0x823345, 0x346071}
    local rows, art = {}, {}
    for i, rgb in ipairs(colors) do colors[i] = string.pack(">I3", rgb) end
    for y = 1, 216 do rows[y] = string.char(1):rep(384) end
    local function rect(x,y,w,h,ink)
        local line = string.char(ink):rep(w)
        for i = y+1, y+h do rows[i] = rows[i]:sub(1,x) .. line .. rows[i]:sub(x+w+1) end
    end
    for i, ink in ipairs({0,2,3,2,4,4,8,5}) do
        rect(26+i,6+i,332-2*i,204-2*i,ink)
    end
    for _, x in ipairs({46,338}) do
        for _, y in ipairs({26,190}) do
            for j=-7,7 do
                local r = 7-math.abs(j)
                rect(x-r,y+j,2*r+1,1,r < 3 and 3 or 2)
            end
            rect(x-2,y-2,5,5,5)
        end
    end
    for _, y in ipairs({56,145}) do
        rect(76,y,232,1,2)
        rect(186,y-1,12,3,2)
    end
    for i, id in ipairs({1,4,7}) do
        art[#art+1] = string.pack("<BBI2i2i2I2I2",0,36,id,37*i+22,149,0,216)
    end
    for i=-17,17 do
        local r = math.floor(math.sqrt(289-i*i))
        rect(300-r,171+i,2*r+1,1,i<0 and 6 or 7)
    end
    rect(283,170,35,3,3)
    rect(295,166,11,11,3)
    rect(297,168,7,7,6)
    local function text(x,y,value,color,scale,width)
        art[#art+1] = string.pack("<BBBBi2i2I2I2I2c34",3,scale,1,color,x,y,0,216,width,value)
    end
    text(192,35,"KANTO  DIPLOMA",1,2,250)
    text(192,70,"Presented to",8,1,200)
    text(192,92,name,6,2,240)
    text(192,117,"For completing the Kanto Pokédex",1,1,298)
    text(192,133,count .. " species caught",8,1,240)
    text(222,166,"Celadon City",8,1,102)
    text(222,181,"Design Team",1,1,102)
    art[#art+1] = string.pack("<BBBBi2i2I2I2I2c34",4,1,0,0,370,201,0,216,22,"A")
    local data = table.concat(colors) .. string.rep("\0",768-#colors*3) .. table.concat(rows) .. table.concat(art)
    local previous = 3
    while true do
        local held,x = G.PixelScreen(384,216,data)
        if not held then return false end
        if held & ~previous & 3 ~= 0 or x >= 0 then
            -- Keep the interaction locked through the closing button press.
            repeat
                coroutine.yield()
                held = G.PixelScreen(384,216,data)
            until not held or held & 3 == 0
            return true
        end
        previous = held
        coroutine.yield()
    end
end

require("actors").place {zone = 593, id = "celadon-designer", x = 4, z = 12, dir = 1, sprite = 52,
    talk = function()
        local count = caught()
        if not count then
            Q.say("I can't read your Pokédex. Let me try again in a minute.")
        elseif count < 150 then
            Q.say("I'm the game designer. I left room on this diploma for one more name. Yours!")
            Q.say("You've caught " .. count .. " different Kanto species. Come show me your Pokédex when you reach 150.")
        else
            local name = G.GetPlayer().name
            if not name or name == "" then name = "Trainer" end
            Q.say("You caught " .. count .. " different Kanto species! When I designed this game, I wondered who'd make it this far.")
            Q.say("Congratulations, " .. name .. "! Here's your diploma.")
            local title = "Kanto Pokédex Diploma"
            Q.reward(diploma(), title, name .. "  -  " .. count .. " species", items.keyItemJingle)
            if G.PixelScreen and certificate(name, count) then return end
            Q.say(title .. "\nAwarded to " .. name .. " for collecting " .. count .. " species. Signed by the Celadon design team.")
        end
    end}
