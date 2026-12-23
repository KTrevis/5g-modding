-- Run from the repository root with lua mods/scenario-kit/tests/quest_registry.lua.
local saved, hooks, frame, interact, Q = ""
local zone, bag, badge = 1, {}, 0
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
local codec = assert(loadfile("mods/scenario-kit/entries.lua"))()
local published
local function reset()
    hooks = {}
    Mod = {
        Game = {
            Zone = function() return zone end, FieldReady = function() return true end,
            GetInventory = function() return bag end, HoldDirections = function() end,
            OUTCOME_WIN = 1, BadgeHas = function() return badge end,
        },
        Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
        Session = {}, DeferReload = function() end,
        On = function(name, fn)
            hooks[name] = hooks[name] or {}
            table.insert(hooks[name], fn)
        end,
    }
    published = nil
    Mod.Publish = function(topic, bytes)
        assert(topic == "quests")
        published = bytes
    end
    Mod.Manifest = {dependencies={"scenario-kit"}}
    local bindField = require("mods.scenario-kit.tests.support.field")
    bindField(function(_, talk, update)
        interact, frame = talk, update
    end, {})
    Q = require("mods.scenario-kit.quest")
    assert(require("mods.scenario-kit.quest") == Q)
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
assert(not published)
emit("menu.open")
local function compare(a, b)
    if type(a) ~= "table" then return assert(a == b) end
    for key, value in pairs(a) do compare(value, b[key]) end
    for key in pairs(b) do assert(a[key] ~= nil) end
