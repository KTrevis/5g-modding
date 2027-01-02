local healSounds, retryHeal = 0, true
-- Run from the repository root with lua mods/kanto/tests/parcel.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, state = {}, {}
local centerPos, outside, busy, dexFailure, speed
local zone, saved, grants, ready = 433, "", 0, true
local rewards, messages = {}, {}
local caught = 1
local partyCount, partyMenu, shoes, wirelessClub = 0, 0, 0, 0
local choice, fighting, deferred
local exits, heals, lane = 0, 0, 7
local rival, oak, guide, aide, reserved, exitPos
local labPlayer, starterBalls, red
local sides = {}
local labMusic, fadeTicks = 2111, 0
local warnings, alerts = 0, 0
local function labActor(x, z)
    local actor = {x = x, z = z}
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            for _ = 1, step.count do
                self.x, self.z = self.x + step.dx, self.z + step.dz
                assert(self == red or self.z ~= 11 or self.x ~= lane)
                local other = self == oak and rival or oak
                assert(self.x ~= other.x or self.z ~= other.z)
            end
        end
        return true
    end
    function actor:Inspect() return self end
    function actor:Face(dir) self.dir = dir return true end
    function actor:Stop() end
    function actor:Despawn()
        if self == red then
            assert(self.x == 7 and self.z == 11 and #starterBalls == 3)
            red = nil
            return
        end
        assert(self == rival and zone == 433 and state.blueBattleCompleted and not fighting)
        if self.z == 12 then
            assert(self.z == 12 and self.x >= 6 and self.x <= 8)
            exits = exits + 1
        else
            assert(self.x == 6 and self.z == 4)
        end
        rival = nil
        return true
    end
    return actor
end
local function step(dx, dz)
    return function(count) return {dx = dx, dz = dz, count = count} end
end
local bag = { [459] = 1, [627] = 0 }
function bag:Count(id) return self[id] end
function bag:Add(id, n)
    if id == 4 then
        assert(n == 5)
        if self.full then return false end
        self[id] = (self[id] or 0) + n
        return true
    end
    if id == 676 then
        assert(aide.x == lane - 1 and not self[id])
        if self.full then return false end
        self[id] = 1
        return true
    end
    assert(id == 627)
    if self.full then return false end
    self[id] = self[id] + 1
    return true
end
function bag:Remove(id)
    assert(id == 627)
    if self[id] == 0 then return false end
    self[id] = self[id] - 1
    return true
end
local tick, hidden, confirm
local entries, hiddenDevices = {}, {}
local function emit(name, event)
    if name == "frame" then
        if confirm then
            confirm = false
            emit("confirm.done", {ticket = 42, answer = 1})
        end
        return tick()
    end
    for _, handler in ipairs(hooks[name]) do
        if handler(event) then return true end
    end
end
local function enter(id)
    local previous = zone
    zone = id
    if id == 433 then
        rival, oak = labActor(6, 4), labActor(7, 3)
        labPlayer, starterBalls = {x = 7, z = 11}, {}
    end
    if id == 439 then centerPos = {x = 7, z = 19} end
    emit("route.change", {zone = id, prev_zone = previous})
end
local function reload()
    emit("save.begin")
    emit("game.new")
    assert(not state.chenParcel and not state.blueBattleCompleted)
    emit("save.load")
end
local function yes() return true end
Mod = {
    OnFishingSlot = function(fn) assert(type(fn) == "function") end,
    Session = state,
    Published = function(topic) return topic == "navdex.item" and {{data="676"}} or {} end,
    Publish = function(topic, data) if topic == "navdex.handover" then reserved = data end end,
    DeferReload = function(value) deferred = value end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, handler)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], handler)
    end,
    Game = {
        SetTileBlocked = function(x, z, closed)
            assert(zone == 433 and (x == 5 or x == 9) and z == 12)
            sides[x] = closed
            return true
        end,
        CopyTrainer = function(name, source, slots, lines, intro, seed)
            assert(source == (name == "Blue" and 53 or 1) and seed == source)
            assert(lines[1] and not intro and #slots == 1)
            return 616 + source
        end,
        SetMoveReminder = function() end, RepelSteps = function() end,
        MoveProp = function(x, z, toX, toZ, height)
            if z == 5.5 then
                assert(zone == 433 and toX == x and toZ == 64 and height == 0.6)
                assert(x == 9.5 + #starterBalls)
                if require("mods.scenario-kit.quest").active() == "starter" then
                    if x == 9.5 then assert(labPlayer.x == 8 and labPlayer.z == 5)
                    elseif x == 10.5 then assert(rival.x == 10 and rival.z == 4 and rival.dir == 1)
                    else assert(red.x == 12 and red.z == 5 and red.dir == 2) end
                end
                table.insert(starterBalls, x)
                return true
            end
            assert(zone == 433 and state.chenParcel == "delivered")
            assert((x == 7 or x == 8) and z == 2.5 and toX == x and toZ == 64)
            hiddenDevices[x] = true
            return true
        end,
        SetCustomFly = yes, TakeFlyRequest = function() end,
        DexCaught = function(id) return id <= caught and 1 or 0 end,
        FieldMusic = function() return labMusic == "HGSS:SEQ_1088" and 2253 or labMusic end,
        ChangeMusic = function(id, fadeOut, fadeIn)
            if zone == 433 then
                assert(not fighting and fadeOut == 4 and fadeIn == 0)
                assert(labMusic == 2111 and (id == "HGSS:SEQ_1088" or id == 1087 or id == 2157) or labMusic ~= 2111 and id == 2111)
                if fadeTicks > 0 then
                    -- A busy frame refuses both the HGSS track and its fallback.
                    if id ~= "HGSS:SEQ_1088" then fadeTicks = fadeTicks - 1 end
                    return false
                end
                labMusic = id
                return true
            end
            assert(zone == 429 and id == 2093 and fadeOut == 4 and fadeIn == 0)
            warnings = warnings + 1
            return true
        end,
        ShowReward = function(sprite, title, caption, jingle)
            if type(sprite) == "table" then
                assert(sprite.species == 4 and state.starterChoice1g == 2 and jingle == 1304)
                sprite = "Charmander"
            else
                assert(jingle == 1303)
            end
            assert(ready and #title > 0 and #caption > 0)
            rewards[#rewards + 1] = sprite
            ready = false
            return true
        end,
        GetInventory = function() return bag end,
        Move = {right = step(1, 0), left = step(-1, 0), down = step(0, 1),
            up = step(0, -1), sequence = function(steps) return steps end},
        PartyCount = function() return partyCount end,
        Flag = function(id)
            if id == 0x73 then return wirelessClub end
            if id == 0x963 then return shoes end
            assert(id == 0x961)
            return partyMenu
        end,
        FlagSet = function(id, value)
            assert(value == 1)
            if id == 0x73 then
                assert(state.chenParcel == "delivered" and wirelessClub == 0)
                wirelessClub = value
                return
            end
            if id == 0x963 then
                assert(shoes == 0)
                shoes = value
                return
            end
            assert(id == 0x961)
            partyMenu = value
        end,
        OpenStarterCase = function()
            local e = {species = {}}
            emit("starter.choices", e)
            assert(table.concat(e.species, ",") == "1,4,7")
            choice = 2
            return true
        end,
        TakeStarterChoice = function() local c = choice choice = nil return c end,
        AddPartyMember = function(id, level) assert(id == 4 and level == 5) return true end,
        StartTrainerDuel = function(row, name, class, theme)
            if class == 117 then assert(theme == 2284, "Blue needs the HGSS battle theme") end
            assert(labMusic == "HGSS:SEQ_1088")
            assert(name == (state.rivalName or "Blue") and class == 117)
            assert(row == 616 + (name == "Blue" and 53 or 1))
            local e = {trainer_id = row}
            emit("battle.trainer_mon", e)
            assert(e.species == 7 and e.level == 5)
            fighting = true
            return true
        end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        Choose = function() return 40 end,
        TakeChoice = function(ticket) assert(ticket == 40) return 1 end,
        Ask = function(text)
            if text:find("So! You want") then confirm = true end
            return 42
        end,
        DespawnNPC = function(id)
            if id == 0 then assert(not state.metChen) oak = nil return true end
            assert(id == 1 and ready and zone == 433 and not require("mods.scenario-kit.quest").active())
            if busy then return false, "busy" end
            if not rival then return false, "stale" end
            return rival:Despawn()
        end,
        ListNPCs = function() return {} end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1,
        GetNPC = function(id)
            assert(id == "guide" and zone == 428)
            return guide
        end,
        SpawnNPC = function(spec)
            assert(spec.zone == zone)
            if spec.id == "starterRed" then
                assert(zone == 433 and spec.sprite == 0x3125 and spec.x == 7 and spec.z == 11)
                assert(not red and #starterBalls == 2)
                red = labActor(spec.x, spec.z)
                return red
            end
            if zone == 433 then
                assert(spec.sprite == 12548 and state.chenParcel == "delivered" and not rival)
            else assert(spec.sprite == 12549) end
            local actor = {x = spec.x, z = spec.z}
            if zone == 429 then
                assert(not guide and spec.nextZone == 428)
                guide = actor
            end
            function actor:ApproachPlayer(range, dir)
                assert(self == guide and self.z == 249 and range == 5 and dir == 0)
                alerts = alerts + 1
                self.z = 245
                return true
            end
            function actor:Face(dir)
                assert(self == guide and self.x == 54 and self.z == 269 and dir == 0)
                self.dir = dir
                return true
            end
            function actor:OpenDoor()
                assert(self.dir == 0 and outside.x == 53 and outside.z == 269)
                self.open = true
                return true
            end
            function actor:Play(steps)
                for _, step in ipairs(steps) do
                    self.x = self.x + step.dx * step.count
                    self.z = self.z + step.dz * step.count
                end
            end
            function actor:Inspect() return self end
            function actor:Stop() assert(zone == 433 and self.z == 11) end
            function actor:Despawn()
                assert(zone == 428 and self == guide and self.open)
                assert(self.x == 54 and self.z == 268)
                guide = nil
            end
            return actor
        end,
        HoldDirections = function(dir)
            if not dir then return end
            if exitPos then
                assert(dir == 0)
                exitPos = {zone = 433, x = lane, z = 10}
                return
            end
            if zone == 433 and require("mods.scenario-kit.quest").active() == "starter" then
                if dir == 0 then labPlayer.z = labPlayer.z - 1
                else assert(dir == 3) labPlayer.x = labPlayer.x + 1 end
                return
            end
            if zone == 439 then
                if dir == 0 then centerPos.z = centerPos.z - 1
                else assert(dir == 3) centerPos.x = centerPos.x + 1 end
                return
            end
            assert(zone == 429 or zone == 428)
            if dir == 1 then outside.z = outside.z + 1
            elseif dir == 3 then assert(outside.z == 269) outside.x = outside.x + 1
            elseif dir == 0 then assert(outside.x == 54) outside.z = outside.z - 1
            else error("Unexpected direction") end
        end,
        PlaySound = function(seq)
            assert(seq == 2110 and heals > healSounds)
            healSounds = healSounds + 1
            return true
        end,
        HealParty = function()
            assert(not fighting and math.abs(oak.x - lane) + math.abs(oak.z - 11) == 1)
            assert(oak.dir == (lane == 6 and 2 or 1))
            assert(messages[#messages]:find("heal"))
            if retryHeal then retryHeal = false return false end
            heals = heals + 1
            return true
        end,
        GetPlayer = function()
            if exitPos then return {position = exitPos} end
            if zone == 433 and require("mods.scenario-kit.quest").active() == "starter" then
                return {position = labPlayer}
            end
            if zone == 428 or zone == 429 then return {position = outside} end
            if zone == 439 then return {position = centerPos} end
            return {position = require("mods.scenario-kit.quest").active() == "blue" and {x = lane, z = 11} or {x = 7, z = 4}}
        end,
        ShowMessage = function(text)
            if text == "Red: ..." then assert(red and #starterBalls == 3 and labMusic == 2157) end
            if text:find("Not much of a talker", 1, true) then
                assert(labMusic == 2111 and not red and messages[#messages] == "Red: ...")
            end
            if text:find("Take these with you!", 1, true) then assert(not next(hiddenDevices)) end
            if text:find("To make a complete guide", 1, true) then assert(hiddenDevices[7] and hiddenDevices[8]) end
            assert(ready)
            if text:find("Let's check out our Pokémon", 1, true) then assert(labMusic == "HGSS:SEQ_1088") end
            if zone == 439 and text:find("Hey! You came from Pallet Town?", 1, true) then
                assert(centerPos.x == 7 and centerPos.z == 19)
            elseif zone == 439 and text:find("order came in") then
                assert(centerPos.x == 9 and centerPos.z == 16 and bag[627] == 1)
            end
            messages[#messages + 1] = text
            return true
        end,
        GetPlayerFacing = function() return 2 end,
        ControlNPC = function(name, object)
            if zone == 433 and object == 3 then return aide end
            if zone == 433 and object == 0 then return oak end

            if object == 1 then
                assert(zone == 433)
                return rival
            end
        end,
        Zone = function() return zone end, FieldReady = function() return ready end,
        GivePokedex = function()
            if dexFailure then return false end
            grants = grants + 1
            return true
        end,
        SetPokedexRegions = function(keys)
            assert(#keys == 1 and keys[1] == "kanto")
            return true
        end,
        NationalDexSet = function() error("unexpected National Dex grant") end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(filter, interact, update)
    hidden, hooks["npc.talk"], tick = filter, {interact}, update
end, {
    playerIdle = yes,
    control = Mod.Game.ControlNPC,
    position = function(id)
        local a = Mod.Game.ControlNPC("", id)
        if not a then return nil, "absent" end
        return {x = a.x, z = a.z, dir = a.dir}
    end,
})
require("mods.kanto.tests.support.maps")(true)
dofile("mods/kanto/tests/support/tables.lua")
dofile("mods/kanto/main.lua")

-- A first-wave Q1 save lacks the second-wave fields. Completing scenes
-- from each new module must not lose Brock or the original starter.
saved = "Q1" .. string.pack("<s2s2s2s2", "beatBrock", "true", "starterChoice1g", "3")
emit("save.load")
assert(state.beatBrock and state.starterChoice1g == 3 and not state.gotSSTicket and not state.moonFossil)
assert(not state.casinoCoins and not state.casinoWelcome)
state.casinoCoins, state.casinoWelcome = 229, true
state.moonFossil, state.beatMisty, state.billStage = "Helix", true, "human"
state.beatRoute25Trainer9, state.gotSSTicket = true, true
reload()
assert(state.beatBrock and state.starterChoice1g == 3 and state.moonFossil == "Helix")
assert(state.casinoCoins == 229 and state.casinoWelcome)
assert(state.beatMisty and state.billStage == "human" and state.beatRoute25Trainer9 and state.gotSSTicket)

for _, legacy in ipairs({"2", "1:2"}) do
    saved = legacy
    emit("save.load")
    assert(state.metChen and state.starterChoice1g == 2 and not state.blueBattleCompleted)
    emit("save.begin")
    assert(saved:sub(1,2) == "Q1")
    reload()
    assert(state.starterChoice1g == 2)
end
for _, legacy in ipairs({"done", "1:done", "1:waiting"}) do
    saved = legacy
    emit("save.load")
    assert(state.blueBattleCompleted and not state.chenParcel)
    emit("save.begin")
    assert(saved:sub(1,2) == "Q1")
    reload()
    assert(state.blueBattleCompleted and not state.starterChoice1g)
end
for choice = 1, 3 do
    for stage = 1, 4 do
        state.metChen, state.starterChoice1g = true, choice
        state.blueBattleCompleted = stage >= 2
        state.chenParcel = ({[3]="carrying", [4]="delivered"})[stage]
        local parcel = state.chenParcel
        reload()
        assert(state.metChen and state.starterChoice1g == choice)
        assert(require("zones.pallet.starter")().id == ({4, 7, 1})[choice])
        assert(require("zones.pallet.starter")("red").id == ({7, 1, 4})[choice])
        assert(state.blueBattleCompleted == (stage >= 2) and state.chenParcel == parcel)
    end
end

-- Batch two game ticks between observations on the defeat path.
local function advance(untilDone)
    for _ = 1, 120 do
        if untilDone() then return end
        for _ = 1, speed do emit("frame") end
    end
    error("Scene stalled: " .. tostring(require("mods.scenario-kit.quest").active()))
end

local function finish()
    advance(function() return not emit("menu.open") end)
    assert(not deferred)
end

local function finishReward(sprite)
    advance(function() return not ready end)
    assert(rewards[#rewards] == sprite)
    local count = #messages
    for _ = 1, 200 do emit("frame") end
    assert(#messages == count and emit("menu.open") and deferred)
    ready = true
    finish()
    assert(#messages > count)
end

saved = "1:"
emit("save.load")
assert(not state.metChen)

for run, outcome in ipairs({0, 1, 0}) do
    bag[676] = nil
    speed = run == 2 and 2 or 1
    shoes, wirelessClub = 0, 0
    emit("game.new")
    if run == 2 then state.rivalName = "Kai" end
    enter(431)
    emit("frame")
    assert(shoes == 1 and partyMenu == 0)
    enter(430)
    assert(not emit("menu.open"))
    assert(emit("npc.talk", {zone = 430, object_id = 0}))
    finish()
    enter(433)
    assert(hidden({zone = 433, object_id = 0}) and not emit("menu.open"))
    assert(emit("npc.talk", {zone = 433, object_id = 1}))
    finish()
    assert(not state.starterChoice1g)
    enter(429)
    outside = {x = 48 + run % 2, z = 244}
    emit("player.step", {zone = 429, x = outside.x, z = 245})
    emit("player.step", {zone = 429, x = outside.x, z = 244})
    finish()
    assert(state.metChen and outside.z == 256 and guide)
    assert(warnings == run and alerts == run)
    enter(428)
    finish()
    assert(outside.x == 54 and outside.z == 268 and not guide)
    reload()
    assert(saved:sub(1,2) == "Q1" and state.metChen)
    assert(not hidden({zone = 433, object_id = 0}))
    local first = #messages + 1
    enter(433)
    assert(partyMenu == 0)
    finishReward("Charmander")
    assert(#starterBalls == 3 and not red and rival.x == 6 and rival.z == 4)
    assert(messages[#messages - 1]:find("Not much of a talker", 1, true))
    assert(partyMenu == 1)
    assert(state.starterChoice1g == 2)
    assert(require("mods.scenario-kit.quest").status("parcel") == "LOCKED" and #require("mods.scenario-kit.quest").journal() == 3)
    for i = first, #messages do assert(not messages[i]:lower():find("parcel")) end
    -- A save from before the starter unlocked the native party menu.
    partyMenu, partyCount, shoes = 0, 1, 0
    reload()
    enter(439)
    emit("frame")
    assert(partyMenu == 1 and shoes == 1)
    partyMenu, partyCount = 0, 0
    assert(not state.chenParcel and not emit("menu.open"))
    enter(433)
    lane = run + 5
    emit("frame")
    assert(rival and oak)
    entries[433]()
    assert(sides[5] and sides[9])
    -- Appearing on the exit or just turning south is not a southbound step.
    emit("player.step", {zone = zone, x = lane, z = 11, dir = 0})
    emit("player.step", {zone = zone, x = lane, z = 11, dir = 1})
    assert(not emit("menu.open"))
    -- Approach from the west, the centre and the east.
    local dx = 7 - lane
    emit("player.step", {zone = zone, x = lane - dx, z = dx == 0 and 10 or 11})
    emit("player.step", {zone = zone, x = lane, z = 11, dir = ({3,1,2})[run]})
    advance(function() return fighting end)
    emit("battle.end", {trainer_id = {2}, outcome = 1})
    emit("frame")
    assert(emit("menu.open") and heals == run - 1)
    emit("battle.end", {trainer_id = {616 + (run == 2 and 1 or 53)}, outcome = outcome})
    fighting = false
    fadeTicks = 60 -- The field music is still fading in after battle.
    finish()
    assert(hidden({zone = 433, object_id = 1}))
    assert(not hidden({zone = 433, object_id = 0}))
    assert(not hidden({zone = 439, object_id = 1}))
    assert(labMusic == 2111)
    assert(state.blueBattleCompleted and exits == run and not rival)
    assert(sides[5] == false and sides[9] == false)
    local visit = require("mods.scenario-kit.quest").journal()[4]
    assert(visit.status == "AVAILABLE")
    assert(not (visit.title .. visit.description .. visit.objectives[1].text):lower():find("parcel"))
    assert(heals == run and healSounds == run and oak.x == 7 and oak.z == 3 and oak.dir == 1)
    enter(431)
    enter(433)
    ready = false
    emit("frame")
    assert(rival and not emit("menu.open"))
    ready, busy = true, true
    emit("frame")
    assert(rival and not emit("menu.open"))
    busy = false
    emit("frame")
    assert(not rival and oak)
    rival = labActor(6, 4)
    reload()
    emit("frame")
    assert(not rival and oak)
    emit("player.step", {zone = zone, x = 7, z = 4})
    exitPos, oak.dir = {x = 8, z = 3}, 1
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    emit("frame")
    assert(oak.dir == 3)
    finish()
    assert(oak.dir == 1)
    exitPos = nil
    assert(not emit("npc.talk", {zone = 439, object_id = 0}))
    assert(not emit("npc.talk", {zone = zone, object_id = 1}))
    assert(not emit("menu.open"))
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    finish()
    assert(messages[#messages]:find("Viridian") and not messages[#messages]:find("parcel"))
    local afterReminder = #messages
    for i = 1, 60 do
        emit("player.step", {zone = zone, x = 7, z = 4, dir = i % 4})
        emit("frame")
    end
    assert(#messages == afterReminder and not emit("menu.open"))
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    finish()
    assert(#messages == afterReminder + 1)
    emit("player.step", {zone = zone, x = 7, z = 11, dir = 1})
    assert(not emit("menu.open"))

    enter(439)
    ready = false
    emit("frame")
    assert(emit("menu.open") and not state.chenParcel)
    ready = true
    bag.full = true
    finish()
    assert(centerPos.x == 9 and centerPos.z == 16)
    assert(not state.chenParcel and bag[627] == 0 and exits == run)
    reload()
    assert(not state.chenParcel and state.blueBattleCompleted)
    bag.full = false
    enter(439)
    local before = #messages
    finishReward(627)
    assert(messages[before + 1]:find("Hey! You came from Pallet Town?", 1, true))
    assert(exits == run)
    assert(bag[627] == 1)
    if outcome == Mod.Game.OUTCOME_LOSS then bag[627] = 0 end -- Legacy save without the bag item.
    reload()
    emit("frame")
    assert(bag[627] == 1 and bag[459] == 1)
    assert(state.chenParcel == "carrying" and state.blueBattleCompleted)
    enter(439)
    assert(not emit("menu.open"))
    enter(433)
    emit("frame")
    assert(not rival and not emit("menu.open"))
    emit("player.step", {zone = zone, x = 7, z = 5})
    assert(not emit("menu.open"))
    emit("player.step", {zone = zone, x = 7, z = 4})
    assert(not emit("npc.talk", {zone = zone, object_id = 1}))
    assert(not emit("menu.open") and bag[627] == 1)
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    assert(emit("menu.open"))
    if run == 1 then
        bag[627], bag.full = 0, true
        finish()
        assert(state.chenParcel == "carrying" and messages[#messages]:find("haven't received"))
        bag.full = false
        assert(emit("npc.talk", {zone = zone, object_id = 0}))
    end
    hiddenDevices = {}
    entries[433]()
    dexFailure = true
    finish()
    assert(state.chenParcel == "carrying" and bag[627] == 1 and grants == run - 1)
    assert(wirelessClub == 0)
    assert(not next(hiddenDevices))
    dexFailure = false
    assert(emit("npc.talk", {zone = zone, object_id = 0}))
    local first = #messages + 1
    finishReward("pokedex")
    assert(wirelessClub == 1)
    assert(sides[5] and sides[9])
    assert(hiddenDevices[7] and hiddenDevices[8])
    assert(not rival and oak)
    assert(table.concat(messages, " ", first):find((run == 2 and "Kai" or "Blue") .. ": Gramps!"))
    assert(#rewards == 4 * run - 1)
    wirelessClub = 0 -- Existing save from before the unlock.
    reload()
    emit("frame")
    assert(state.chenParcel == "delivered" and wirelessClub == 1)
    assert(state.navdexPending and reserved == "433" and not bag[676])
    sides = {}
    starterBalls = {}
    entries[433]()
    assert(sides[5] and sides[9])
    aide = labActor(4, 11)
    aide.dir = 1
    emit("player.step", {zone = 433, x = lane - dx, z = dx == 0 and 10 or 11})
    local exit = {zone = 433, x = lane, z = 11, dir = ({3,1,2})[run]}
    if run == 3 then
        exitPos, bag.full = exit, true
        emit("player.step", exit)
        finish()
        assert(exitPos.z == 11 and not bag[676] and messages[#messages]:find("try again later"))
        exitPos, bag.full = nil, false
    else
        emit("player.step", exit)
        finishReward(676)
        assert(bag[676] == 1)
    end
    assert(sides[5] == false and sides[9] == false)
    assert(not reserved and not state.navdexPending)
    assert(aide.x == 4 and aide.dir == 1)
    emit("player.step", {zone = 433, x = lane, z = 10})
    emit("player.step", exit)
    assert(not emit("menu.open"))
    hiddenDevices = {}
    starterBalls = {}
    entries[433]()
    assert(#starterBalls == 3)
    assert(hiddenDevices[7] and hiddenDevices[8])
    local entry = require("mods.scenario-kit.quest").journal()[4]
    assert(entry.status == "REWARDED" and entry.objectives[1].current == 1)
    assert(entry.turnInZone == 433 and entry.turnInNpc == 0 and not entry.reward.national and entry.reward.title == "Kanto Pokédex")
    enter(439)
    enter(433)
    emit("player.step", {zone = zone, x = 7, z = 4})
    emit("frame")
    local function visit()
        assert(emit("npc.talk", {zone = zone, object_id = 0}))
        finish()
    end
    visit()
    assert(not bag[4])
    state.beatRoute22Early, bag[4] = true, 1
    visit()
    assert(not state.oakBalls and bag[4] == 1)
    bag[4], caught = nil, 2
    visit()
    assert(not state.oakBalls and not bag[4])
    caught, bag.full = 1, true
    visit()
    assert(not state.oakBalls and not bag[4])
    bag.full = false
    visit()
    assert(state.oakBalls and bag[4] == 5)
    bag[4] = nil
    reload()
    visit()
    assert(not bag[4] and messages[#messages]:find("Oak:"))
    local appraisals = {}
    for count = 0, 150, 10 do
        caught = count
        visit()
        local appraisal = messages[#messages]
        assert(not appraisals[appraisal])
        appraisals[appraisal] = true
        caught = math.min(count + 9, 151)
        visit()
        assert(messages[#messages] == appraisal)
    end
    assert(messages[#messages]:find("completed my dream"))
    if run == 3 then
        local enabled, attempts = 0, 0
        Mod.Game.NationalDex = function() return enabled end
        Mod.Game.NationalDexSet = function()
            attempts = attempts + 1
            if attempts == 1 then return -1 end
            enabled = 1
            return 0
        end
        local ask = Mod.Game.Ask
        Mod.Game.Ask = function(text)
            assert(text:find("other regions"))
            confirm = true
            return 42
        end
        state.leagueChampion, caught = true, 59
        visit()
        assert(messages[#messages]:find("60 different") and attempts == 0)
        caught = 60
        visit()
        assert(attempts == 0 and messages[#messages]:find("Bill"))
        state.seviiTrip = 3
        visit()
        assert(attempts == 1 and enabled == 0 and messages[#messages]:find("failed"))
        assert(emit("npc.talk", {zone = zone, object_id = 0}))
        finishReward("pokedex")
        visit()
        assert(enabled == 1 and attempts == 2 and appraisals[messages[#messages]])
        state.leagueChampion, Mod.Game.Ask = nil, ask
    end
    caught = 1
    assert(not rival and oak and not emit("menu.open") and grants == run)
    assert(bag[627] == 0 and bag[459] == 1)
end
saved = "1:done"
emit("save.load")
enter(439)
ready = false
emit("frame")
assert(deferred and emit("menu.open"))
enter(431)
ready = true
emit("frame")
assert(not deferred and not emit("menu.open") and not state.chenParcel)
enter(439)
for _ = 1, 120 do
    if not ready then break end
    emit("frame")
end
finishReward(627)
assert(bag[627] == 1 and not emit("menu.open"))
local Q = require("mods.scenario-kit.quest")
local blue = Q.map(433):npc(1)
local _, unavailable = blue:position()
assert(unavailable == "unavailable")
enter(433)
emit("frame")
local _, absent = blue:position()
assert(absent == "absent")

-- Abandon a live native walk, then fail inside a new one. Neither lease survives.
local stopped = 0
function oak:Stop() stopped = stopped + 1 end
local failRoute = false
function oak:Play()
    if failRoute then error("failed route") end
    self.state = "playing"
    return true
end
local function walk() Q.map(433):npc(0):walkTo(7, 5) end
Q.run("cancel", walk)
emit("frame")
Q.cancel()
assert(stopped == 1 and not deferred and not Q.active())
failRoute = true
Q.run("failure", walk)
local ok, err = pcall(tick)
assert(not ok and err:find("failed route") and stopped == 2 and not deferred)
Q.run("interrupt", function() Q.ask("continue?") end)
emit("frame")
enter(430)
assert(not Q.active() and not deferred)
enter(433)
Q.run("reload", function() Q.ask("continue?") end)
emit("frame")
emit("save.load")
assert(not deferred and not Q.active())
emit("confirm.done", {ticket = 42, answer = 1})
ready = false
Q.run("timeout", walk)
for _ = 1, 1799 do tick() end
ok, err = pcall(tick)
assert(not ok and err:find("timeout @433: field") and not deferred)
ready = true
assert(Q.run("recovered", function() end))
finish()
print("Kanto scenes OK")
