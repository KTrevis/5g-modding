-- lua mods/kanto/tests/route22.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, state, actors = {}, {}, {}, {}
local zone, saved, position, badge = 748, "", {}, 0
local tick, battle, expected, outcome, blocked
local starts, whiteouts = 0, 0
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
local function move(dx, dz) return function(n) return {dx, dz, n} end end
local function spawn(spec)
    local a = {x = spec.x, z = spec.z, dir = spec.dir, object = 0x8000}
    actors[spec.id] = a
    function a:Inspect() return self end
    function a:IsValid() return actors[spec.id] == self end
    function a:Despawn()
        if spec.id == "route22-rival" and outcome == 0 then
            assert(self.x == (state.beatGiovanniGym and 16 or 31))
        end
        actors[spec.id] = nil
        return true
    end
    function a:Play(steps)
        for _, step in ipairs(steps) do
            for _ = 1, step[3] do
                self.x, self.z = self.x + step[1], self.z + step[2]
                local onRoad = self.z == 176 or self.z == 177
                if self.x == 27 or self.x == 28 then
                    assert(self.z == 182, "Blue must go south of the trees")
                elseif not onRoad then
                    assert((self.x == 26 or self.x == 29) and self.z > 177 and self.z <= 182)
                end
                assert(self.x ~= position.x or self.z ~= position.z)
            end
        end
        return true
    end
    return a
end
local music = 1018
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        FieldMusic = function() return music end,
        ChangeMusic = function(id) music = id return true end,
        Move = {left = move(-1,0), right = move(1,0), up = move(0,-1), down = move(0,1),
            sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = yes, HoldDirections = yes, GetInventory = function() return {} end, ShowMessage = yes,
        GetPlayer = function() return {position = position} end,
        OnZoneEnter = function(id, fn) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        BadgeHas = function(i) assert(i == 0) return badge end,
        SetTileBlocked = function(x,z,v) assert(x == 8 and z == 7) blocked = v return true end,
        PartyCount = function() return 1 end,
        Whiteout = function()
            whiteouts = whiteouts + 1
            zone, music = 430, 2076
            return 0
        end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(music == (class == 103 and 1087 or 1018))
            assert(row == (#expected == 2 and 33 or 434))
            assert(class == 103 and name == (state.rivalName or "Blue"))
            local a = actors["route22-rival"]
            assert(a.x == 24 and a.z == position.z)
            for i, mon in ipairs(expected) do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.move1 and e.ability)
            end
            starts, battle = starts + 1, row
            return true
        end,
    },
}
Mod.Quest = assert(loadfile("eidos/sdk/lua/quest.lua"))(function(_, _, update)
    tick = update
end, {playerIdle = yes, position = function() return nil end})
local Q = Mod.Quest()
Q.state {fields = {beatGiovanniGym = "boolean", beatBrock = "boolean", chenParcel = "string",
    beatRoute22Early = "boolean", beatRoute22Final = "boolean", starterChoice1g = "number", rivalName = "string"}}
require("route22")
Q.register()
local function enter(id)
    zone, actors, music = id, {}, 1018
    assert(entries[id]() ~= false)
    tick()
    emit("player.step", {zone = zone, x = 0, z = 0})
end
local function step(z)
    position = {x = 25, z = z}
    emit("player.step", {zone = zone, x = 25, z = z})
    for _ = 1, 200 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then
            assert(music == (zone == 430 and 2076 or 1018))
            return
        end
    end
    error("Route 22 scene stalled")
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(748)
end
enter(748)
step(176)
assert(starts == 0)
for i, group in ipairs({{4,102,130,6}, {7,58,102,9}, {1,130,58,3}}) do
    state.starterChoice1g, state.rivalName = i, i == 2 and "Rudy" or nil
    state.chenParcel, state.beatGiovanniGym, state.beatBrock = "delivered", nil, nil
    state.beatRoute22Early, state.beatRoute22Final = nil, nil
    for _, late in ipairs({false, true}) do
        local flag = late and "beatRoute22Final" or "beatRoute22Early"
        if late then
            state.beatBrock = true
            if i ~= 1 then state.beatRoute22Early = nil end
            enter(748)
            assert(not actors["route22-rival"])
            state.beatGiovanniGym = true
        end
        expected = late and {{18,47},{111,45},{group[2],45},{group[3],47},{65,50},{group[4],53}}
            or {{16,9},{group[1],8}}
        enter(748)
        outcome = 1
        step(176)
        assert(not state[flag])
        reload()
        outcome = 0
        step(177)
        assert(state[flag] and not actors["route22-rival"])
        reload()
        assert(state[flag] and not actors["route22-rival"])
        step(176)
    end
end
assert(starts == 12 and whiteouts == 6)
enter(749)
assert(blocked)
badge = 1
enter(749)
assert(not blocked)
print("Route 22 OK")
