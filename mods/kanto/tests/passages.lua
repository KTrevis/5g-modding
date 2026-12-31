-- From the repository root, run lua mods/kanto/tests/passages.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, barriers, bag = {}, {}, {}, {}, {}, {}
local zone, saved, pos = 471, "", {x = 0, z = 0}
local tick, interact, battle, asking, result, choice, answer = nil, nil, nil, nil, 0, 1, 1
local starts, whiteouts, trades = 0, 0, 0
local party, boarders, failure, eggReady = {}, {}, nil, false
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    if failure then return false end
    self[id] = self:Count(id) + 1
    return true
end
function bag:Remove(id)
    assert(self:Count(id) > 0)
    if failure then return false end
    self[id] = self[id] - 1
    return true
end
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = other + 1
    end
    local actor = {object = 0x8000 + other, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
local function member(species)
    local mon = {species = species, item = 0, level = 14, personality = species + 100, IsValid = yes}
    function mon:Name() return "Test" end
    function mon:Trade(offer)
        assert(self.species == offer.wanted and offer.wanted == 32)
        assert(offer.species == 29 and offer.nickname == "SPOT" and offer.female)
        if failure then return false end
        trades = trades + 1
        self.species = offer.species
        return true
    end
    return mon
end
local teams = {Finn = {20,7}, Mia = {16,19,25}, Roy = {16,13,10,13},
    Max = {16,21,20}, Tess = {16,16,16,16}, Nico = {20,12}}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, ShowMessage = yes, ShowReward = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        HoldDirections = function(dir)
            if not dir then return end
            pos.x = pos.x + ({[0]=0,0,-1,1})[dir]
            pos.z = pos.z + ({[0]=-1,1,0,0})[dir]
        end,
        SetTileBlocked = function(x, z, closed)
            barriers[x .. ":" .. z] = closed
            return true
        end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        Choose = function() return 7 end,
        TakeChoice = function(ticket) assert(ticket == 7) return choice end,
        PartyCount = function() return #party end,
        GetParty = function() return party end, GetPartyMember = function(i) return party[i] end,
        DaycareEggReady = function() return eggReady end,
        ReceiveDaycareEgg = function()
            assert(eggReady)
            if #party == 6 then return false end
            eggReady = false
            party[#party+1] = {isEgg = 1}
            return true
        end,
        DeclineDaycareEgg = function()
            assert(eggReady)
            eggReady = false
            return true
        end,
        GetDaycare = function(pair, index)
            assert(pair)
            return boarders[index or 1], "empty"
        end,
        DepositDaycare = function(slot, pid, pair)
            assert(pair and party[slot].personality == pid and #boarders < 2)
            if failure then return false, failure end
            boarders[#boarders+1] = {level = 15, personality = pid, price = 200, gained = 1,
                compatibility = 20, name = "Test", mon = table.remove(party, slot)}
            return true
        end,
        WithdrawDaycare = function(pid, price, pair, index)
            local quote = boarders[index]
            assert(pair and not eggReady and quote.personality == pid and quote.price == price)
            if failure then return nil, failure end
            party[#party+1] = table.remove(boarders, index).mon
            return #party
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name)
            local team = teams[name]
            assert(row == ({26,33,34})[#team - 1])
            for i = 2, #team do
                local e = {trainer_id = row, index = i - 2}
                emit("battle.trainer_mon", e)
                assert(e.species == team[i] and e.level == team[1] and e.move1 and e.ability)
            end
            starts, battle = starts + 1, row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes, position = function() return nil end,
})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = require("campaign.fields.passages_fields")}
require("zones.routes.passages")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = result})
            battle = nil
        end
        if asking then emit("confirm.done", {ticket = 33, answer = answer}) asking = nil end
        if not Q.active() then return end
    end
    error("Unfinished scene " .. Q.active())
end
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end
local function enter(id)
    zone, actors, barriers = id, {}, {}
    emit("route.change", {zone = id})
    if entries[id] then assert(entries[id]() ~= false) end
    step(0, 0)
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(id)
    assert(interact({zone = zone, object_id = actors[id].object}))
    finish()
end

local gates = {
    {471,175,130,0,1,4}, {710,7,3,0,-1,1}, {712,12,6,1,0,3}, {495,188,175,-1,0,3},
}
for _, g in ipairs(gates) do
    local id,x,z,dx,dz,width = table.unpack(g)
    enter(id)
    for lane = 0, width - 1 do
        local u,v = x + lane * math.abs(dz), z + lane * math.abs(dx)
        assert(barriers[u .. ":" .. v])
        step(u - dx, v - dz)
        assert(pos.x == u - 2*dx and pos.z == v - 2*dz)
        assert(not state.gaveSaffronDrink)
    end
