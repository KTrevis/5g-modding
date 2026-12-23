-- No campaign or scene dependency. Exercise save switches and both sides of a transfer.
local cash = 300
Mod = {Game={Money=function() return cash end, MoneySet=function(n) cash=n return 0 end}}
local E = require("mods.shop-kit.economy")
local state = {}
local a,b = E.currency(state,"a",20), E.currency(state,"b")
assert(a.balance()==0 and E.credit(a,5) and state.a==5)
assert(E.exchange(E.money,100,a,10) and cash==200 and state.a==15)
local ok,reason = E.exchange(E.money,100,a,6)
assert(not ok and reason=="capacity" and cash==200 and state.a==15)
assert(E.exchange(a,4,b,100) and state.a==11 and state.b==100)
assert(not E.exchange(a,12,b,20) and state.b==100)
assert(not pcall(E.exchange,a,1,a,1))
assert(not pcall(E.credit,a,-1) and not pcall(E.transaction,a,-1,function() end))
state.b=math.maxinteger
assert(not E.credit(b,1) and state.b==math.maxinteger)
state.a=2
local function refused() return false,"full" end
ok,reason=E.transaction(a,2,refused)
assert(not ok and reason=="full" and state.a==2)
ok,reason=E.transaction(a,2,function() error("delivery refused") end)
assert(not ok and reason=="error" and state.a==2)
ok,reason=E.transaction(a,2,function() coroutine.yield() end)
assert(not ok and reason=="interrupted" and state.a==2)
local sink={balance=b.balance,set=function(n) state.b=n return n==0 end}
state.b=0
assert(not E.exchange(a,1,sink,3) and state.a==2 and state.b==0)
assert(E.transaction(a,2,function() return "box" end)=="box" and state.a==0)
print("Shop Kit: capped wallets, purchases, transfers and compensation OK")
