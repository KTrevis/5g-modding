-- From the repository root, run lua mods/kanto/tests/ship.lua
package.path = "mods/kanto/?.lua;" .. package.path
package.loaded["data.trainer_looks"] = {} -- Fixed poses. Turning has its own test in trainer-kit.
local items = require("data.items")
local hooks, entries, actors, state, bag, blocked = {}, {}, {}, {}, {}, {}
local zone, pos, facing, saved = 545, {}, 1, ""
local tick, interact, battle, restChoice, pending
local sex, seen = 0, nil
local healed, page, cries, lastLine = 0, nil, {}
local outcome, whiteouts, rewards, duels, messages = 0, 0, 0, 0, 0
local shipX, shipZ, moves, camera = 140, 319.7, 0, false
local expected, encounterTheme, redDuels = nil, nil, 0
local soundtrack, music, busy, returnTicks = {}, 1018, 0, 0
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id == 420)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function move(dx, dz)
    return function(n) assert(n > 0) return {dx * n, dz * n} end
end
local function spawn(spec)
    if spec.id == "ship-captain" then assert(spec.sprite == 12553) end
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000 + spec.z * 64 + spec.x, x = spec.x, z = spec.z, dir = spec.dir, sprite = spec.sprite}
    actors[spec.id] = actor
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            self.x, self.z = self.x + step[1], self.z + step[2]
            assert(self.x ~= pos.x or self.z ~= pos.z)
            assert(self.z >= 12 or self.x >= 32 and self.x <= 34)
        end
        self.state = "done"
        return true
    end
    function actor:Face(dir) self.dir = dir return true end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn()
        assert(self.x <= pos.x - 11)
        actors[spec.id] = nil
        return true
    end
    return actor
