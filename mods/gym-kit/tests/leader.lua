local battles, items, badges, enabled, won, ready, space = 0, 0, 0, false, false, false, false
local region, text = {}, nil
local Q = {
    data = {},
    say = function(line) text = line end,
    player = {receiveItem=function(_, id)
        assert(id == 24)
        if not space then return false end
        items = items + 1
        return true
    end},
    reward = function(id) assert(id == 24) coroutine.yield() end,
}
package.loaded["mods.scenario-kit.quest"] = Q
local Gym = require("mods.gym-kit.gym")
local talk = Gym.leader {
    id="won", badge=5, region=region, retire={"junior"},
    enabled=function() return enabled end,
    challenge=function() battles=battles+1 return won end,
    receiveBadge=function(r, slot)
        assert(r == region and slot == 5)
        if not ready then return false, false end
        if badges == 1 then return true, false end
        badges=badges+1
        return true, true
    end,
    retry="retry",
    prize={item=24,flag="paid",title="Gift",caption="Thanks",full="full"},
    after=function() text="done" end,
}
talk()
assert(battles == 0)
enabled=true
talk()
assert(battles == 1 and not Q.data.won)
won=true
talk()
assert(text == "retry" and Q.data.won and Q.data.junior and not Q.data.paid)
ready=true
talk()
assert(text == "full" and badges == 1 and not Q.data.paid)
space=true
local interrupted = coroutine.create(talk)
assert(coroutine.resume(interrupted))
assert(Q.data.paid and coroutine.status(interrupted) == "suspended")
coroutine.close(interrupted)
Q.data = {won=true,junior=true,paid=true}
talk()
assert(text == "done" and items == 1 and badges == 1 and battles == 2)
print("Independent gym: prerequisites, loss, pending badge, full Bag, interrupted presentation OK")
