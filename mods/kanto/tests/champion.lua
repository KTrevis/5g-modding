-- lua mods/kanto/tests/champion.lua
package.path = "mods/kanto/?.lua;" .. package.path
local state, hooks, entries, actors = {}, {}, {}, {}
local zone, saved, starts, left = 760, "", 0, 0
local gate = true -- The arch is a wall for the actors.
local tick, player, expected, battle, outcome, healed
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
local function step(dx, dz) return function(n) return {dx, dz, n} end end
local function spawn(spec)
    local a = {x = spec.x, z = spec.z, dir = spec.dir, object = 0x8000}
    actors[spec.id] = a
    function a:Inspect() return self end
    function a:Face(dir) self.dir = dir end
    function a:Despawn()
        if spec.id == "maitre-oak" and self.z == 3 then
            assert(gate and self.x == 6 and player.x == 5 and player.z == 6 and state.leagueStage == 6)
            left = left + 1
        end
        actors[spec.id] = nil
    end
    function a:Play(steps)
        for _, s in ipairs(steps) do
            for _ = 1, s[3] do
                self.x, self.z = self.x + s[1], self.z + s[2]
                assert(self.x ~= player.x or self.z ~= player.z)
                assert(self.x ~= 6 or self.z ~= 10)
                assert(self.x ~= 6 or self.z ~= 3 or not gate)
            end
        end
        self.state = "done"
        return true
    end
    return a
end
local lines = {}
local music = 1018
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        CopyTrainer = function(name, source, slots, lines, intro, seed)
            assert(source == (name == "Blue" and 591 or 434) and seed == source)
            assert(lines[1] and not intro and #slots == 6)
            return 616 + source
        end,
        FieldMusic = function() return music end,
        ChangeMusic = function(id) music = id return true end,
        Move = {right = step(1,0), up = step(0,-1), down = step(0,1), sequence = function(s) return s end},
        Zone = function() return zone end, FieldReady = yes, GetInventory = function() return {} end,
        ShowMessage = function(line) lines[#lines + 1] = line return true end, GetPlayer = function() return {position = player} end,
        GetPlayerFacing = function() return player.dir end,
        HoldDirections = function(dir)
            if not dir then return end
            player.dir = dir
            local x = player.x + ({[0]=0,0,-1,1})[dir]
            local z = player.z + ({[0]=-1,1,0,0})[dir]
            for _, actor in pairs(actors) do if actor.x == x and actor.z == z then return end end
            player.x, player.z = x, z
        end,
        OnZoneEnter = function(id, fn) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        PartyCount = function() return 1 end,
        SetTileCollision = function(x, z, mode)
            assert(x == 6 and z == 3 and (mode == "open" or mode == "default"))
            gate = mode == "default"
            return true
        end,
        HealParty = function() healed = true return true end,
        Warp = function(id,x,z,dir)
            assert(healed and id == 755 and x == 6 and z == 21 and dir == 0)
            zone = id
            return true
        end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(music == (class == 117 and "HGSS:SEQ_1088" or 1018))
            assert(row == 616 + (name == "Blue" and 591 or 434))
            assert(class == 117 and name == (state.rivalName or "Blue"))
            assert(player.x == 6 and player.z == 11 and player.dir == 0)
            for i, species in ipairs(expected) do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == species and e.level == (state.seviiComplete and {72,73,72,73,73,75} or {59,57,59,59,61,63})[i])
                assert(e.item == (i == 6 and 158 or 0) and e.ability and e.move1 and e.move2 and e.move3)
            end
            starts, battle = starts + 1, row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, _, update)
    tick = update
end, {playerIdle = yes, position = function() return nil end})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = {foughtRedLeague = "boolean", leagueStage = "number", leagueChampion = "boolean",
    starterChoice1g = "number", rivalName = "string"}}
package.loaded["zones.pallet.intro"] = {rival = function() return state.rivalName or "Blue" end, player = function() return "Leaf" end}
require("zones.league.champion")
require = nil -- The engine only allows it at load time.
Q.register()

local function finish()
    for _ = 1, 200 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then assert(music == 1018) return end
    end
    error("Champion scene stalled")
end

local function reload(result)
    zone, actors, player, outcome, healed = 760, {}, {x=6, z=19, dir=0}, result, false
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    assert(entries[zone]() ~= false)
    finish()
end
state.leagueStage = 4
reload(0)
assert(zone == 755 and starts == 0 and state.leagueStage == 0)
for i, team in ipairs({{18,65,112,103,130,6}, {214,65,248,59,103,9}, {18,65,112,130,59,3}}) do
    expected, state.starterChoice1g, state.rivalName = team, i, i == 2 and "Rudy" or nil
    state.foughtRedLeague = true
    state.leagueChampion = i > 1
    state.seviiComplete = i == 2
    for _, result in ipairs({1,4,0}) do
        state.leagueStage = 5
        lines = {}
        reload(result)
        assert(state.leagueChampion == (i > 1))
        if result == 0 then
            local text = table.concat(lines, " ")
            assert((text:find("Red got here before you") ~= nil) == (i == 1))
            assert(text:find((state.rivalName or "Blue") .. ", I'm disappointed"))
            assert(text:find("love and trust") and text:find("bond you share"))
            assert(state.leagueStage == 6 and player.x == 6 and player.z == 3)
            reload(0)
            assert(player.z == 3 and not actors["maitre-oak"])
        else
            assert(zone == 755 and state.leagueStage == 0)
        end
    end
end
assert(starts == 9 and left == 6)
-- Placement may finish after the map entry callback.
local G = Mod.Game
local function delayed(delay)
    zone, actors, player, outcome = 760, {}, {x=6, z=19, dir=0}, 0
    state.leagueStage = 5
    local count = starts
    emit("route.change", {zone = zone})
    G.SpawnNPC = function() return nil, "busy" end
    assert(not entries[zone]())
    for _ = 1, delay do tick() end
    G.SpawnNPC = spawn
    assert(entries[zone]())
    if delay > 16 then
        assert(not Q.active())
        emit("player.step", {zone=zone, x=6, z=19})
        player.z = 18
        emit("player.step", {zone=zone, x=6, z=18})
    end
    finish()
    assert(not Q.active() and starts == count + 1 and player.z == 3 and state.leagueStage == 6)
end
delayed(1)
delayed(50)
-- Oak's failed first movement must not leave a duplicate or replay the battle.
local before = starts
G.SpawnNPC = function(spec)
    local actor = spawn(spec)
    if spec.id == "maitre-oak" then
        function actor:Play() return false end
    end
    return actor
end
reload(0)
assert(not actors["maitre-oak"] and state.leagueStage == 6 and player.z == 11)
G.SpawnNPC = spawn
emit("player.step", {zone=zone, x=6, z=11})
player.z = 12
emit("player.step", {zone=zone, x=6, z=12})
finish()
assert(starts == before and not actors["maitre-oak"] and player.z == 3)
print("Champion OK")
