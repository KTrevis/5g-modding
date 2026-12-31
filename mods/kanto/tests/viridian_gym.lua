-- From the repository root, run lua mods/kanto/tests/viridian_gym.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, starts, bag = {}, {}, {}, {}, {}, {}
local zone, saved, outcome, whiteouts, badge, awards = 438, "", 0, 0, 0, 0
local expectedTM = 353
local tick, interact, battle, rejectBadge, rewards, pos
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id == expectedTM)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(spec.zone == zone and not actors[spec.id])
    if spec.id == "gymGiovanni" then assert(spec.sprite == 12556) end
    local actor = {sprite = spec.sprite, object = 0x8000, x = spec.x, z = spec.z}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    actor.dir = spec.dir
    function actor:Face(dir) self.dir = dir return true end
    actors[spec.id] = actor
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            self.x, self.z = self.x + step[1], self.z + step[2]
        end
        assert(self.x == 7 and self.z == 14)
        self.state = "done"
        return true
    end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
local teams = {
    Yuji = {{28,38},{75,38},{95,38},{75,38},{105,38}}, Atsushi = {{66,40},{67,40}}, Jason = {{111,43}},
    Kiyo = {{67,43}}, Samuel = {{28,37},{28,37},{111,38},{33,39},{34,39}}, Takashi = {{67,38},{66,38},{67,38}},
    Cole = {{24,39},{128,39}}, Warren = {{105,37},{105,37},{111,38},{30,39},{31,39}},
    Giovanni = {{111,45},{51,42},{31,44},{34,45},{111,50}},
}
rewards, pos = 0, {}
local lines = {}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        Move = {
            right = function(n) return {n,0} end, left = function(n) return {-n,0} end,
            down = function(n) return {0,n} end, sequence = function(s) return s end,
        },
        Zone = function() return zone end, FieldReady = yes, HoldDirections = yes, SetPokedexRegions = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = pos} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        PartyCount = function() return 1 end,
        ShowMessage = function(line)
            lines[#lines + 1] = line
            if pos.x == 3 and pos.z == 4 then assert(actors.gymGiovanni.dir == 2) end
            return #line > 0
        end,
        ShowReward = function(id)
            if type(id) == "table" then assert(id.badge == 7) return true end

            assert(id == expectedTM and state.gotTM27 and badge == 1)
            rewards = rewards + 1
            return true
        end,
        BadgeHas = function(id) assert(id == 7) return badge end,
        BadgeSet = function(id)
            assert(id == 7 and badge == 0)
            if rejectBadge then return -1 end
            badge, awards = 1, awards + 1
            return 0
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and row == (name == "Giovanni" and 575 or ({26,33,34,42,575})[#teams[name]]))
            starts[name] = (starts[name] or 0) + 1
            for index, mon in ipairs(teams[name]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.item == (class == 57 and 241 or 0) and e.form == 0)
                assert(e.move1 and e.ability and (name ~= "Giovanni" or class == 112))
            end
            battle = row
            return true
        end,
    },
}
local turns, finishing = 0, false
local function spin(dir)
    turns = turns + 1
    if not dir then
        assert(finishing)
        finishing = false
        return
    end
    local dx, dz = ({[0]=0,0,-1,1})[dir], ({[0]=-1,1,0,0})[dir]
    pos = {x = pos.x + dx, z = pos.z + dz}
    finishing = true
end
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {position = function() end, spin = spin, playerIdle = function() return not finishing end})
local Q = require("mods.scenario-kit.quest")
require("mods.kanto.tests.support.maps")(false)
Q.state {fields = require("campaign.fields.viridian_gym_fields")}
require("zones.viridian.viridian_gym")
Q.register()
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
    actors = {}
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
    assert(interact({zone = zone, object_id = actors[id].object}))
    finish()
end
local function step(x, z)
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

enter()
step(17,21)
assert(turns == 0)
for _, run in ipairs({
    {19,3,11,3}, {11,4,17,4}, {18,4,18,14}, {5,10,5,17}, {16,13,16,15}, {19,14,19,4},
    {6,17,14,17}, {5,18,14,18}, {1,20,1,11}, {2,20,2,13}, {14,21,6,21}, {14,22,2,22},
}) do
    pos, turns = {x = run[1], z = run[2]}, 0
    step(run[1],run[2])
    assert(pos.x == run[3] and pos.z == run[4])
    assert(turns == math.abs(run[1]-run[3]) + math.abs(run[2]-run[4]) + 1)
    turns = 0
    step(run[3],run[4])
    assert(turns == 0)
end
outcome = 1
step(12,11)
assert(whiteouts == 1 and not state.viridianTrainer1)
outcome = 0
for i = 1, 8 do
    local id = "viridianTrainer" .. i
    talk(id)
    assert(state[id])
    reload()
    talk(id)
end
assert(starts.Yuji == 2 and starts.Cole == 1)
pos, outcome = {x = 3, z = 4}, 1
talk("gymGiovanni")
assert(actors.gymGiovanni.dir == 1 and not state.beatGiovanniGym and whiteouts == 2 and badge == 0)
outcome, rejectBadge = 0, true
talk("gymGiovanni")
assert(state.beatGiovanniGym and badge == 0 and not state.gotTM27)
reload()
rejectBadge, bag.full = false, true
talk("gymGiovanni")
assert(badge == 1 and awards == 1 and not state.gotTM27 and not state.giovanniLeft)
reload()
bag.full = false
talk("gymGiovanni")
reload()
talk("gymGiovanni")
reload()
assert(starts.Giovanni == 2 and awards == 1 and rewards == 1 and bag[353] == 1)
local text = table.concat(lines, " ")
assert(text:find("rebuild Team Rocket") and text:find("disbanded") and text:find("studying Pokémon"))
assert(state.gotTM27 and state.giovanniLeft and not actors.gymGiovanni)
emit("game.new")
-- Simulate an older save where Silph already gave Earthquake.
expectedTM = 658
pos = {}
enter()
talk("gymGiovanni")
talk("viridianTrainer7")
assert(bag[353] == 1 and bag[658] == 1 and state.gotTM27 and starts.Cole == 1)
print("Viridian Gym OK")
