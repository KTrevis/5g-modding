-- An independent campaign uses the default placement and facing adapters.
local enter, step, talk, hook, line, scene
local won, reward, victories, retries, approaches, attempts = false, 0, {}, 0, 0, 0
local registry, party = {}, {{hp=32,isEgg=0}, {hp=0,isEgg=0}, {hp=20,isEgg=1}}
local G = {
    OUTCOME_WIN = 1, OUTCOME_LOSS = 2,
    OnZoneEnter = function(zone, callback) assert(zone == 61) enter = callback end,
    PartyCount = function() return #party end,
    GetParty = function() return party end,
    DefineTrainer = function(name, class, members, text, ai, rate, double)
        assert(name == "Lin" and class == 3 and double and text == "Well played!" and ai == 0 and rate == 6)
        registry[#registry+1] = members
        return #registry
    end,
}
Mod = {Game = G, On = function(event, callback)
    assert(event == "battle.trainer_mon" and not hook)
    hook = callback
end}
local actor = {dir=2}
function actor:Inspect() return {object=7, x=9, z=5, dir=self.dir} end
function actor:Face(dir) self.dir = dir return true end
function actor:IsValid() return true end
function actor:SightDistance(range, dir) assert(range == 3 and dir == 2) return 2 end
function actor:ApproachPlayer() approaches = approaches + 1 return true end
local spawned
package.loaded["mods.actors.patrol"] = {
    GetNPC = function(id) assert(id == "lin") return spawned end,
    SpawnNPC = function()
        if retries == 0 then retries = 1 return nil, "busy" end
        spawned = actor
        return actor
    end,
}
local npc, map = {}, {}
function npc:onTalk(callback, available)
    talk = function() assert(available()) callback() end
end
function npc:battle(row)
    attempts = attempts + 1
    assert(line == "Ready?")
    local e = {trainer_id=row, index=1}
    hook(e)
    assert(e.species == registry[row][2][1] and e.ability == 19)
    assert(e.item == (row == 1 and 234 or 0))
    local unrelated = {trainer_id=row+1, index=0}
    hook(unrelated)
    assert(not unrelated.species)
    return won and 1 or 2
end
function map:npc(object) assert(object == 7) return npc end
function map:onStep(callback) step = callback end
local Q = {
    data = {},
    player = {position = function() return {x=10, z=5} end},
    map = function(zone) assert(zone == 61) return map end,
    active = function() return scene end,
    run = function(id, fn) scene = id fn() scene = nil end,
    say = function(text) line = text end,
}
package.loaded["mods.scenario-kit.quest"] = Q
local Trainer = require("mods.trainer-kit.trainer")({})
local rematch, losses = false, 0
Trainer.place {
    id="lin", zone=61, x=9, z=5, dir=2, sight=3, sprite=11,
    name="Lin", class=3, before="Ready?", after="Well played!", ai=0, moneyRate=6,
    party={{21,14,51,64},{10,7,19,33,item=234}}, double=true,
    rematch=function() return rematch end, rematchParty={{21,20,51,64},{13,20,19,33}},
    onDefeat=function() losses = losses + 1 end,
    rewardFlag="linPaid", reward=function() reward = reward + 1 return true end,
    onVictory=function(again) victories[#victories+1] = again end,
}
assert(not enter() and enter())
step{x=7,z=6}
assert(approaches == 0)
talk()
assert(#registry == 0 and line == "You need two Pokémon able to battle!" and actor.dir == 2)
party[2].hp = 12
step{x=7,z=5}
assert(approaches == 1 and attempts == 1 and losses == 1 and not Q.data.lin)
won = true
talk()
assert(actor.dir == 2 and Q.data.lin and reward == 1 and #registry == 1 and victories[1] == false)
talk()
assert(attempts == 2 and line == "Well played!")
rematch = true
step{x=7,z=5}
assert(approaches == 1)
talk()
talk()
assert(attempts == 4 and #registry == 2 and registry[2][2][1] == 13)
assert(reward == 1 and victories[2] and victories[3])
print("Trainer Kit: placement, facing, approach, losses, doubles, rematches and rewards OK")
