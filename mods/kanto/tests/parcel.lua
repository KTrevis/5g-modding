-- Run from the repository root with lua mods/kanto/tests/parcel.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, state = {}, {}
local centerPos, blocked, busy
local zone, saved, grants, ready = 433, "", 0, true
local rewards, messages = {}, {}
local choice, fighting, asking, deferred
local mom = {x = 9, z = 6}
function mom:Inspect() return self end
function mom:Play()
    self.state = "playing"
    return true
end
function mom:Face(dir) self.dir = dir end
function mom:Stop() self.state = nil end
local exits, heals, lane, rival, chen = 0, 0, 7
local function labActor(x, z)
    local actor = {x = x, z = z}
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            for _ = 1, step.count do
                self.x, self.z = self.x + step.dx, self.z + step.dz
                assert(self.z ~= 11 or self.x ~= lane)
                local other = self == rival and chen or rival
                assert(self.x ~= other.x or self.z ~= other.z)
            end
        end
        return true
    end
    function actor:Inspect() return self end
    function actor:Face(dir) self.dir = dir end
    function actor:Stop() end
    function actor:Despawn()
        assert(self == rival and zone == 433 and state.blueBattleCompleted and not fighting)
        if state.activeScene == "blue" then
            assert(self.z == 12 and self.x >= 6 and self.x <= 8)
            exits = exits + 1
        else
            assert(self.x == 6 and self.z == 4)
        end
        rival = nil
        return true
    end
    return actor
end
local function step(dx, dz)
    return function(count) return {dx = dx, dz = dz, count = count} end
end
local bag = { [459] = 1, [627] = 0 }
function bag:Count(id) return self[id] end
function bag:Add(id)
    assert(id == 627)
    if self.full then return false end
    self[id] = self[id] + 1
    return true
end
function bag:Remove(id)
    assert(id == 627)
    if self[id] == 0 then return false end
    self[id] = self[id] - 1
    return true
end
local function emit(name, event)
    for _, handler in ipairs(hooks[name]) do
        if handler(event) then return true end
    end
end
local function enter(id)
    local previous = zone
    zone = id
    if id == 433 then rival, chen = labActor(6, 4), labActor(7, 3) end
    if id == 439 then centerPos = {x = lane, z = 18} end
    emit("route.change", {zone = id, prev_zone = previous})
end
local function reload()
    emit("save.begin")
    emit("game.new")
    assert(not state.chenParcel and not state.blueBattleCompleted)
    emit("save.load")
