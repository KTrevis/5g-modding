-- Draws the award certificate of Black on the full screen, with the text of a
-- Kanto diploma and the gold star of Professor Oak.
local G, art, star_art = Mod.Game, require("diploma_art"), require("data.star_art")
local Certificate = {}

function Certificate.unpackRows(rows)
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = row:gsub("(%D)(%d+)", string.rep)
    end
    return out
end

-- Native certificate centered on its felt, with the native font on top.
local gold = {L = 0xffe88a, D = 0xe0a020, O = 0x7a4a10}
local frame
local function background()
    local index, colors = {}, {string.pack(">I3", 0x3c2a1c), string.pack(">I3", 0x8a4f1d)}
    for code, rgb in pairs(art.colors) do
        index[code] = string.char(#colors)
        colors[#colors+1] = string.pack(">I3", rgb)
    end
    for code, rgb in pairs(gold) do
        gold[code] = string.char(#colors)
        colors[#colors+1] = string.pack(">I3", rgb)
    end
    local paper, rows = Certificate.unpackRows(art.paper), {}
    for y, felt in ipairs(Certificate.unpackRows(art.felt)) do
        local row = felt:rep(3)
        local sheet = paper[y-12]
        if sheet then
            local first, last = sheet:find("[^!].*[^!]")
            if first then row = row:sub(1, 63+first) .. sheet:sub(first, last) .. row:sub(65+last) end
        end
        rows[y] = row:gsub(".", index)
    end
    return {palette = table.concat(colors) .. string.rep("\0", 768-#colors*3), rows = rows}
end

-- The rows of the certificate with the star on top, `scale` times its size.
local function star(rows, scale)
    local out = table.move(rows, 1, #rows, 1, {})
    local left, top = 281 - #star_art[1] * scale // 2, 166 - #star_art * scale // 2
    for i, line in ipairs(star_art) do
        for y = top + (i-1) * scale + 1, top + i * scale do
            for first, run in line:gmatch("()(%a+)") do
                local x = left + (first-1) * scale
                local pixels = run:gsub("%a", function(code) return gold[code]:rep(scale) end)
                out[y] = out[y]:sub(1, x) .. pixels .. out[y]:sub(x + #pixels + 1)
            end
        end
    end
    return out
end

-- Shows a diploma until a button is pressed. `starred` adds the gold star,
-- and `stamp` presses it on after a moment. Returns false without a window.
function Certificate.show(content, starred, stamp)
    if not art.colors then return false end -- First launch with a legacy Windows bootstrap.
    local labels = {}
    local function text(x,y,value,color,scale,width)
        labels[#labels+1] = string.pack("<BBBBi2i2I2I2I2c34",3,scale,0,color,x,y,0,216,width,value)
    end
    local ink, brown = 0, 1 -- first two palette entries
    text(192,52,content.title,brown,1,220)
    text(192,81,content.name,ink,2,200)
    text(192,132,content.lines[1],ink,1,220)
    text(192,148,content.lines[2],brown,1,220)
    text(192,175,content.signature,ink,1,124)
    labels[#labels+1] = string.pack("<BBBBi2i2I2I2I2c34",4,1,0,0,370,201,0,216,22,"A")
    frame = frame or background()
    local function picture(rows) return frame.palette .. table.concat(rows) .. table.concat(labels) end
    local data = picture(starred and star(frame.rows, 1) or frame.rows)
    if stamp then
        local shots = {{picture(frame.rows), 50}}
        for scale = 3, 1, -1 do shots[#shots+1] = {picture(star(frame.rows, scale)), 4} end
        for i, shot in ipairs(shots) do
            if i == #shots then G.PlaySound(1351) end
            for _ = 1, shot[2] do
                if not G.PixelScreen(384,216,shot[1]) then return false end
                coroutine.yield()
            end
        end
        G.PlaySound(1365)
    end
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

return Certificate
