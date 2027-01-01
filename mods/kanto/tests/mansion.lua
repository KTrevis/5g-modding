-- Run with lua mods/kanto/tests/mansion.lua from the repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 735, "", {x = 0, z = 0}
local tick, interact, asking, answer = nil, nil, nil, 1
local warp, win, duels, faces = nil, false, 0, {}
local failure
local music, losses, redDuels = 2139, 0, 0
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
    assert(zone == spec.zone and not actors[spec.id])
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = other + 1
    end
    local actor = {dir = spec.dir, object = 0x8000 + other, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            self.x, self.z = self.x + step[1], self.z + step[2]
            assert(self.x ~= pos.x or self.z ~= pos.z)
            assert(self.z ~= 25 or self.x < 13 or self.x > 15)
        end
        self.state = "done"
        return true
    end
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Face(d) self.dir = d table.insert(faces, d) return true end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
local lines, blocked, pans, sounds = {}, {}, {}, {}
local moves, lit, focused, tints = 0, false, false, {}
local function solid(x, z) return blocked[x*32+z] end
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, ShowMessage = function(line) lines[#lines + 1] = line return true end, ShowReward = yes, HoldDirections = yes,
        SetTileBlocked = function(x, z, value) blocked[x*32+z] = value return true end,
        FocusCamera = function(x, z)
            pans[#pans+1] = {x, z}
            focused = true
            return true
        end,
        FollowPlayer = function() focused = false end,
        PlaySound = function(id) sounds[#sounds+1] = id end,
        SetRadialLight = function(inner, outer, edge, ramp, x, y)
            lit = outer ~= 0
            if lit then
                assert(focused and inner < outer and #ramp == 257)
                assert(x == 0 and y == -30 and ramp:byte(257) == 0)
                tints[edge] = true
            end
        end,
        MoveProp = function(x, z, nx, nz)
            assert((x == nx) ~= (z == nz))
            moves = moves + 1
            return true
        end,
        Move = {left = function(n) return {-n,0} end, right = function(n) return {n,0} end,
            up = function(n) return {0,-n} end, sequence = function(s) return s end},
        PartyCount = function() return 1 end,
        FieldMusic = function() return music end,
        ChangeMusic = function(id) music = id return true end,
        Whiteout = function() losses = losses + 1 end,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        Warp = function(id, x, z) warp = {id, x, z} return true end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes, position = function() return nil end,
})
local Q = require("mods.scenario-kit.quest")
local fields = require("campaign.fields.mansion_fields")
fields.beatSilphBoss, fields.leagueChampion, fields.starterChoice1g = "boolean", "boolean", "number"
Q.state {fields = fields}
require("systems.trainers.trainer").fight = function(_, name, class, party, options)
    if name == "Red" then
        redDuels = redDuels + 1
        assert(class == require("data.classes").red and music == 2157 and options.music == 2158)
        local starter = ({9, 3, 6})[Q.data.starterChoice1g]
        assert(#party == 6 and party[6].item == 236)
        for i, species in ipairs({18, 12, 131, 143, starter, 25}) do
            assert(party[i][1] == species and party[i][2] == math.max(43, 41+i))
        end
        if win == false then options.onDefeat() end
        return win
    end
    duels = duels + 1
    assert(#party >= 1 and #party <= 3)
    return win
end
require("zones.cinnabar.mansion")
Q.register()
local function finish()
    for _ = 1, 250 do
        tick()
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
    zone, actors, blocked = id, {}, {}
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
    assert(interact {zone = zone, x = x, z = z})
    finish()
end
enter(735)
answer = 0
tile(11, 20)
assert(solid(13, 18) and moves == 0 and #sounds == 0 and #pans == 0)
tile(13, 18)
assert(lines[#lines]:find("steel shutter"))
answer = 1
tile(11, 20)
assert(not solid(13, 18) and moves == 30 and table.concat(sounds, ",") == "1367,1365")
assert(not focused and not lit and tints[0xff3519] and #pans == 3)
assert(pans[2][1] == 13 and pans[2][2] == 18)
reload()
assert(Q.data.mansionSwitch and not solid(13, 18) and moves == 31)
tile(11, 20)
assert(solid(13, 18) and sounds[#sounds] == 1366 and tints[0x42ebff] and not lit)
tile(11, 20)
assert(not solid(13, 18) and sounds[#sounds] == 1365)
enter(736)
assert(solid(15, 14) and not solid(15, 23))
tile(12, 12)
assert(not solid(15, 14) and solid(15, 23) and tints[0x42ebff] and not lit)
tile(12, 9)
assert(lines[#lines]:find("Guyana"))
tile(8, 23)
assert(lines[#lines]:find("Pokémon Mew"))
enter(737)
tile(12, 10)
assert(lines[#lines]:find("gave birth"))
assert(solid(11, 18))
tile(9, 16)
assert(not solid(11, 18))
answer = 0
step(9, 23)
assert(not warp)
answer = 1
step(19, 23)
assert(warp[1] == 736 and warp[2] == 21 and warp[3] == 24)
step(12, 23)
assert(warp[1] == 735 and warp[2] == 23 and warp[3] == 19)
enter(735)
step(19, 24)
tile(20, 24)
assert(solid(20, 24))
step(21, 24)
tile(20, 24)
assert(not solid(20, 24))
enter(738)
assert(solid(12, 17) and not solid(18, 22))
tile(10, 15)
assert(not solid(12, 17) and solid(18, 22))
tile(15, 20)
tile(14, 25)
assert(lines[#lines]:find("violent impulses"))
failure = true
talk("gotSecretKey")
assert(actors.gotSecretKey and not bag[661])
failure = false
talk("gotSecretKey")
reload()
assert(bag[661] == 1 and Q.data.gotSecretKey and not actors.gotSecretKey)
-- A key already in the bag must not be duplicated, even if its flag is missing.
Q.data.gotSecretKey = nil
reload()
talk("gotSecretKey")
assert(bag[661] == 1 and Q.data.gotSecretKey and not actors.gotSecretKey)
enter(726)
assert(not Q.data.mansionSwitch and not Q.data.mansionLatch)
for i, m in ipairs({735,736,737,737,738,738}) do
    enter(m)
    local flag = "mansionTrainer" .. i
    local actor = actors[flag]
    step(actor.x - 1, actor.z)
    win = false
    talk(flag)
    assert(not Q.data[flag] and faces[#faces - 1] == 2 and faces[#faces] == 1)
    win = true
    talk(flag)
    talk(flag)
    assert(Q.data[flag] and duels == 2 * i)
end
for i, m in ipairs({735,735,736,737,737,738,738,738,738}) do
    enter(m)
    talk("mansionItem" .. i)
    reload()
    assert(not actors["mansionItem" .. i])
end
for _, p in ipairs({{735,6,24},{737,6,14},{738,6,12}}) do
    enter(p[1])
    tile(p[2], p[3])
    assert(not interact {zone = zone, x = p[2], z = p[3]})
end
assert(bag[50] == 2 and bag[81] == 1 and bag[29] == 1 and bag[341] == 1 and bag[349] == 1)
enter(738)
assert(not actors["red-mansion"])
Q.data.beatSilphBoss = true
for i, p in ipairs({{13,26}, {15,26}, {14,27}}) do
    Q.data.starterChoice1g, Q.data.foughtRedMansion = i, false
    enter(738)
    answer = 0
    step(p[1], p[2])
    assert(actors["red-mansion"].dir == 0 and not Q.data.foughtRedMansion and music == 2139)
    answer, win = 1, nil
    talk("red-mansion")
    assert(not Q.data.foughtRedMansion and actors["red-mansion"].dir == 0 and music == 2139)
    win = false
    talk("red-mansion")
    reload()
    assert(actors["red-mansion"] and not Q.data.foughtRedMansion and music == 2139)
    win = true
    talk("red-mansion")
    assert(Q.data.foughtRedMansion and music == 2139 and redDuels == 3*i)
    reload()
    assert(not actors["red-mansion"] and Q.data.foughtRedMansion and bag[661] == 1)
    tile(14, 25)
    assert(lines[#lines]:find("violent impulses"))
end
assert(losses == 3)
Q.data.leagueChampion, Q.data.foughtRedMansion = true, false
enter(738)
assert(not actors["red-mansion"])
print("Mansion OK")