end
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(name, callback)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], callback)
    end,
    Game = {
        Move = {left = move(-1,0), right = move(1,0), down = move(0,1), sequence = function(s) return s end},
        DexSighting = function(id) assert(page == id) seen = id return true end,
        Zone = function() return zone end, FieldReady = yes,
        HoldDirections = function(dir)
            if dir == nil then return end
            pos.x, pos.z = pos.x + ({[0]=0,0,-1,1})[dir], pos.z + ({[0]=-1,1,0,0})[dir]
        end,
        GetPlayerFacing = function() return facing end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = pos, sex = sex} end,
        ShowMessage = function(text) lastLine = text messages = messages + 1 return true end,
        PlayCry = function(id) cries[id] = true end,
        Ask = function(text)
            if zone == 675 then assert(text == "Red holds up a Poké Ball. Battle him?") end
            pending = assert(restChoice)
            return 7
        end,
        HealParty = function() healed = healed + 1 return true end,
        PlaySound = function(id) assert(id == 2110) return true end,
        ShowReward = function(id)
            assert(id == 420 and state.gotHM01 and state.helpedCaptain)
            rewards = rewards + 1
            return true
        end,
        FieldMusic = function() return music == "HGSS:SEQ_1088" and 2253 or music end,
        ChangeMusic = function(id, fadeOut, fadeIn)
            if zone == 666 or zone == 675 or expected then music = id return true end
            assert(blocked[138] and not state.shipLeft and fadeIn > 0 and fadeOut > 0)
            assert(busy == 0)
            soundtrack[#soundtrack + 1] = id
            if id == 1013 then busy = 2 end
            music = id
            return true
        end,
        MusicBusy = function()
            if busy == 0 then return false end
            busy = busy - 1
            return true
        end,
        FocusCamera = function(x, z, frames)
            assert(zone == 650 and frames > 0)
            if z == 318 then
                assert(x == 138 and not camera)
            elseif z == 320 then
                assert(x == 137 and camera == 318 and moves == 47)
            else
                assert(x == 138 and z == 313 and camera == 320 and moves == 330)
                returnTicks = frames * 2
            end
            camera = z
            return true
        end,
        GetCameraTarget = function()
            returnTicks = returnTicks - 1
            return {remaining = returnTicks}
        end,
        FollowPlayer = function() assert(returnTicks == 0) camera = false end,
        MoveProp = function(x, z, tx, tz)
            assert(zone == 650 and x == shipX and z == shipZ)
            if tx ~= 0 then
                assert(camera == (moves < 47 and 318 or 320) and pos.z == 313 and tx < x and tz > z and not state.shipLeft)
                moves = moves + 1
                if moves == 330 then assert(tx == 110 and math.abs(tz - 323.2) < 0.001) end
            end
            shipX, shipZ = tx, tz
            return true
        end,
        SetTileBlocked = function(x, z, closed)
            assert(zone == 650 and x == 138 and z == 314)
            blocked[x] = closed
            return true
        end,
        Warp = function() error("Walk back to town without a warp") end,
        Choose = function() return 42 end, TakeChoice = function() return 2 end,
        PartyCount = function() return 1 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        StartTrainerDuel = function(row, name, class, theme)
            if class == 117 then assert(theme == 2284, "Blue needs the HGSS battle theme") end
            if name == "Red" then
                assert(not battle and row == 491 and class == 122 and theme == 2158 and music == 2157)
                local partner = ({8, 2, 5})[state.starterChoice1g]
                for i, species in ipairs({17, 12, partner, 25}) do
                    local e = {trainer_id = row, index = i - 1}
                    emit("battle.trainer_mon", e)
                    assert(e.species == species and e.level == 18 + i)
                end
                redDuels, battle = redDuels + 1, row
                return true
            end
            assert(music == (class == 117 and "HGSS:SEQ_1088" or encounterTheme or 1018))
            if expected then
                assert(not battle and row == ({26,33,34})[#expected - 1])
                for i = 2, #expected do
                    local e = {trainer_id = row, index = i - 2}
                    emit("battle.trainer_mon", e)
                    assert(e.species == expected[i] and e.level == expected[1] and e.move1)
                end
                battle = row
                return true
            end
            assert(not battle and row == (name == "Blue" and 90 or 42) and name == (state.rivalName or "Blue") and class == 117)
            local rival = actors["ship-rival"]
            assert(rival.x == pos.x and rival.z == pos.z - 1 and rival.dir == 1)
            duels = duels + 1
            local starter = ({5, 8, 2})[state.starterChoice1g]
            for i, species in ipairs({17, 20, 64, starter}) do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == species and e.level == ({19, 16, 18, 20})[i])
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
Mod.Field.dexPage = function(id) page = id return nil end
local fields = require("campaign.fields.ship_fields")
fields.rivalName, fields.starterChoice1g = "string", "number"
Q.state{fields = fields}
require("zones.ship.ship")
Q.register()

local function finish()
    for _ = 1, 650 do
        tick()
        if pending then
            emit("confirm.done", {ticket=7, answer=pending})
            pending = nil
        end
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then
            if zone == 666 then assert(music == 1018) end
            return
        end
    end
    error("Unfinished scene " .. Q.active())
end
local function enter(id, from)
    zone, actors = id, {}
    if id == 650 then shipX, shipZ = 140, 319.7 end
    emit("route.change", {zone = id, prev_zone = from})
    if entries[id] then assert(entries[id]() ~= false) end
    finish()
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
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

for x = 137, 139 do
    enter(650, 545)
    step(x, 296)
    step(x, 297)
    assert(pos.z == 296)
end
enter(650, 828)
assert(blocked[138])

facing = 0
local count = messages
step(138, 298)
step(138, 297)
assert(messages == count and pos.z == 297)
facing = 1
bag[items.ssTicket] = 1
enter(650, 545)
assert(not blocked[138])
step(137, 296)
step(137, 297)
assert(pos.x == 138 and pos.z == 297 and bag[items.ssTicket] == 1)
facing = 0
local before = messages
step(138, 298)
step(138, 297)
assert(before == messages)
pos = {x = 138, z = 314}
enter(650, 651)
assert(not state.shipLeft and moves == 0 and shipZ == 319.7)
for i = 1, 3 do
    local x = 31 + i
    state.starterChoice1g, state.rivalName, state.beatShipRival = i, i == 1 and "Rudy" or nil, nil
    outcome = 1
    enter(666)
    step(x, 10)
    step(x, 9)
    assert(not state.beatShipRival and whiteouts == i)
    enter(675)
    assert(actors["red-bow"])
    outcome = 0
    enter(666)
    step(x, 10)
    step(x, 9)
    assert(state.beatShipRival and not actors["ship-rival"])
    reload()
    assert(not actors["ship-rival"] and duels == 2 * i)
end
state.beatShipRival, state.starterChoice1g = nil, nil
enter(666)
step(33, 10)
step(33, 9)
assert(state.starterChoice1g == 2 and state.beatShipRival)
local cabins = {652,653,656,656,668,668,670,670,662,662,664,663,665,665,675,675}
for i, team in ipairs({
    {18,58,58},{19,32,29},{21,32},{18,16,29},{23,25},{17,118,72,118},{17,58,77},{18,19,25},
    {17,116,90,72},{21,90},{17,116,116,116},{18,72,120},{20,66},{17,72,120,90},{17,66,72},{18,66,90},
}) do
    expected = team
    enter(cabins[i])
    local flag = "shipTrainer" .. i
    local actor = actors[flag]
    local dir = actor.dir
    outcome = 1
    local dx, dz = ({0,0,-1,1})[dir+1], ({-1,1,0,0})[dir+1]
    step(actor.x + dx - dz, actor.z + dz + dx)
    encounterTheme = assert(({[0x312B]=2154, [15]=2153, [44]=2154, [12574]=2154, [12571]=2154})[actor.sprite])
    step(actor.x + dx, actor.z + dz)
    assert(music == 1018)
    encounterTheme = nil
    assert(not state[flag] and whiteouts == 3 + i)
    pos = {x = actor.x, z = actor.z + 1}
    outcome = 0
    talk(flag)
    assert(state[flag] and actor.dir == dir)
    reload()
    assert(state[flag])
    talk(flag)
end
expected = nil
restChoice = 2
local passengers = 0
for _, cabin in ipairs({651,654,655,656,657,658,659,661,666,667,669,671,672,674,675}) do
    enter(cabin)
    for id, actor in pairs(actors) do
        if id:match("^ship%-") then
            local dir, before = actor.dir, messages
            pos = {x = actor.x + 1, z = actor.z}
            talk(id)
            assert(actor.dir == dir and messages > before, id)
            passengers = passengers + 1
        end
    end
end
assert(passengers == 30 and cries[40] and cries[67] and page == 143 and seen == 143 and healed == 0)
enter(655)
pos = {x=7,z=6}
talk("ship-pie")
assert(lastLine:find("passenger"))
restChoice = 1
talk("ship-pie")
assert(lastLine:find("tray") and lastLine:find("Sir"))
sex = 1
talk("ship-pie")
assert(lastLine:find("Miss"))
enter(657)
restChoice, pos = 1, {x = 7, z = 5}
talk("ship-rest")
assert(healed == 1)
pos = {x = 6, z = 6}
enter(673)
bag.full = true
talk("ship-captain")
assert(state.helpedCaptain and not state.gotHM01 and not bag[420])
reload()
assert(state.helpedCaptain)
bag.full = false
talk("ship-captain")
reload()
talk("ship-captain")
assert(state.gotHM01 and rewards == 1 and bag[420] == 1)
local walk, block = Q.player.walkTo, Mod.Game.SetTileBlocked
pos = {x = 138, z = 314}
Q.player.walkTo = function() return false end
enter(650, 651)
assert(not state.shipLeft and not blocked[138] and moves == 0)
Q.player.walkTo = walk
local refusals = 0
Mod.Game.SetTileBlocked = function(x, z, closed)
    if closed then refusals = refusals + 1 return false end
    return block(x, z, closed)
end
enter(650, 651)
assert(refusals == 30 and not state.shipLeft and not blocked[138] and moves == 0)
Mod.Game.SetTileBlocked = block
Q.player.walkTo = function(self, x, z)
    if z == 296 then return false end
    return walk(self, x, z)
end
enter(650, 651)
assert(state.shipLeft and blocked[138] and pos.z == 313 and moves == 330 and not camera)
assert(table.concat(soundtrack, ",") == "1013,1018" and music == 1018)
Q.player.walkTo, state.shipLeft, moves = walk, nil, 0
music = nil -- A missing field track must not block departure or start an unrestorable theme.
pos = {x = 138, z = 314}
enter(650, 651)
assert(pos.x == 138 and pos.z == 296 and blocked[138] and state.shipLeft and not camera and moves == 330 and shipZ == 64)
reload()
assert(state.shipLeft and bag[items.ssTicket] == 1)
facing = 1
step(139, 296)
step(139, 297)
assert(pos.z == 297)
enter(650, 545)
assert(blocked[138] and shipZ == 64)
enter(650, 828)
assert(blocked[138] and shipZ == 64 and moves == 330)
assert(#soundtrack == 2)
-- Lose to both rivals before winning against Red. Only then does Blue skip his duel.
music = 1018
local previousDuels, previousHeals, previousWhiteouts = duels, healed, whiteouts
for i = 1, 3 do
    state.starterChoice1g, state.rivalName = i, nil
    state.shipLeft, state.beatShipRival, state.gotHM01 = false, false, false
    state.spokeShipBlue, state.foughtShipRed = false, false
    enter(651)
    talk("ship-sailor")
    assert(lastLine:find("out on the bow", 1, true))
    enter(675)
    pos = i == 1 and {x=15, z=15} or {x=16, z=16}
    restChoice = 2
    talk("red-bow")
    assert(not state.foughtShipRed and redDuels == 2*(i-1) and actors["red-bow"].dir == 0 and music == 1018)
    restChoice, outcome = 1, Mod.Game.OUTCOME_LOSS
    talk("red-bow")
    reload()
    assert(actors["red-bow"] and not state.foughtShipRed and music == 1018)
    enter(666)
    step(31+i,10)
    step(31+i,9)
    assert(duels == previousDuels+i and not state.spokeShipBlue and not state.beatShipRival)
    enter(675)
    pos = {x=16, z=16}
    outcome = Mod.Game.OUTCOME_WIN
    talk("red-bow")
    assert(redDuels == 2*i and state.foughtShipRed and music == 1018)
    assert(healed == previousHeals and whiteouts == previousWhiteouts+2*i)
    reload()
    assert(not actors["red-bow"] and state.foughtShipRed)
    enter(666)
    step(31+i,10)
    step(31+i,9)
    assert(duels == previousDuels+i and state.spokeShipBlue and not state.beatShipRival)
    reload()
    assert(not actors["ship-rival"] and state.spokeShipBlue)
    enter(673)
    pos = {x=6,z=6}
    talk("ship-captain")
    assert(state.gotHM01)
end
print("Ship ticket, alternative rivals, captain and departure OK")
