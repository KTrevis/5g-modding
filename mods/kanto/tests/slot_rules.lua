package.path = "mods/kanto/?.lua;" .. package.path
local rules = require("systems.casino.slot_rules")
-- Center row examples from the three independent HeartGold strips.
local function prize(stops, cost, expected, jackpot, free)
    local gain,_,kind,replay = rules.score(stops,cost,6)
    assert(gain==expected and kind==jackpot and replay==(free or false))
end
prize({1,1,1},1,112,5)
prize({2,0,3},1,106,4)
prize({4,3,5},1,0,nil,true)
prize({3,4,6},1,15)
prize({0,2,2},1,10)
prize({6,0,2},3,2)
prize({0,1,2},1,0)
prize({0,1,2},3,112,5)
for starter=1,3 do
    local center = rules.target(starter)
    for col=1,3 do
        for offset=-1,1 do
            assert(rules.symbol(col,center+offset,true)==7+(starter-1)*9+(col-1)*3+offset+1)
        end
    end
    local b = {starter=starter,successes=0,speed=3,left=15}
    local s = {bonus=b,stops={center,center,center},extra=6}
    assert(rules.bonusScore({center,center,center+1},b)==0)
    local total = 0
    for _=1,15 do
        rules.finish(s)
        total = total+s.win
    end
    assert(total==447 and not s.bonus and s.paint==1 and s.mood==-15 and s.extra==0)
end
local s = {bet=1,chain=0,stops={2,0,3},extra=0}
rules.finish(s)
assert(s.pending.left==8 and s.win==100)
s.stops,s.chain = {1,1,1},2
rules.finish(s)
assert(s.pending.left==15 and s.pending.speed==3)
print("HeartGold slot rules OK")
