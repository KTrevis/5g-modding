-- Run from the repository root with lua mods/kanto/tests/casino.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local tiles, guests, state, bag, player = {}, {}, {}, {}, {money=1000}
local sounds, tracks = {}, {}
local choice, answer, destination, full, reward = 1, 1
local Q = {
    data = state,
    player = {
        hasItem = function(_,id) return bag[id] end,
        receiveItem = function(_,id)
            if full then return false end
            bag[id] = true
            return true
        end,
    },
    map = function(zone)
        tiles[zone] = tiles[zone] or {}
        return {onInteract = function(_,x,z,fn)
            assert(not tiles[zone][32*z+x])
            tiles[zone][32*z+x] = fn
        end}
    end,
    say = function() end,
    ask = function() return answer end,
    choose = function() return choice end,
    reward = function(_,name) reward = name end,
}
package.loaded["mods.scenario-kit.quest"] = Q
Mod = {Game = {
    Money = function() return player.money end,
    MoneySet = function(n) player.money=n return 0 end,
    GetPlayer = function() return player end,
    Zone = function() return 584 end,
    FieldMusic = function() return 1161 end,
    ChangeMusic = function(seq) tracks[#tracks+1]=seq return true end,
    PlaySound = function(seq) sounds[#sounds+1] = seq end,
    GivePokemon = function(id,level)
        assert(id == 63 and level == 9)
        return destination
    end,
}}
package.loaded["characters.actors"] = {place = function(spec)
    assert(not guests[spec.id] and spec.talk)
    guests[spec.id] = spec
end}
require("zones.celadon.casino")
local desk, exchange = tiles[584][5*32+4], tiles[585][5*32+6]
assert(guests["casino-regular"].sprite == 12561 and not tiles[584][5*32+9])
for _,z in ipairs({8,9,10,11}) do
    for _,x in ipairs({5,6,10,11,15,16}) do tiles[584][z*32+x]() end
end
desk()
assert(not state.casinoWelcome and not state.casinoCoins and player.money == 1000)
bag[444], answer = true, 2
desk()
desk()
assert(state.casinoWelcome and state.casinoCoins == 10 and player.money == 1000)
choice, answer = 2, 1
desk()
assert(state.casinoCoins == 10 and player.money == 1000)
choice = 1
desk()
assert(state.casinoCoins == 60 and player.money == 0)
exchange()
assert(not reward and state.casinoCoins == 60)

-- Hold A after starting. Each subsequent press must stop exactly one reel.
local frame, rolls, random = 0, 0, math.random
math.random = function(n)
    assert(n == 21)
    rolls = rolls+1
    return ({12,2,13})[rolls]
end
Mod.Game.PixelScreen = function(w,h,data)
    frame = frame+1
    assert(w == 384 and h == 216 and #data > 83712 and (#data-83712)%12 == 0)
    local at, labels, keys = 83713, 0, {}
    while at <= #data do
        if data:byte(at) == 4 then
            keys[string.unpack("z",data,at+14)] = true
            at = at+48
        elseif data:byte(at) == 3 then
            local _,scale,font = string.unpack("BBB",data,at)
            assert(scale >= 1 and scale <= 4 and font <= 2)
            labels, at = labels+1, at+48
        else
            assert(data:byte(at) <= 2)
            at = at+12
        end
    end
    assert(at == #data+1 and labels > 0 and #data <= 83712+256*12)
    if frame == 1 then assert(keys.A and keys.B and keys.X and keys.LEFT and keys.RIGHT) end
    if frame == 7 then assert(keys.A and not keys.B and not keys.X) end
    assert(frame <= 215)
    if frame >= 7 and frame < 194 then assert(state.casinoCoins == 57) end
    if frame == 2 or frame == 4 then return 16,-1,-1 end
    if frame>=6 and frame<36 or frame==66 or frame==126 or frame==186 then return 1,-1,-1 end
    if frame==202 then return 2,-1,-1 end
    if frame==210 then return 1,-1,-1 end
    return 0,-1,-1
end
local thread = coroutine.create(tiles[584][10*32+5])
repeat assert(coroutine.resume(thread)) until coroutine.status(thread) == "dead"
math.random = random
local rules = require("systems.casino.slot_rules")
assert(rules.score({1,1,1},1) == 100)
assert(rules.score({1,1,1},3) == 100)
assert(rolls == 3 and state.casinoCoins == 157)
assert(table.concat(sounds,",") == "2106,2095,2094,2094,2096,2097,2097,2097,2109")
assert(table.concat(tracks,",")=="2102,1161")
-- Exercise the touch controls and the bonus track on a separate visit.
local actions = {[2]={25,204},[62]={68,50},[122]={118,111},[182]={200,91},
    [220]={25,204},[250]={173,84},[275]={347,205},[280]={25,204}}
local tick = 0
local saved = state.casinoCoins
Mod.Game.PixelScreen = function()
    tick = tick+1
    assert(tick<285)
    local xy = actions[tick] or {-1,-1}
    return 0,xy[1],xy[2]
end
rolls = 0
math.random = function(n)
    if n==3 then return 1 end
    assert(n==21)
    rolls=rolls+1
    return ({12,2,13,1,1,13})[rolls]
end
thread = coroutine.create(tiles[584][10*32+5])
repeat assert(coroutine.resume(thread)) until coroutine.status(thread)=="dead"
math.random = random
assert(table.concat(tracks,",")=="2102,1161,2102,2103,1161")
assert(state.casinoCoins==saved+118 and rolls==6)
state.casinoCoins = saved
-- Add the remaining coins needed for a prize.
player.money = 1000
assert(require("systems.casino.slots").buy(50))
exchange()
assert(not reward and state.casinoCoins == 207)
destination, answer = "box", 2
exchange()
assert(not reward and state.casinoCoins == 207)
answer = 1
exchange()
assert(reward == "Abra" and state.casinoCoins == 27)
choice, full, state.casinoCoins = 7, true, 12000
exchange()
assert(not bag[342] and state.casinoCoins == 12000)
full = false
exchange()
exchange()
assert(bag[342] and reward == "TM15 Hyper Beam" and state.casinoCoins == 6500)
for _, id in ipairs({"casino-fisher", "casino-clerk-off-duty", "casino-gentleman"}) do
    local gift = guests[id].talk
    bag[444] = nil
    gift()
    assert(state.casinoCoins == 6500)
    bag[444], state.casinoCoins = true, 9990
    gift()
    assert(state.casinoCoins == 9990)
    state.casinoCoins = 6500
    gift()
    gift()
    assert(state.casinoCoins == (id == "casino-fisher" and 6510 or 6520))
    state.casinoCoins = 6500
end
state.casinoCoins, choice = 6000, 1
local supply = tiles[585][5*32+5]
full=true
supply()
assert(not bag[228] and state.casinoCoins==6000)
full=false
supply()
supply()
assert(bag[228] and state.casinoCoins==4700)
tiles[585][5*32+7]()
tiles[585][5*32+7]()
assert(bag[340] and state.casinoCoins==700)
print("Celadon Game Corner OK")
