local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local items, caught = require("items"), require("kanto_caught")

local art = require("diploma_art")

local function unpack_rows(rows)
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = row:gsub("(%D)(%d+)", string.rep)
    end
    return out
end

-- Reduced certificate for the reward window.
local function diploma()
    local pixels = {["!"] = "\0\0\0\0"}
    for code, rgb in pairs(art.colors) do pixels[code] = string.pack(">I3B", rgb, 255) end
    local rgba = table.concat(unpack_rows(art.icon)):gsub(".", pixels)
    return {width = 64, height = 48, rgba = rgba}
end

-- Native certificate centered on its felt, with the native font on top.
local frame
local function background()
    local index, colors = {}, {string.pack(">I3", 0x3c2a1c), string.pack(">I3", 0x8a4f1d)}
    for code, rgb in pairs(art.colors) do
        index[code] = string.char(#colors)
        colors[#colors+1] = string.pack(">I3", rgb)
    end
    local paper, rows = unpack_rows(art.paper), {}
    for y, felt in ipairs(unpack_rows(art.felt)) do
        local row = felt:rep(3)
        local sheet = paper[y-12]
        if sheet then
            local first, last = sheet:find("[^!].*[^!]")
            if first then row = row:sub(1, 63+first) .. sheet:sub(first, last) .. row:sub(65+last) end
        end
        rows[y] = row:gsub(".", index)
    end
    return table.concat(colors) .. string.rep("\0", 768-#colors*3) .. table.concat(rows)
end

local function certificate(name, count)
    local labels = {}
    local function text(x,y,value,color,scale,width)
        labels[#labels+1] = string.pack("<BBBBi2i2I2I2I2c34",3,scale,0,color,x,y,0,216,width,value)
    end
    local ink, brown = 0, 1 -- first two palette entries
    text(192,52,"Kanto Pokédex Diploma",brown,1,220)
    text(192,81,name,ink,2,200)
    text(192,132,"For completing the Kanto Pokédex",ink,1,220)
    text(192,148,count .. " species caught",brown,1,220)
    text(192,175,"Celadon Design Team",ink,1,124)
    labels[#labels+1] = string.pack("<BBBBi2i2I2I2I2c34",4,1,0,0,370,201,0,216,22,"A")
    frame = frame or background()
    local data = frame .. table.concat(labels)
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

require("actors").place {zone = 593, id = "celadon-designer", x = 4, z = 12, dir = 0, sprite = 52,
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
