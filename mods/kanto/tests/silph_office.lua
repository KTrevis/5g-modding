-- From the repository root, run lua mods/kanto/tests/silph_office.lua
package.path = "mods/kanto/?.lua;" .. package.path
local presented = {}
local hooks, entries, state, actors, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 487, "", {}
local tick, interact, battle, ask, answer, blocked, destination
local outcome, whiteouts, starts, rewards = 0, 0, {}, {}
local released, gifts = 0, 0
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function move(dx, dz)
    return function(n) return {dx, dz, n} end
end
local function spawn(spec)
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z, sprite = spec.sprite}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    actors[spec.id] = actor
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            for _ = 1, step[3] do
                self.x, self.z = self.x + step[1], self.z + step[2]
                assert(self.x ~= pos.x or self.z ~= pos.z)
            end
        end
        if spec.id == "silph-rival" or spec.id == "silph-red" then assert(self.x == 21 and self.z == 4)
        elseif spec.sprite and spec.sprite >= 0x3126 and spec.sprite <= 0x3128 then assert(self.x == 21 and self.z == 8)
        elseif spec.id == "silphTrainer29" then assert(self.x == 20 and self.z == 4)
        else assert(self.x == 9 and self.z == 6) end
        self.state = "done"
        return true
    end
    function actor:Face(dir) self.dir = dir return true end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
