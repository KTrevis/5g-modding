local bag, cash, tokens, full = {[23]=3}, 50, 8, false
function bag:Count(id) return self[id] or 0 end
function bag:Add(id, n)
    if full and id == 10 then return false end
    self[id] = self:Count(id) + n
    return true
end
function bag:Remove(id, n)
    if self:Count(id) < n then return false end
    self[id] = self:Count(id) - n
    return true
end
Mod = {Game={
    Money=function() return cash end,
    MoneySet=function(n) cash=n return 0 end,
    GetInventory=function() return bag end,
}}
local choice, native, line = 1, 0, nil
local Shop = require("mods.shop-kit.shop")({
    say=function(text) line=text end,
    choose=function(_, labels) assert(#labels == 1) return choice end,
    catalog=function(rows)
        assert(rows == string.pack("<I2I4", 10, 4))
        native=native+1
        return bag:Add(10, 1)
    end,
})
local offer={item=10,price=4,label="Fruit"}
assert(Shop.open("?", {offer}) == 1 and native == 1 and bag[10] == 1)
local counter=Shop.counter {
    offers={offer}, prompt="?", success="sold", funds="short", failed="failed",
    wallet={balance=function() return tokens end, set=function(n) tokens=n return true end},
}
choice=nil
counter()
assert(tokens == 8 and not line)
choice, full = 1, true
counter()
assert(tokens == 8 and line == "failed")
full=false
counter()
counter()
assert(tokens == 0 and line == "sold" and bag[10] == 3)
counter()
assert(line == "short" and native == 1 and cash == 50)
local trade = {item=10,price=2,count=3}
full=true
assert(not Shop.buy(trade, Shop.items(23)) and bag[23] == 3)
full=false
assert(Shop.buy(trade, Shop.items(23)) and bag[23] == 1 and bag[10] == 6)
assert(not Shop.buy(trade, Shop.items(23)) and bag[23] == 1)
local bad={balance=function() return cash end, set=function(n) cash=n return n==50 end}
local ok,why=Shop.buy(trade,bad)
assert(not ok and why=="payment" and cash==50 and bag[10]==6)
assert(Shop.buy(trade) and cash == 48 and bag[10] == 9)
assert(not pcall(Shop.buy, {item=10,price=-1}))
print("Independent shop: catalog, custom currency, bundles, exchanges and refunds OK")
