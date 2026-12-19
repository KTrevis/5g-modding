-- Run from the repository root with lua eidos/tests/quest_registry.lua.
local saved, hooks, frame, interact, Q
local zone, bag = 1, {}
function bag:Count(id) return self[id] or 0 end
function bag:Add(id, n)
    if self.full then return false end
    self[id] = self:Count(id) + (n or 1)
    return true
end
function bag:Remove(id, n)
    if (self.fail and id == 8) or self:Count(id) < n then return false end
    self[id] = self[id] - n
    return true
end
local function reset()
    hooks = {}
    Mod = {
        Game = {
            Zone = function() return zone end, FieldReady = function() return true end,
            GetInventory = function() return bag end, HoldDirections = function() end,
            OUTCOME_WIN = 1,
        },
        Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
        Session = {}, DeferReload = function() end,
        On = function(name, fn)
            hooks[name] = hooks[name] or {}
            table.insert(hooks[name], fn)
        end,
    }
    Q = assert(loadfile("eidos/sdk/lua/quest.lua"))(function(_, talk, update)
        interact, frame = talk, update
    end, {})()
end
local function emit(name, event)
    for _, fn in ipairs(hooks[name]) do fn(event) end
end
local function talk(id)
    local consumed = interact{zone=zone, object_id=id}
    frame()
    return consumed
end
local function define()
    local giver, target = Q.map(1):npc(0), Q.map(1):npc(1)
    Q.define {
        id="survey", title="Survey", start={npc=giver}, turnIn=giver,
        objectives={
            {id="talk", kind="talkTo", text="Interview", npc=target},
            {id="visit", kind="visitMap", text="Travel", zone=2},
            {id="species", kind="catchSpecies", text="Distinct species", count=2},
            {id="catch", kind="catchPokemon", text="Two", species=4, count=2},
            {id="battle", kind="battleTrainer", text="Battle", trainer=3},
            {id="win", kind="defeatTrainer", text="Win", trainer=3},
            {id="badge", kind="obtainBadge", text="Badge", badge=0},
            {id="parcel", kind="deliverItem", text="Deliver", item=8, count=2},
        },
        reward={kind="item", item=9, count=3},
    }
    Q.define {id="next", title="Next", requires={"survey"}, start={npc=giver},
        objectives={{id="find", text="Find", kind="obtainItem", item=10}}}
    Q.register()
end
reset()
define()
frame()
assert(#Q.journal() == 1 and Q.status("next") == "LOCKED")
assert(talk(0) and Q.status("survey") == "ACTIVE" and talk(1))
assert(not talk(1))
zone = 2
emit("route.change", {zone=zone,prev_zone=1})
zone = 1
emit("route.change", {zone=zone,prev_zone=2})
emit("catch.result", {caught=0,species=7})
for _ = 1, 2 do emit("catch.result", {caught=1,species=4}) end
emit("battle.end", {trainer_id={3},outcome=2})
emit("badge.get", {badge=0})
local snapshot = Q.journal()[1]
assert(snapshot.objectives[3].current == 1 and snapshot.objectives[4].current == 2)
assert(snapshot.objectives[5].current == 1 and snapshot.objectives[6].current == 0)
snapshot.objectives[3].current, snapshot.reward.item = 2, 11
assert(Q.journal()[1].objectives[3].current == 1 and Q.journal()[1].reward.item == 9)
emit("save.begin")
reset()
define()
frame()
emit("catch.result", {caught=1,species=4})
assert(Q.journal()[1].objectives[3].current == 1)
emit("catch.result", {caught=1,species=7})
emit("battle.end", {trainer_id={3},outcome=1})
bag[8] = 2
assert(Q.status("survey") == "COMPLETED")
bag[8] = 1
assert(Q.status("survey") == "ACTIVE")
bag[8], bag.full = 2, true
assert(talk(0) and bag[8] == 2 and not bag[9])
bag.full, bag.fail = false, true
assert(talk(0) and bag[8] == 2 and bag[9] == 0)
bag.fail = false
assert(talk(0) and bag[8] == 0 and bag[9] == 3)
assert(Q.journal()[1].objectives[8].current == 2 and #Q.journal() == 2)
assert(talk(0) and bag[9] == 3 and Q.status("next") == "ACTIVE")
bag[10] = 1
frame()
assert(Q.completed("next")() and not talk(0))
emit("game.new")
assert(Q.status("survey") == "AVAILABLE" and Q.status("next") == "LOCKED")
for _, invalid in ipairs({"missing", "cycle", "duplicate", "kind", "count"}) do
    reset()
    local ok, err = pcall(function()
        local spec = {id="cycle", title="Cycle", start={zone=1},
            objectives={{id="step", text="Go", kind="visitMap", zone=1}}}
        if invalid == "kind" then spec.objectives[1].kind = "unknown"
        elseif invalid == "count" then spec.objectives[1].count = 0
        elseif invalid == "duplicate" then Q.define(spec)
        else spec.requires = {invalid} end
        Q.define(spec)
        Q.register()
    end)
    assert(not ok and err:find("quest.lua"), invalid)
end
print("Quest registry OK")
