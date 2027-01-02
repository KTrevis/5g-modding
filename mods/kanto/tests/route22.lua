-- lua mods/kanto/tests/route22.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, state, actors = {}, {}, {}, {}
local zone, saved, position, badge = 748, "", {}, 0
local tick, interact, battle, expected, outcome, blocked
local starts, whiteouts = 0, 0
local music = 1018
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
local function move(dx, dz) return function(n) return {dx, dz, n} end end
local function spawn(spec)
    local a = {x = spec.x, z = spec.z, dir = spec.dir, object = 0x8000}
    actors[spec.id] = a
    function a:Alert()
        assert(self.x == 19 and self.z == 176, "Blue must notice the player before walking")
        assert(music == "HGSS:SEQ_1088", "Blue's theme must start with his alert")
        self.alert, self.moving = 30, true
        return true
    end
    function a:Inspect()
        if self.moving then
            self.alert = self.alert - 1
            self.moving = self.alert > 0
        end
        if self.state == "playing" then
            self.remaining = self.remaining - 1
            if self.remaining == 0 then self.state = "done" end
        end
        return self
    end
    function a:Face(dir) self.dir = dir return true end
    function a:Pause() self.state = "paused" end
    function a:IsValid() return actors[spec.id] == self end
    function a:Despawn()
        if spec.id == "route22-rival" and outcome == 0 then
            assert(self.state == "done", "Blue disappeared before finishing his walk")
            if state.beatGiovanniGym then
                assert(self.x == (position.x == 25 and 13 or 11))
            else
                assert(self.x == 41)
            end
        end
        actors[spec.id] = nil
        return true
    end
    function a:Play(steps)
        assert(not self.moving, "Blue walked during his alert")
        if self.x == 19 and position.x == 25 then assert(self.alert == 0, "Blue skipped his alert") end
        self.state, self.remaining = "playing", 0
        for _, step in ipairs(steps) do
            self.remaining = self.remaining + (step.run and 8 or 16) * step[3]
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
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        FieldMusic = function() return music == "HGSS:SEQ_1088" and 2253 or music end,
        ChangeMusic = function(id) music = id return true end,
        Move = {left = move(-1,0), right = move(1,0), up = move(0,-1), down = move(0,1),
            run = function(dir, n)
                local step = ({[0] = {0,-1}, {0,1}, {-1,0}, {1,0}})[dir]
                return {step[1], step[2], n, run = true}
            end,
            sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = yes, HoldDirections = yes, GetInventory = function() return {} end, ShowMessage = yes,
        GetPlayer = function() return {position = position} end,
        OnZoneEnter = function(id, fn) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        BadgeHas = function(i) assert(i == 0) return badge end,
        SetTileBlocked = function(x,z,v) assert(x == 8 and z == 4) blocked = v return true end,
        PartyCount = function() return 1 end,
        Whiteout = function()
            whiteouts = whiteouts + 1
            zone, music = 430, 2120
            return 0
        end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class, theme)
            if class == 117 then assert(theme == 2284, "Blue needs the HGSS battle theme") end
            assert(music == (class == 117 and "HGSS:SEQ_1088" or 1018))
            assert(row == (#expected == 2 and 33 or 434))
            assert(class == 117 and name == (state.rivalName or "Blue"))
            local a = actors["route22-rival"]
            if position.x == 25 then assert(a.x == 24 and a.z == position.z)
            else assert(a.x == 19 and a.z == 176) end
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
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes, position = function() return nil end})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = {beatGiovanniGym = "boolean", beatBrock = "boolean", chenParcel = "string",
    beatRoute22Early = "boolean", beatRoute22Final = "boolean", starterChoice1g = "number", rivalName = "string"}}
require("zones.viridian.route22")
Q.register()
local function enter(id)
    zone, actors, music = id, {}, 1018
    assert(entries[id]() ~= false)
    tick()
    emit("player.step", {zone = zone, x = 0, z = 0})
end
local function step(z, talkX)
    position = {x = talkX or 25, z = z}
    if talkX then
        assert(interact {zone = zone, object_id = actors["route22-rival"].object})
    else
        emit("player.step", {zone = zone, x = 25, z = z})
    end
    for _ = 1, 700 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then
            assert(music == (zone == 430 and 2120 or 1018))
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
        expected = late and {{18,47},{111,45},{group[2],45},{group[3],45},{65,47},{group[4],53}}
            or {{16,9},{group[1],9}}
        enter(748)
        outcome = 1
        step(176)
        assert(not state[flag])
        reload()
        outcome = 0
        step(i == 1 and 176 or 177)
        assert(state[flag] and not actors["route22-rival"])
        reload()
        assert(state[flag] and not actors["route22-rival"])
        step(176)
        -- Direct talks from behind and from the side bypass the approach.
        state[flag] = nil
        enter(748)
        step(i == 2 and 177 or 176, 17 + i)
        assert(state[flag] and not actors["route22-rival"])
    end
end
assert(starts == 18 and whiteouts == 6)
enter(749)
assert(blocked)
badge = 1
enter(749)
assert(not blocked)
print("Route 22 OK")
