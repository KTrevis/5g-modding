-- From the repository root, run lua mods/kanto/tests/vermilion.lua
package.path = "mods/kanto/?.lua;" .. package.path
package.loaded["data.trainer_looks"] = {} -- Fixed poses. Turning has its own test in trainer-kit.
local hooks, entries, actors, state, starts, bag = {}, {}, {}, {}, {}, {}
local zone, saved, outcome, whiteouts, badge, awards = 551, "", 0, 0, 0, 0
local sounds, tiles, props = {}, {}, {}
local tick, interact, battle, rejectBadge, camera, blocked
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id == 351)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    if spec.id == "verm-guide" then assert(spec.sprite == 82) end
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    actors[spec.id] = actor
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Face(dir) self.dir = dir end
    return actor
end
local teams = {
    Hugh = {{25,23}}, Kit = {{100,21}, {81,21}}, Finn = {{25,21}, {25,21}},
    ["Lt. Surge"] = {{100,21}, {25,18}, {26,24}},
}
Mod = {
    OnFishingSlot = function(fn) assert(type(fn) == "function") end,
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        SetMoveReminder = function() end, RepelSteps = function() end,
        SetCustomFly = yes, TakeFlyRequest = function() end,
        Move = {up = function(n) return {0,-n} end, right = function(n) return {n,0} end,
            sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = yes, HoldDirections = yes, SetPokedexRegions = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = {x=6,z=15}} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        SetTileBlocked = function(x, z, closed)
            assert(x>=5 and x<=7 and (z==8 or z==10))
            tiles[z*32+x]=closed
            return true
        end,
        MoveProp = function(x, z, tx, tz)
            assert(x==6.5 and tx==6.5)
            if not props[z] then return false end
            assert(not props[tz])
            props[tz],props[z]=true,nil
            return true
        end,
        FocusCamera = function(x, z)
            assert(x==6 and (z==9 or z==15))
            camera=not blocked
            return camera
        end,
        FollowPlayer = function() assert(camera) camera = false end,
        PartyCount = function() return 1 end,
        Flag = function(id) assert(id == 0x961 or id == 0x963) return 1 end,
        ShowMessage = function(line) assert(#line > 0) return true end,
        PlaySound = function(id) table.insert(sounds, id) return true end,
        ShowReward = function(id)
            if type(id) == "table" then assert(id.badge == 2) return true end
            assert(id == 351 and state.gotTM24) return true end,
        BadgeHas = function(id) assert(id == 2) return badge end,
        BadgeSet = function(id)
            assert(id == 2 and badge == 0)
            if rejectBadge then return -1 end
            badge, awards = 1, awards + 1
            return 0
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and row == (name == "Lt. Surge" and 22 or ({26,33,34})[#teams[name]]))
            starts[name] = (starts[name] or 0) + 1
            for index, mon in ipairs(teams[name]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.item == 0 and e.form == 0)
                if mon[1] == 26 then assert(e.move4 == 351 and class == 107) end
            end
            battle = row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {position = function() return nil end, playerIdle = yes})
require("mods.kanto.tests.support.maps")(true)
dofile("mods/kanto/tests/support/tables.lua")
dofile("mods/kanto/main.lua")
local function finish()
    for _ = 1, 200 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not require("mods.scenario-kit.quest").active() then return end
    end
    error("Scene stalled")
end
local function enter()
    actors, props, tiles = {}, {[8.25]=true,[10.25]=true}, {}
    emit("route.change", {zone = zone})
    assert(entries[zone]() ~= false)
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter()
end
local function talk(id)
    assert(interact({zone = zone, object_id = id == 0 and 0 or actors[id].object}))
    finish()
end
local function bin(x, z)
    assert(interact({zone = zone, x = x, z = z}))
    finish()
end
local function step(x, z)
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

local function fences(first,second)
    for _,z in ipairs({10,8}) do
        local powered = z==10 and first or z==8 and second
        assert((props[z+.25] or false) == powered)
        assert((props[z+32] or false) == not powered)
        for x=5,7 do assert(tiles[z*32+x] == powered) end
    end
    assert(not camera)
end
enter()
fences(true,true)
talk("verm-guide")
talk(0)
assert(not starts["Lt. Surge"])
step(5, 18)
step(2, 16)
step(7, 11)
assert(not next(starts))
outcome = 1
step(4,18)
assert(not state.beatVermilionWorker and whiteouts == 1)
outcome = 0
talk("beatVermilionWorker")
step(3,16)
step(8,11)
reload()
talk("beatVermilionGentleman")
assert(starts.Finn == 2 and starts.Kit == 1 and starts.Hugh == 1)
local function check(index)
    bin((index-1)%5*2+2, (index-1)//5*2+13)
end
local function pair()
    local a,b = state.vermilionFirst, state.vermilionSecond
    assert(a >= 1 and a <= 15 and b >= 1 and b <= 15)
    assert(math.abs((a-1)%5 - (b-1)%5) + math.abs((a-1)//5 - (b-1)//5) == 1)
    return a,b
end
local a,b = pair()
for i=1,15 do if i~=a then check(i) end end
assert(not state.vermilionLocks)
check(a)
fences(false,true)
reload()
fences(false,true)
assert(state.vermilionLocks == 1)
assert(state.vermilionFirst==a and state.vermilionSecond==b)
check(a)
fences(true,true)
assert(state.vermilionLocks == 0)
a,b=pair()
check(b)
assert(state.vermilionLocks == 0)
check(a)
check(b)
fences(false,false)
assert(state.vermilionLocks == 2)
reload()
fences(false,false)
bin(2,13)
assert(table.concat(sounds, ",") == "1365,1370,1365,1369")
assert(state.vermilionLocks == 2)
outcome = 1
talk(0)
assert(not state.beatSurge and whiteouts == 2 and badge == 0)
outcome, rejectBadge = 0, true
talk(0)
assert(state.beatSurge and badge == 0 and not state.gotTM24)
reload()
rejectBadge, bag.full = false, true
talk(0)
assert(badge == 1 and not state.gotTM24 and not bag[351])
reload()
bag.full = false
talk(0)
reload()
talk(0)
assert(starts["Lt. Surge"] == 2 and awards == 1 and state.gotTM24 and bag[351] == 1)

-- A failed camera request must not trap the player.
emit("game.new")
enter()
blocked = true
a,b=pair()
check(a)
check(b)
fences(false,false)
assert(state.vermilionLocks == 2)
print("Vermilion Gym locks, trainers and rewards OK")