end
local function yes() return true end
Mod = {
    Session = state,
    DeferReload = function(value) deferred = value end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s end },
    On = function(name, handler)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], handler)
    end,
    OnFrame = function(handler) assert(not hooks.frame) hooks.frame = {handler} end,
    Game = {
        ShowReward = function(sprite, title, caption, jingle)
            assert(jingle == 1303)
            assert(ready and #title > 0 and #caption > 0)
            rewards[#rewards + 1] = sprite
            ready = false
            return true
        end,
        GetInventory = function() return bag end,
        Move = {right = step(1, 0), left = step(-1, 0), down = step(0, 1),
            up = step(0, -1), sequence = function(steps) return steps end},
        PartyCount = function() return 0 end,
        OpenStarterCase = function()
            local e = {species = {}}
            emit("starter.choices", e)
            assert(table.concat(e.species, ",") == "1,4,7")
            choice = 2
            return true
        end,
        TakeStarterChoice = function() local c = choice choice = nil return c end,
        AddPartyMember = function(id, level) assert(id == 4 and level == 5) return true end,
        StartTrainerDuel = function()
            local e = {trainer_id = 1}
            emit("battle.trainer_mon", e)
            assert(e.species == 7 and e.level == 5)
            fighting = true
            return true
        end,
        Ask = function() asking = true return 42 end,
        DespawnNPC = function(id)
            assert(id == 1 and ready and zone == 433 and not state.activeScene)
            if busy then return false, "busy" end
            if not rival then return false, "stale" end
            return rival:Despawn()
        end,
        ListNPCs = function() return {} end,
        OUTCOME_WIN = 1,
        HoldDirections = function(dir)
            if zone ~= 439 or not dir or blocked then return end
            local x, z = centerPos.x, centerPos.z
            if dir == 0 then z = z - 1
            elseif dir == 3 then assert(z == 16) x = x + 1
            else error("Unexpected direction on the way to the counter") end
            centerPos = {x = x, z = z}
        end,
        HealParty = function()
            assert(not fighting and math.abs(chen.x - lane) + math.abs(chen.z - 11) == 1)
            assert(chen.dir == (lane == 6 and 2 or 1))
            assert(messages[#messages]:find("soigner"))
            heals = heals + 1
            return true
        end,
        GetPlayer = function()
            if zone == 439 then return {position = centerPos} end
            return {position = state.activeScene == "blue" and {x = lane, z = 11} or {x = 7, z = 4}}
        end,
        ShowMessage = function(text)
            assert(ready)
            if zone == 439 and not blocked and text:find("commande") then
                assert(centerPos.x == 9 and centerPos.z == 16 and bag[627] == 1)
            end
            messages[#messages + 1] = text
            return true
        end,
        ControlNPC = function(name, object)
            if name == "chen" then assert(object == 0) return chen end
            if name == "mom" then return mom end
            if name == "blue" then
                assert(zone == 433)
                return rival
            end
        end,
        Zone = function() return zone end, FieldReady = function() return ready end,
        GivePokedex = function() grants = grants + 1 return true end,
        NationalDexSet = function() return 0 end,
    },
}
dofile("mods/kanto/main.lua")

for _, legacy in ipairs({"done", "1:done", "1:waiting"}) do
    saved = legacy
    emit("save.load")
    assert(state.blueBattleCompleted and not state.chenParcel)
end

local function advance(untilDone)
    for _ = 1, 40 do
        if untilDone() then return end
        emit("frame")
    end
    error("Scene stalled: " .. tostring(state.activeScene))
end

local function finish()
    advance(function() return not emit("menu.open") end)
    assert(not deferred)
end

local function finishReward(sprite)
    advance(function() return not ready end)
    assert(rewards[#rewards] == sprite)
    local count = #messages
    for _ = 1, 200 do emit("frame") end
    assert(#messages == count and emit("menu.open") and deferred)
    ready = true
    finish()
    assert(#messages > count)
end

for run, outcome in ipairs({1, 2, 1}) do
    emit("game.new")
    enter(431)
    enter(430)
    advance(function() return mom.state == "playing" end)
    emit("frame")
    assert(not asking)
    mom.state = "done"
    advance(function() return asking end)
    local count = #messages
    emit("confirm.done", {ticket = 41, answer = 0})
    emit("frame")
    assert(#messages == count)
    emit("confirm.done", {ticket = 42, answer = outcome - 1})
    asking = false
    finish()
    assert(#messages == count + 3 - outcome and state.momIntroCompleted and mom.dir == 1)

    enter(433)
    finish()
    assert(state.starterChoice1g == 2)
    assert(messages[#messages - 1]:find("Route 1") and messages[#messages - 1]:find("colis"))
    assert(messages[#messages - 2]:find("Centre Pokémon de Jadielle"))
    reload()
    enter(439)
    assert(not state.chenParcel and not emit("menu.open"))
    enter(433)
    lane = run + 5
    emit("frame")
    assert(rival and chen)
    emit("player.step", {zone = zone, x = lane, z = 11, dir = 1})
    advance(function() return fighting end)
    emit("battle.end", {trainer_id = {1}, outcome = outcome})
    fighting = false
    finish()
    assert(state.blueBattleCompleted and exits == run and not rival)
    assert(heals == run and chen.x == 7 and chen.z == 3 and chen.dir == 1)
    enter(431)
    enter(433)
    ready = false
    emit("frame")
    assert(rival and not emit("menu.open"))
    ready, busy = true, true
    emit("frame")
    assert(rival and not emit("menu.open"))
    busy = false
    emit("frame")
    assert(not rival and chen)
    rival = labActor(6, 4)
    reload()
    emit("frame")
    assert(not rival and chen)
    emit("player.step", {zone = zone, x = 7, z = 4})
    assert(not emit("npc.talk", {zone = 439, object_id = 0}))
    assert(not emit("npc.talk", {zone = zone, object_id = 1}))
    assert(not emit("menu.open"))
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    finish()
    assert(messages[#messages]:find("Centre Pokémon de Jadielle"))
    local afterReminder = #messages
    for i = 1, 60 do
        emit("player.step", {zone = zone, x = 7, z = 4, dir = i % 4})
        emit("frame")
    end
    assert(#messages == afterReminder and not emit("menu.open"))
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    finish()
    assert(#messages == afterReminder + 1)
    emit("player.step", {zone = zone, x = 7, z = 11, dir = 1})
    assert(not emit("menu.open"))

    enter(439)
    ready = false
    emit("frame")
    assert(emit("menu.open") and not state.chenParcel)
    ready = true
    bag.full = true
    finish()
    assert(centerPos.x == 9 and centerPos.z == 16)
    assert(not state.chenParcel and bag[627] == 0 and exits == run)
    reload()
    assert(not state.chenParcel and state.blueBattleCompleted)
    bag.full = false
    enter(439)
    local before = #messages
    finishReward(627)
    assert(messages[before + 1]:find("^Vendeur"))
    assert(exits == run)
    assert(bag[627] == 1)
    if outcome == 2 then bag[627] = 0 end -- Legacy save without the bag item.
    reload()
    emit("frame")
    assert(bag[627] == 1 and bag[459] == 1)
    assert(state.chenParcel == "carrying" and state.blueBattleCompleted)
    enter(439)
    assert(not emit("menu.open"))
    enter(433)
    emit("frame")
    assert(not rival and not emit("menu.open"))
    emit("player.step", {zone = zone, x = 7, z = 5})
    assert(not emit("menu.open"))
    emit("player.step", {zone = zone, x = 7, z = 4})
    assert(not emit("npc.talk", {zone = zone, object_id = 1}))
    assert(not emit("menu.open") and bag[627] == 1)
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    assert(emit("menu.open"))
    local first = #messages + 1
    finishReward("pokedex")
    assert(not rival and chen)
    for i = first, #messages do assert(not messages[i]:find("Blue")) end
    assert(#rewards == 2 * run)
    reload()
    assert(state.chenParcel == "delivered")
    enter(439)
    enter(433)
    emit("player.step", {zone = zone, x = 7, z = 4})
    emit("frame")
    assert(not emit("npc.talk", {zone = zone, object_id = 0}))
    assert(not rival and chen and not emit("menu.open") and grants == run)
    assert(bag[627] == 0 and bag[459] == 1)
end
saved = "1:done"
emit("save.load")
enter(439)
ready = false
emit("frame")
assert(deferred and emit("menu.open"))
enter(431)
ready = true
emit("frame")
assert(not deferred and not emit("menu.open") and not state.chenParcel)
blocked = true
enter(439)
for _ = 1, 120 do
    if not ready then break end
    emit("frame")
end
finishReward(627)
assert(bag[627] == 1 and not emit("menu.open"))
print("Kanto scenes OK")