end
compare(Q.journal(), codec.decode(published))
assert(#codec.decode("") == 0 and codec.encode({}) == "")
assert(#codec.decode("unknown") == 0 and #codec.decode(published:sub(1, -2)) == 0)
local sample = Q.journal()[1]
sample.description = "Oak's Pokédex\0\31"
sample.reward = {kind="pokedex", national=false, count=1}
compare({sample}, codec.decode(codec.encode({sample})))
sample.reward.national, sample.reward.title = true, ""
compare({sample}, codec.decode(codec.encode({sample})))
local many = {}
for i = 1, 512 do many[i] = sample end
sample.description = string.rep("x", 160)
sample.objectives = {sample.objectives[1]}
local payload = codec.encode(many)
assert(#payload > 65536 and #payload <= 256 * 1024 and #codec.decode(payload) == 512)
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
assert(#Q.journal("next") == 0)
local snapshot = Q.journal()[1]
assert(#Q.journal(snapshot.id) == 1 and Q.journal(snapshot.id)[1].id == snapshot.id)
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
emit("menu.open")
compare(Q.journal(), codec.decode(published))
assert(talk(0) and bag[9] == 3 and Q.status("next") == "ACTIVE")
bag[10] = 1
frame()
assert(Q.completed("next")() and not talk(0))
emit("game.new")
assert(not published)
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
-- A grant from this mod can bypass its own badge.get callback. Keep the
-- initial absence across a save and never credit an already-owned badge.
local function badgeQuest()
    reset()
    Q.define {id="league", title="League", start={npc=Q.map(1):npc(0)},
        objectives={{id="earn", kind="obtainBadge", badge=1, text="Earn a badge"}}}
    Q.register()
    frame()
end
saved, badge = "", 1
badgeQuest()
assert(talk(0) and Q.status("league") == "ACTIVE")
badge = 0
badgeQuest()
assert(talk(0) and Q.status("league") == "ACTIVE")
emit("save.begin")
badge = 1
badgeQuest()
assert(Q.completed("league")())
emit("badge.get", {badge=1})
assert(Q.journal()[1].objectives[1].current == 1)
-- Field menus and text entry wait for their own answer and for field control.
reset()
local ready, answer, result = true
Mod.Game.FieldReady = function() return ready end
Mod.Game.Choose = function(prompt, options, cursor)
    assert(prompt == "Floor?" and #options == 3 and cursor == 2)
    return 15
end
Mod.Game.TakeChoice = function(ticket) assert(ticket == 15) return answer end
Mod.Game.TextInput = function(title, limit, kind)
    assert(title == "Name?" and limit == 7 and kind == 0)
    return 16
end
local function choose() result = Q.choose("Floor?", {"B1", "F1", "F2"}, 2) end
local function input() result = Q.textInput("Name?", 7, 0) end
assert(Q.run("floor", choose))
frame()
frame()
assert(Q.active() and not result)
answer, ready = 3, false
frame()
assert(Q.active() and not result)
ready = true
frame()
assert(not Q.active() and result == 3)
answer = 0
assert(Q.run("cancel", choose))
frame()
frame()
assert(not Q.active() and result == nil)
assert(Q.run("name", input))
frame()
emit("text_input.done", {ticket=15, cancelled=1})
frame()
assert(Q.active())
emit("text_input.done", {ticket=16, cancelled=0, count=3, units={65, 98, 233, 0}})
frame()
assert(not Q.active() and result == "Abé")
assert(Q.run("cancel input", input))
frame()
emit("text_input.done", {ticket=16, cancelled=1})
frame()
assert(not Q.active() and result == nil)
assert(Q.run("route change", input))
frame()
emit("route.change", {zone=2, prev_zone=1})
emit("text_input.done", {ticket=16, cancelled=0, count=1, units={65}})
frame()
assert(not Q.active() and result == nil)
-- A scripted battle only consumes the wild result and waits for the field.
reset()
ready = true
Mod.Game.FieldReady = function() return ready end
Mod.Game.StartWildBattle = function(species, level)
    assert(species == 25 and level == 12)
    ready = false
    return true
end
assert(not pcall(Q.wildBattle, 25, 12) and ready)
assert(Q.run("wild", function() result = Q.wildBattle(25, 12) end))
frame()
emit("battle.end", {wild=0, outcome=1})
frame()
assert(Q.active())
emit("battle.end", {wild=1, outcome=7})
frame()
assert(Q.active())
ready = true
frame()
assert(not Q.active() and result == 7)
assert(Q.run("refused", function() result = Q.wildBattle(25, 12) end))
frame()
ready = true
frame()
assert(not Q.active() and not result)

-- Profiles are per encounter. A scripted turn must be answered once,
-- and a subsequent automatic demonstration has no wild outcome.
local turns, replies = 0, 0
local profile = {
    mask=1, intro={"Hidden"}, status={"Waiting"}, commands={{},{},{},{}},
    turn=function(choice)
        turns = turns + 1
        assert(choice == 3)
        return {state=1, stock=2, escape=2}
    end,
}
Mod.Field.startBattle = function(species, level, supplied, music)
    assert(species == 25 and level == 12)
    if supplied.demo then assert(not music)
    else assert(profile == supplied and music == 1143) end
    ready = false
    return 1
end
Mod.Field.battleTurn = function(choice, reply)
    if not choice then return replies == 0 and 3 or nil end
    assert(choice == 3 and reply.stock == 2 and reply.escape == 2)
    replies = replies + 1
end
assert(Q.run("custom", function() result = Q.wildBattle(25, 12, profile, 1143) end))
frame()
assert(Q.active() and not Q.attachBattle(profile))
frame()
frame()
assert(turns == 1 and replies == 1)
emit("battle.end", {wild=1, outcome=5})
ready = true
frame()
assert(result == 5 and not Q.active())
assert(Q.run("demo", function() result = Q.wildBattle(25, 12, {demo=true}) end))
frame()
ready = true
frame()
assert(result == true and not Q.active() and turns == 1)
Mod.Field.startBattle, Mod.Field.battleTurn = nil, nil

local selection, reason, valid, cash = 1, nil, true, 250
local member = {IsValid=function() return valid end}
Mod.Game.GetBox = function(box) assert(box == 2) return {[8]=member} end
Mod.Game.GetParty = function() return {member} end
Mod.Game.Choose = function(_, labels)
    assert(#labels == 1 and (labels[1] == "Member" or labels[1] == "Potion x2 - 200"))
    return 17
end
Mod.Game.TakeChoice = function(ticket) assert(ticket == 17) return selection end
local function pick(box)
    assert(Q.run("pick", function()
        result, reason = Q.choosePokemon("Which?", function() return "Member" end, box)
    end))
    frame()
    frame()
    assert(not Q.active())
end
pick(2)
assert(result == member and reason == 8)
valid = false
pick()
assert(not result and reason == "stale")
Mod.Game.Money = function() return cash end
Mod.Game.MoneySet = function(n) cash = n return 0 end
local function buy()
    assert(Q.run("shop", function()
        result, reason = Q.shop("Buy?", {{item=12, label="Potion", price=200, count=2}})
    end))
    frame()
    frame()
    assert(not Q.active())
end
selection = 0
buy()
assert(not result and reason == "cancelled" and cash == 250)
selection, bag.full = 1, true
buy()
assert(not result and reason == "inventory" and cash == 250 and not bag[12])
bag.full = false
buy()
assert(result == 1 and cash == 50 and bag[12] == 2)
buy()
assert(not result and reason == "funds" and cash == 50 and bag[12] == 2)
-- Opening storage yields to the application until it releases the field.
ready, result = true, nil
Mod.Game.OpenPC = function() ready = false return true end
assert(Q.run("storage", function() result = Q.openPC() end))
frame()
frame()
assert(Q.active() and result == nil)
ready = true
frame()
assert(not Q.active() and result == true)
Mod.Game.OpenPC = function() return false end
assert(Q.run("no storage", function() result = Q.openPC() end))
frame()
assert(not Q.active() and result == false)
-- A failed read must not turn into a silent overwrite on the next save.
saved = nil
reset()
Q.state {fields={current="number"}}
Q.data.current = 1
emit("save.begin")
assert(saved == nil)
emit("game.new")
Q.data.current = 2
emit("save.begin")
assert(saved:sub(1,2) == "Q1")
emit("save.load")
assert(Q.data.current == 2)
-- A failed load is not playable, even when the last save was usable.
local valid, entries, idles, prompts, notices = saved, 0, 0, 0, 0
Q.map(zone):onEnter(function() entries = entries + 1 end)
Q.map(zone):onIdle(function() idles = idles + 1 end)
Q.onReady(function() notices = notices + 1 end)
Mod.Game.Ask = function(text)
    assert(text:match("Progress paused"))
    prompts = prompts + 1
    return prompts
end
saved = "Q1" .. string.pack("<s2s2", "current", "broken")
emit("save.load")
assert(not Q.data._questLoaded and not Q.data.current)
assert(not Q.run("corrupt", function() error("quest ran during recovery") end))
emit("route.change", {zone=zone})
frame()
assert(prompts == 1 and entries == 0 and idles == 0 and notices == 0)
saved = ""
emit("confirm.done", {ticket=1,answer=1})
assert(not Q.data._questLoaded) -- a quarantined file must not start a fresh quest
saved = valid
Mod.Storage.InStep = function() return false end
assert(not Q.retryStorage() and not Q.data._questLoaded)
frame()
assert(prompts == 2 and entries == 0)
Mod.Storage.InStep = function() return true end
emit("confirm.done", {ticket=2,answer=1})
frame()
assert(Q.data._questLoaded and Q.data.current == 2)
assert(entries == 1 and idles == 1 and notices == 1)
saved = nil
emit("save.load")
frame()
assert(not Q.data._questLoaded and not Q.data.current and prompts == 3)
emit("game.new")
assert(Q.data._questLoaded and not Q.data.current)
print("Quest registry OK")
