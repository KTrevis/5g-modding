-- From the repository root, run lua mods/kanto/tests/hideout.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 584, "", {x = 0, z = 0}
local tick, interact, battle, asking, result, answer = nil, nil, nil, nil, 0, 1
local starts, whiteouts, expected = 0, 0, 1
local walls, failure, slot = {}, false, 0
local stairX, stairZ, camera, sounds, busy = 19, 5.125, nil, {}, false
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
local function spawn(spec)
    local grunt = tonumber(spec.id:match("^hideoutRocket(%d+)$"))
    if grunt then assert(spec.sprite == (grunt % 2 == 0 and 12551 or 12550)) end
    assert(zone == spec.zone and not actors[spec.id])
    if spec.id == "beatHideoutBoss" then assert(spec.sprite == 12556) end
    slot = slot + 1
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
    end
    local actor = {object = 0x8000 + slot, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            self.x, self.z = self.x + step[1], self.z + step[2]
        end
        local target = {hideoutRocket1 = 14, hideoutRocket10 = 18, beatHideoutBoss = 20}
        assert(self.z == target[spec.id])
        self.state = "done"
        return true
    end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
local teams = {
    {20,20,41}, {21,96,66}, {21,20,20}, {20,88,109,109}, {19,19,20,20,19},
    {22,88,109}, {17,41,109,88,41,20}, {20,19,20,96}, {21,66,66}, {21,109,41},
    {23,27,23,28}, {23,23,27,24}, {{25,24,29},95,111,115},
}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Move = {
            right = function(n) return {n,0} end, left = function(n) return {-n,0} end,
            down = function(n) return {0,n} end, sequence = function(s) return s end,
        },
        Zone = function() return zone end, FieldReady = yes, ShowMessage = yes, ShowReward = yes, HoldDirections = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        PlaySound = function(id) table.insert(sounds, id) return true end,
        FocusCamera = function(x, z)
            if busy then return false end
            if not camera then
                assert(x == 16 and z == 6 and not state.hideoutOpen)
            else
                assert(x == pos.x and z == pos.z and state.hideoutOpen)
            end
            camera = x
            return true
        end,
        GetCameraTarget = function() return {remaining = 0} end,
        FollowPlayer = function() assert(camera == pos.x) camera = nil end,
        MoveProp = function(x, z, tx, tz)
            assert(x == stairX and z == stairZ and not state.hideoutOpen)
            if tx == 0 then
                assert(tz == 64 and not camera)
            else
                assert((busy or camera == 16) and tx == 19 and walls[1705] and walls[1704])
                assert(tz <= 5.125 and (x == 0 or tz > z))
            end
            stairX, stairZ = tx, tz
            return true
        end,
        SetTileBlocked = function(x, z, value) walls[x*100+z] = value return true end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        PartyCount = function() return 1 end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            local team = teams[expected]
            if expected == 13 then
                assert(row == 24 and name == "Giovanni" and class == 112)
            else
                assert(row == ({26,33,34,42,575})[#team - 1] and name == "Grunt" and class == (expected % 2 == 0 and 121 or 120))
            end
            for i = 2, #team do
                local e = {trainer_id = row, index = i - 2}
                emit("battle.trainer_mon", e)
                assert(e.species == team[i] and e.level == (expected == 13 and team[1][i-1] or team[1]) and e.move1 and e.ability)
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
Q.state {fields = require("campaign.fields.hideout_fields")}
require("zones.celadon.hideout")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            if zone == 584 then
                -- Eidos rebuilds the casino scenery without a route change.
                stairX, stairZ = 19, 5.125
                walls[1704], walls[1705] = nil, nil
            end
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
    zone, actors, walls, slot = id, {}, {}, 0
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

local function tile(x, z)
    assert(interact({zone=zone, x=x, z=z}))
    finish()
end
local items = require("data.items")
enter(584)
assert(actors.hideoutRocket1.x == 9 and actors.hideoutRocket1.z == 4)
tile(9,3)
assert(not state.hideoutOpen and walls[1705] and walls[1704])
result = 1
talk("hideoutRocket1")
assert(whiteouts == 1 and not state.hideoutRocket1)
result = 0
talk("hideoutRocket1")
assert(not actors.hideoutRocket1 and not state.hideoutOpen)
assert(stairX == 0 and stairZ == 64 and walls[1705] and walls[1704])
answer = 2
step(9, 4)
tile(9,3)
assert(not state.hideoutOpen and not camera and #sounds == 0)
assert(stairX == 0 and stairZ == 64 and walls[1705] and walls[1704])
answer = 1
tile(9,3)
assert(not camera and stairX == 19 and stairZ == 5.125)
assert(state.hideoutOpen and not walls[1705] and not walls[1704])
reload()
tile(9,3)
assert(table.concat(sounds, ",") == "1365,1369")
assert(state.hideoutOpen and not walls[1705] and not actors.hideoutRocket1)
-- A camera owned by another mod must not lock the player out of the hideout.
state.hideoutOpen, busy = false, true
enter(584)
tile(9,3)
assert(state.hideoutOpen and stairZ == 5.125 and not walls[1705] and not walls[1704])
for i = 2, 10 do
    expected = i
    enter(i <= 6 and 586 or i == 7 and 587 or i <= 9 and 588 or 589)
    if i == 2 then assert(walls[2528]) step(16,9)
    elseif i == 3 then
        -- The workbench blocks the south lane. Approach from the east.
        local grunt, crossed = actors.hideoutRocket3, false
        function grunt:ApproachPlayer(range, dir)
            assert(range == 2 and dir == 3 and self.x == 6 and self.z == 16)
            self.x, crossed = 7, true
            return true
        end
        step(8,15)
        assert(not crossed)
        step(8,16)
        assert(crossed)
    else talk("hideoutRocket" .. i) end
    assert(state["hideoutRocket" .. i])
    if i == 7 then assert(walls[2719]) end
end
assert(actors.hideoutRocket10 and not state.liftKeyDropped)
talk("hideoutRocket10")
assert(not actors.hideoutRocket10 and actors.gotLiftKey and not state.gotLiftKey)
failure = true
talk("gotLiftKey")
reload()
assert(actors.gotLiftKey and not state.gotLiftKey)
failure = false
talk("gotLiftKey")
assert(state.gotLiftKey and bag[items.liftKey] == 1)
enter(586)
assert(not walls[2528])
enter(587)
assert(not walls[2719])
enter(589)
assert(walls[1913] and walls[2013])
talk("beatHideoutBoss")
assert(starts == 11)
expected = 12
step(20,15)
reload()
assert(walls[1913] and state.hideoutRocket12)
expected = 11
step(19,16)
assert(not walls[1913] and not walls[2013])
expected, result = 13, 4
talk("beatHideoutBoss")
assert(whiteouts == 2 and not state.beatHideoutBoss)
result = 0
talk("beatHideoutBoss")
assert(not actors.beatHideoutBoss and actors.gotSilphScope)
failure = true
talk("gotSilphScope")
reload()
assert(actors.gotSilphScope and not state.gotSilphScope)
failure = false
talk("gotSilphScope")
reload()
assert(not actors.gotSilphScope and not actors.gotLiftKey and not actors.beatHideoutBoss)
assert(bag[items.silphScope] == 1 and state.gotSilphScope and starts == 15)

local path = {}
function Q.player:spinTo(x,z)
    path[#path+1] = x*100 + z
    return true
end
enter(587)
step(16,8)
assert(table.concat(path,",") == "1108,1106,906,706,306,106")
path = {}
enter(588)
step(5,18)
assert(table.concat(path,",") == "918,922")
step(9,22)
assert(#path == 2)
print("Casino, staircase, belts, lift, 13 battles, office, key and Scope OK")
