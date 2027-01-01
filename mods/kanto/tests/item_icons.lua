-- Run from the repository root. Check every Kanto row, including shared
-- graphics with different palettes and the mod-only sprite pairs.
package.path="mods/kanto/?.lua;"..package.path
local items=require("data.items")
local function read(path)
    local f=assert(io.open("mods/kanto/"..path,"rb"))
    local bytes=f:read("a")
    f:close()
    return bytes
end
local expected={
    parcel={415,416}, ssTicket={359,360}, bikeVoucher={1005,1006},
    liftKey={429,430}, silphScope={435,436}, pokeFlute={1007,1008},
    cardKey={427,428}, goldTeeth={423,424}, secretKey={369,370},
    oldRod={353,354}, goodRod={355,356}, vsSeeker={441,442},
    meteorite={385,386}, triPass={451,452}, rainbowPass={453,454},
    ruby={464,463}, sapphire={464,465}, mysticTicket={457,458}, auroraTicket={459,460},
    linkCable={1009,1010}, heartMail={152,153}, shinyCharm={1013,1014},
}
local rows={}
for key,tile,palette in read("eidos/tables/item_icons.txt"):gmatch("(%d+) = (%d+) (%d+)") do
    local id=tonumber(key)
    assert(id>=627 and not rows[id],id)
    rows[id]={tonumber(tile),tonumber(palette)}
end
local function check(id,tile,palette)
    local row=assert(rows[id],id)
    assert(row[1]==tile and row[2]==palette,id)
    rows[id]=nil
end
for key,pair in pairs(expected) do
    local tile,palette=table.unpack(pair)
    check(items[key],tile,palette)
    if tile>=1005 then
        local pixels=read("a/0/2/5/"..tile)
        local colors=read("a/0/2/5/"..palette)
        assert(#pixels==560 and pixels:sub(1,4)=="RGCN" and #colors==552 and colors:sub(1,4)=="RLCN")
    end
end
-- Move IDs grouped by the palette of their type in Black's TM sheet.
local paletteByMove={}
for palette,moves in pairs({
    [398]={69,68,66}, [400]={352,55}, [401]={100,347}, [405]={202},
    [409]={86}, [410]={90}, [412]={157,317}, [413]={143},
    [402]={5,18,161,120,102,36,14,6,99,129,121,130,118,25},
}) do
    for _,move in ipairs(moves) do paletteByMove[move]=palette end
end
local moves={}
for tm,move in read("eidos/tables/machine_moves.txt"):gmatch("TM(%d+) = (%d+)") do
    moves[tm]=tonumber(move)
end
for tm,id in read("eidos/tables/machine_items.txt"):gmatch("TM(%d+) = (%d+)") do
    check(tonumber(id),397,assert(paletteByMove[moves[tm]],tm))
end
assert(not next(rows),"Unchecked icon")
print("Kanto item icons and TM palettes OK")
