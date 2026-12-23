-- Simulate cancellation before the grant and after committing a receipt.
local talk, attempts, grants, pending, prompts = nil, 0, 0, 0, 0
local Q = {data={}, map=function() return {} end, say=function() end}
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.actors.patrol"] = {}
Mod = {Game={}, On=function() end}
local Trainer = require("mods.trainer-kit.trainer")({
    onTalk=function(_, callback) talk=callback end,
})
function Trainer.fight()
    attempts = attempts + 1
    return true, true
end
local mode = "refuse"
local spec = {
    id="duel", npc={}, zone=2, rewardFlag="paid", after="Thanks!",
    onVictory=function() coroutine.yield() end,
    rematch=function() prompts=prompts+1 return false end,
    reward=function(commit)
        if mode == "refuse" then return false end
        if mode == "error" then error("before grant") end
        if mode == "interrupt" then coroutine.yield() end
        grants=grants+1
        commit()
        error("after grant")
    end,
    onPending=function() pending=pending+1 end,
    onReward=function() coroutine.yield() end,
}
Trainer.place(spec)
local function cancel()
    local co = coroutine.create(talk)
    assert(coroutine.resume(co))
    assert(coroutine.status(co) == "suspended")
    coroutine.close(co)
end
cancel()
assert(Q.data.duel and not Q.data.paid and grants == 0)
-- Only the declared state survives a save switch.
Q.data={duel=true}
for _, failure in ipairs({"refuse","error","interrupt"}) do
    mode=failure
    talk()
    assert(not Q.data.paid and grants == 0 and attempts == 1 and prompts == 0)
end
assert(pending == 3)
mode="commit"
cancel()
assert(Q.data.paid and grants == 1)
Q.data={duel=true,paid=true}
talk()
assert(grants == 1 and attempts == 1 and prompts == 1)
spec.rewardFlag=spec.id
assert(not pcall(Trainer.place,spec))
print("Interrupted and refused rewards resume once, before rematches")
