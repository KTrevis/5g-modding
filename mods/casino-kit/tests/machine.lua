-- No campaign, assets or quest runtime. Exercise two independent wallets.
local player, zone = {money=49}, 12
local held = {0, 1024, 0, 1, 0, 2}
local track, frames = 5, 0
Mod = {Game = {
    Money = function() return player.money end,
    MoneySet = function(n) player.money=n return 0 end,
    GetPlayer = function() return player end,
    Zone = function() return zone end,
    FieldMusic = function() return track end,
    ChangeMusic = function(next) track = next return true end,
    PlaySound = function(id) assert(id == 11 or id == 12 or id == 13) end,
    PixelScreen = function(w, h, bytes)
        assert(w == 384 and h == 216 and bytes == "test")
        frames = frames+1
        return assert(held[frames]), -1, -1
    end,
}}
local build = require("mods.casino-kit.slots")
local wallets = {a=8, b=2}
local function machine(id, price)
    return build {
        zone=12, price=price, pack=7, music={game=6, bonus=7},
        wallet=require("mods.shop-kit.economy").currency(wallets, id),
        sound={open=11, empty=12, cash=13},
        retry=function(fn, ...) return fn(...) end,
        screen=function() return function(s)
            if s.buying then assert(s.offer == "7 coins for 28?") end
            return "test"
        end end,
    }
end
local a, b = machine("a", 4), machine("b", 7)
assert(not pcall(a.buy, -1) and not pcall(a.buy, 0))
local thread = coroutine.create(a.play)
repeat assert(coroutine.resume(thread)) until coroutine.status(thread) == "dead"
assert(track == 5 and frames == 6 and wallets.a == 15 and player.money == 21)
assert(not b.buy(4) and wallets.b == 2 and player.money == 21)
assert(b.buy(3) and wallets.b == 5 and wallets.a == 15 and player.money == 0)
local row = {}
for i=1,21 do row[i] = 1 end
local strips = {normal={row,row,row}, bonus={row,row,row}}
local buildRules = require("mods.casino-kit.rules")
assert(buildRules(strips, {"One","Two","Three"}).score({0,0,0},1) == 15)
row[1] = 6
assert(not pcall(buildRules, strips, {"One","Two","Three"}))
