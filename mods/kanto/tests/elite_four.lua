-- From the repository root, run lua mods/kanto/tests/elite_four.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, state, actors, blocked = {}, {}, {}, {}, {}
local zone, pos, tick, interact, outcome, battle, warp
local saved, starts, heals = "", 0, 0
local teams = {
    Lorelei = {{87,52},{91,51},{80,52},{124,54},{131,54}},
    Bruno = {{95,51},{107,53},{106,53},{95,54},{68,56}},
    Agatha = {{94,54},{42,54},{93,53},{24,56},{94,58}},
    Lance = {{130,56},{148,54},{148,54},{142,58},{149,60}},
}
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
local function spawn(spec)
    assert(spec.zone == zone and spec.x == 6 and spec.z == (zone == 757 and 11 or 10))
    local actor = {object = 32768, x = spec.x, z = spec.z, dir = spec.dir}
    function actor:Face(dir) self.dir = dir return true end
    function actor:Inspect() return self end
    function actor:IsValid() return true end
    actors[spec.id] = actor
    return actor
end
Mod = {
    Session = state, DeferReload = yes,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, GetInventory = function() return {} end,
        GetPlayer = function() return {position = pos} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        SetTileBlocked = function(x,z,b) blocked[x*100+z] = b return true end,
        HoldDirections = function(dir)
            if dir then
                pos.x = pos.x + ({[0]=0,0,-1,1})[dir]
                pos.z = pos.z + ({[0]=-1,1,0,0})[dir]
            end
        end,
        ShowMessage = function(line)
            if pos.x == 5 and line:match("^(%w+):") then assert(actors["league-" .. line:match("^(%w+):")].dir == 2) end
            return true
        end,
        PartyCount = function() return 1 end,
        HealParty = function() heals = heals + 1 return true end,
        Warp = function(z,x,y,d) assert(z==755 and x==16 and y==13 and d==0) warp=z return true end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(row == zone - 528 and class == zone - 678 and state.leagueStage == zone - 755)
            starts = starts + 1
            for index, mon in ipairs(teams[name]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] + (state.seviiComplete and 10 or 0) and e.item == 0 and e.form == 0)
                assert(e.move1 and e.move2 and e.move3 and e.ability)
                assert(e.move4 ~= 0 and (not state.seviiComplete or e.move4 == 182))
            end
            battle = row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = {leagueStage = "number", leagueChampion = "boolean", seviiComplete = "boolean"}}
require("elite_four")
Q.register()
local function finish()
    for _ = 1, 200 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then return end
    end
    error("Scene stalled")
end
local function enter(x,z)
    actors, blocked, pos, warp = {}, {}, {x=x,z=z}, nil
    emit("route.change", {zone = zone})
    assert(entries[zone]() ~= false)
    finish()
    assert(blocked[620])
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(pos.x,pos.z)
    assert(state.leagueChampion)
end
local function talk(name)
    pos = {x=5,z=zone == 757 and 11 or 10}
    assert(interact({zone=zone,object_id=32768}))
    finish()
    assert(actors["league-" .. name].dir == 1)
end
state.leagueChampion = true
for stage,name in ipairs({"Lorelei","Bruno","Agatha","Lance"}) do
    zone = 755 + stage
    state.leagueStage = stage - 1
    enter(6,19)
    assert(warp == 755 and state.leagueStage == 0)
    for _,result in ipairs({1,4,0}) do
        state.seviiComplete = result == 0
        outcome, state.leagueStage = result, stage
        local count, healed = starts, heals
        enter(6,19)
        assert(pos.x == 6 and pos.z == (stage == 4 and 11 or stage == 2 and 14 or 13))
        if stage < 4 then
            assert(blocked[604] and starts == count)
            emit("player.step",{zone=zone,x=6,z=18})
            pos = {x=6,z=19}
            emit("player.step",{zone=zone,x=6,z=19})
            finish()
            assert(pos.z == 18)
            reload()
            assert(pos.z == 18 and state.leagueStage == stage and blocked[604])
            talk(name)
        end
        assert(starts == count + 1 and state.leagueChampion)
        if result == 0 then
            assert(not warp and not blocked[604] and state.leagueStage == stage + 1)
            reload()
            talk(name)
            assert(not blocked[604] and starts == count + 1)
        else
            assert(warp == 755 and state.leagueStage == 0 and heals == healed + 1)
        end
    end
end
-- A missed warp must neither strand the player nor permit an immediate rematch.
local G = Mod.Game
local warpHome, setGate = G.Warp, G.SetTileBlocked
zone, state.leagueStage, outcome = 756, 1, 1
local attempts = 0
G.Warp = function(...)
    attempts = attempts + 1
    if attempts == 1 then return false end
    return warpHome(...)
end
enter(6, 19)
talk("Lorelei")
assert(warp == 755 and attempts == 2 and state.leagueStage == 0)
state.leagueStage = 1
enter(6, 19)
G.Warp = function() return false end
talk("Lorelei")
assert(not warp and state.leagueStage == 0)
local count = starts
G.Warp = warpHome
talk("Lorelei")
assert(warp == 755 and starts == count)

-- The victory remains valid while the north gate is jammed.
for _, persistent in ipairs({false, true}) do
    state.leagueStage, outcome, attempts = 1, 0, 0
    enter(6, 19)
    G.SetTileBlocked = function(...)
        attempts = attempts + 1
        if persistent or attempts == 1 then return false end
        return setGate(...)
    end
    talk("Lorelei")
    assert(state.leagueStage == 2 and blocked[604] == persistent and blocked[620])
    G.SetTileBlocked = setGate
    if persistent then
        pos = {x=6, z=5}
        assert(interact {zone=zone, x=6, z=4})
        finish()
    end
    count = count + 1
    assert(not blocked[604] and starts == count)
end
print("Conseil OK")