end
enter(710)
state.teaFlask = true
talk("saffron-gate-710")
assert(not state.teaFlask and state.gaveSaffronDrink and not barriers["7:4"])
reload()
assert(state.gaveSaffronDrink)
for n = 30, 32 do
    emit("game.new")
    enter(471)
    for i = 30, 32 do bag[i] = i >= n and 2 or 0 end
    failure = "busy"
    talk("saffron-gate-471")
    assert(not state.gaveSaffronDrink and bag[n] == 2)
    failure = nil
    talk("saffron-gate-471")
    assert(state.gaveSaffronDrink and bag[n] == 1 and not barriers["175:130"])
    reload()
    for _, g in ipairs(gates) do
        enter(g[1])
        for _, on in pairs(barriers) do assert(not on) end
        talk("saffron-gate-" .. zone)
    end
    for i = n, 32 do assert(bag[i] == (i == n and 1 or 2)) end
end
-- The native desk attendants share the same unlock. No outdoor barrier
-- may be written into an indoor map, even during a drink handover.
emit("game.new")
bag[30], bag[31], bag[32] = 1, 0, 0
for _, office in ipairs({795, 796}) do
    enter(office)
    assert(interact({zone = office, object_id = 0}))
    finish()
    assert(state.gaveSaffronDrink and bag[30] == 0 and not next(barriers))
end
emit("game.new")
party = {member(25)}
enter(472)
talk("route5-daycare")
assert(#boarders == 0)
party[2] = member(32)
choice = 0
talk("route5-daycare")
assert(#boarders == 0)
choice = 1
for _, why in ipairs({"last","egg","stale"}) do
    failure = why
    talk("route5-daycare")
    assert(#boarders == 0 and #party == 2)
end
failure = nil
talk("route5-daycare")
assert(#boarders == 1 and #party == 1)
reload()
for _, why in ipairs({"funds","full","stale"}) do
    failure = why
    talk("route5-daycare")
    assert(#boarders == 1 and #party == 1)
end
failure = nil
talk("route5-daycare")
assert(#boarders == 0 and #party == 2)
party = {member(1), member(132), member(25)}
talk("route5-daycare")
assert(#boarders == 2 and #party == 1)
reload()
eggReady, answer = true, 2
for _, option in ipairs({0, 3}) do
    choice = option
    talk("route5-daycare")
    assert(eggReady and #boarders == 2)
end
answer = 1
for i = 2, 6 do party[i] = member(25) end
talk("route5-daycare")
assert(eggReady and #party == 6)
party[6] = nil
talk("route5-daycare")
assert(not eggReady and party[6].isEgg == 1 and #boarders == 2)
eggReady, answer, choice = true, 2, 2
talk("route5-daycare")
assert(not eggReady and #boarders == 2)
party, answer = {party[1]}, 1
talk("route5-daycare")
assert(#boarders == 1 and party[2].species == 132)
-- A second parent can also be left on a later visit.
reload()
talk("route5-daycare")
assert(#boarders == 2 and boarders[2].mon.species == 132)
choice = 0
talk("route5-daycare")
assert(#boarders == 2)
choice = 1
talk("route5-daycare")
assert(#boarders == 1 and party[2].species == 1)
talk("route5-daycare")
assert(#boarders == 0 and party[3].species == 132)
party = {member(32), member(25)}
enter(700)
for _, index in ipairs({0,2}) do
    choice = index
    talk("route5-trade")
    assert(not state.tradedSpot)
end
choice, failure = 1, "held"
talk("route5-trade")
assert(not state.tradedSpot)
failure = nil
talk("route5-trade")
reload()
talk("route5-trade")
assert(trades == 1 and party[1].species == 29 and party[1].item == 86 and state.tradedSpot)
enter(701)
for _, target in ipairs({{14,5,23},{16,48,61}}) do
    local x,z,id = table.unpack(target)
    local tile = {zone = zone, x = x, z = z}
    failure = "full"
    assert(interact(tile))
    finish()
    assert(not bag[id])
    failure = nil
    assert(interact(tile))
    finish()
    reload()
    assert(bag[id] == 1 and not interact(tile))
end
enter(702)
talk("route6-guide")
enter(515)
step(132,233)
assert(starts == 0)
result = 1
step(145,239)
assert(whiteouts == 1 and not state.beatRoute6Trainer6)
result = 0
step(143,239)
assert(starts == 1)
for _, tile in ipairs({{145,239},{133,227},{137,245},{138,246}}) do step(table.unpack(tile)) end
assert(starts == 5)
talk("beatRoute6Trainer1")
talk("beatRoute6Trainer2")
reload()
for i = 1, 6 do
    local key = "beatRoute6Trainer" .. i
    assert(state[key])
    talk(key)
end
assert(starts == 7 and not state.gaveSaffronDrink)
print("Saffron checkpoints, Day Care, SPOT and Route 6 OK")