local currentParty, faintOnWin
local lead = {isEgg = 0, hp = 100}
local music = 1018
Mod = {
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        FieldMusic = function() return music end,
        ChangeMusic = function(id) music = id return true end,
        Move = {left = move(-1,0), right = move(1,0), up = move(0,-1), down = move(0,1),
            sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = {x = pos.x, z = pos.z}} end,
        HoldDirections = function(dir)
            if dir then
                local step = ({[0]={0,-1},{0,1},{-1,0},{1,0}})[dir]
                pos.x, pos.z = pos.x + step[1], pos.z + step[2]
            end
            return true
        end,
        SetTileBlocked = function(x, z, value)
            assert(x == 22 and z == 7)
            blocked = value
            return true
        end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        PartyCount = function() return 1 end,
        GetParty = function() return {lead} end,
        ShowMessage = yes,
        ShowReward = function(id, title, caption, jingle)
            if type(id) == "table" then
                assert(id.species == 131 and state.gotLapras and caption == "Lv. 25" and jingle == 1304)
                table.insert(presented, title)
            else
                rewards[id] = (rewards[id] or 0) + 1
            end
            return true
        end,
        Ask = function() ask = true return 33 end,
        GivePokemon = function(species, level)
            assert(species == 131 and level == 25)
            if destination then gifts = gifts + 1 end
            return destination
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        DefineTrainer = function(name, class, party, defeat, ai, rate)
            assert(name == "Executives" and class == 123 and #party == 3)
            assert(ai == 7 and rate == 12 and #defeat > 0)
            return 616
        end,
        StartTrainerDuel = function(row, name, class, _, allies)
            if class == 123 then
                assert(music == "HGSS:SEQ_1088" and pos.x == 18 and pos.z == 6)
                assert(actors["silph-red"].dir == 1 and actors["silph-rival"].dir == 1)
                assert(table.concat(allies.names, "/") == "Red/" .. (state.rivalName or "Blue") .. "/Ariana/Archer/Petrel")
                assert(#allies == 2 and allies[1][1] == currentParty.red and allies[2][1] == currentParty.blue)
                for _, mon in ipairs(allies) do assert(#mon == 6 and mon[2] == 37) end
            else
                assert(music == 1018 and not allies)
            end
            assert(row == currentParty.row and class == currentParty.class and name == currentParty.name)
            for i, mon in ipairs(currentParty) do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2])
                assert(e.ability and e.move1 and e.item == 0 and e.form == 0)
            end
            starts[#starts + 1], battle = name, row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes, position = function() return nil end})
local Q = require("mods.scenario-kit.quest")
local fields = require("campaign.fields.silph_office_fields")
fields.starterChoice1g, fields.rivalName = "number", "string"
Q.state {fields = fields}
package.loaded["zones.saffron.silph"] = {liberate = function()
    assert(state.beatSilphBoss and not actors["silph-boss"])
    released = released + 1
end}
require("zones.saffron.silph_office")
Q.register()
local function finish()
    for _ = 1, 200 do
        tick()
        if battle then
            if faintOnWin and outcome == 0 then lead.hp = 0 end
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if ask then emit("confirm.done", {ticket = 33, answer = answer}) ask = nil end
        if not Q.active() then assert(music == 1018) return end
    end
    error("Scene stalled: " .. tostring(Q.active()))
end
local function enter(id)
    local prev = zone
    zone, actors = id, {}
    emit("route.change", {zone = id, prev_zone = prev})
    assert(entries[id]() ~= false)
    finish()
    emit("player.step", {zone = zone, x = 0, z = 0})
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(id)
    assert(interact({zone = zone, object_id = id == 0 and 0 or actors[id].object}))
    finish()
end
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end
for i, group in ipairs({{9,6}, {3,9}, {6,3}}) do
    state.starterChoice1g, state.rivalName = i, i == 2 and "Rudy" or nil
    state.beatSilphRival = nil
    currentParty = {row = 616, class = 123, name = "Executives", red = group[1], blue = group[2],
        {110,35}, {229,38}, {24,35}}
    enter(487)
    for n, id in ipairs({"silph-ariana", "silph-archer", "silph-petrel"}) do
        local a = actors[id]
        assert(a.x == 16+n and a.z == 8 and a.sprite == 0x3125+n)
    end
    talk(0)
    assert(blocked and gifts == 0)
    lead.hp = 0
    step(16+i,5)
    assert(blocked and not state.beatSilphRival and whiteouts == i-1)
    lead.hp = 100
    step(20,5)
    outcome = 1
    step(16+i,5)
    assert(blocked and not state.beatSilphRival and whiteouts == i)
    reload()
    outcome = 0
    faintOnWin = i == 3
    step(16+i,5)
    assert(whiteouts == i + (faintOnWin and 1 or 0))
    faintOnWin, lead.hp = false, 100
    assert(state.beatSilphRival and not actors["silph-rival"] and not actors["silph-red"] and not blocked)
    assert(not actors["silph-archer"] and not actors["silph-petrel"] and not actors["silph-ariana"])
    reload()
    assert(not actors["silph-rival"] and not blocked)
end
answer = 2
talk(0)
answer = 1
talk(0)
assert(not state.gotLapras and gifts == 0)
enter(491)
talk(0)
assert(not state.gotMasterBall)
currentParty = {row = 13, class = 112, name = "Giovanni", {33,37}, {115,35}, {111,37}, {31,41}}
outcome = 1
step(12,14)
assert(not state.beatSilphBoss and released == 0 and whiteouts == 5)
reload()
outcome = 0
spawn {zone = 491, id = "silphTrainer29", x = 23, z = 12}
spawn {zone = 491, id = "silphTrainer30", x = 9, z = 17}
step(13,14)
assert(not actors.silphTrainer30 and actors.silphTrainer29.state == "done")
assert(state.beatSilphBoss and released == 1 and not state.gotMasterBall)
bag.full = true
talk(0)
assert(not state.gotMasterBall and not rewards[1])
reload()
assert(not actors["silph-boss"])
bag.full = false
talk(0)
reload()
talk(0)
assert(state.gotMasterBall and bag[1] == 1 and rewards[1] == 1)
enter(487)
destination = "box"
talk(0)
reload()
talk(0)
assert(gifts == 1 and state.gotLapras)
assert(table.concat(presented, ",") == "Lapras")
print("Silph triple variants, panel, boss, liberation, Lapras, Master Ball, retries and reloads OK")
