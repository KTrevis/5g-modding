local L = require("campaign.kanto_text")
local cutscene = require("mods.cutscene-kit.cutscene")
local classes = require("data.classes")
local onEnd = require("mods.scenario-kit.scene").onEnd
local region = require("campaign.region")
local registry = require("mods.regions.registry")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, actors = Q.data, require("characters.actors")
local items = require("data.items")
local ZONE, THUNDER, TM24 = 551, 2, 351
local gym = Q.map(ZONE)

local function open()
    return state.vermilionLocks == 2 or state.beatSurge
end

local function status()
    if open() then
        Q.say(L("vermilion.the_power_is_off_you_can"))
    elseif state.vermilionLocks == 1 then
        Q.say(L("vermilion.one_electric_fence_is_still_up"))
    else
        Q.say(L("vermilion.two_electric_fences_block_the_aisle"))
    end
end

-- HeartGold land 313. Each electric screen spans the three centre tiles.
-- Keep their pivots distinct while parked beyond the southern camera limit.
local function barrier(index, powered)
    local z = index == 1 and 10 or 8
    for x=5,7 do G.SetTileBlocked(x, z, powered) end
    local here, away = z + .25, z + 32
    if powered then
        G.MoveProp(6.5, away, 6.5, here)
    else
        G.MoveProp(6.5, here, 6.5, away)
    end
end

for index,z in ipairs({10,8}) do
    local function powered()
        return not open() and (state.vermilionLocks or 0) < index
    end
    actors.onEnter(ZONE, function() barrier(index, powered()) end)
    for x=5,7 do gym:onInteract(x, z, status, powered) end
end

local function switch(unlocked, sound)
    local player = Q.player:position()
    local camera = player and cutscene.camera(6, 9, 14, onEnd)
    if camera then cutscene.wait(32) end
    G.PlaySound(sound)
    state.vermilionLocks = unlocked
    if unlocked == 0 then barrier(1, true) else barrier(unlocked, false) end
    if camera then
        cutscene.wait(36)
        camera.pan(player.x, player.z, 14)
        cutscene.wait(28)
        camera.release()
    end
end

-- Row-major, one-based. Draw from the actual neighbours even on corners.
local function wireBins()
    local first = math.random(15)
    local adjacent = {}
    if first > 5 then adjacent[#adjacent+1] = first-5 end
    if first <= 10 then adjacent[#adjacent+1] = first+5 end
    if first % 5 ~= 1 then adjacent[#adjacent+1] = first-1 end
    if first % 5 ~= 0 then adjacent[#adjacent+1] = first+1 end
    state.vermilionFirst, state.vermilionSecond = first, adjacent[math.random(#adjacent)]
end

actors.onEnter(ZONE, function()
    if open() or state.vermilionFirst then return end
    if state.vermilionLocks == 1 then
        -- Preserve the clue given to players who saved mid-puzzle before the update.
        state.vermilionFirst, state.vermilionSecond = 8, 9
    else
        wireBins()
    end
end)

local function inspectBin(x, z)
    local index = (z-12)//2*5 + x//2
    if open() then
        Q.say(L("vermilion.both_electric_fences_are_off"))
    elseif state.vermilionLocks == 1 then
        if index == state.vermilionSecond then
            switch(2, 1369)
            Q.say(L("vermilion.click_both_fences_are_off_the"))
        else
            switch(0, 1370)
            wireBins()
            Q.say(L("vermilion.buzz_both_fences_are_back_on"))
        end
    elseif index == state.vermilionFirst then
        switch(1, 1365)
        Q.say(L("vermilion.click_one_fence_down_try_a"))
    else
        Q.say(L("vermilion.just_trash_no_switch_under_this"))
    end
end

for z = 12, 16, 2 do
    for x = 2, 10, 2 do
        gym:onInteract(x, z, function() inspectBin(x, z) end)
    end
end

actors.place {id = "verm-guide", zone = ZONE, x = 9, z = 20, sprite = 82, dir = 2,
    talk = function()
        if state.beatSurge then Q.say(L("vermilion.the_whole_port_heard_that_last")) return end
        Q.say(L("vermilion.the_crew_hid_two_switches_under"))
        status()
    end}

local function trainer(flag, x, z, dir, range, sprite, name, class, party, before, after)
    Trainer.place {zone = ZONE, id = flag,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = before, after = after, leader = "beatSurge"}
end

trainer("beatVermilionWorker", 1, 17, 3, 3, 67, L("vermilion.finn"), 44, {{25,21,9,86,98,104,21}, {25,21,9,86,98,104,21}},
    L("vermilion.finn_my_two_partners_light_up"),
    L("vermilion.finn_try_the_bins_beside_the"))
trainer("beatVermilionMusician", 5, 15, 2, 2, 56, L("vermilion.kit"), 30,
    {{100,21,43,33,103,49,209}, {81,21,42,84,48,49,86}},
    L("vermilion.kit_my_amp_just_blew_a"),
    L("vermilion.kit_hear_that_hum_each_lock"))
trainer("beatVermilionGentleman", 11, 11, 2, 3, 44, L("vermilion.hugh"), 76, {{25,23,9,86,98,104,21}},
    L("vermilion.hugh_one_small_spark_can_start"),
    L("vermilion.hugh_a_wrong_guess_rewires_the"))

local surge = gym:npc(0)
surge:visibleWhen(require("systems.trainers.vs_seeker").home(3))
actors.onTalk(surge, function()
    if not open() then status() return end
    if not state.beatSurge then
        Q.say(L("vermilion.lt_surge_you_cut_the_power"))
        if not Trainer.fight(surge, L("vermilion.lt_surge"), classes.surge, {{100,21,43,49,33,103,351}, {25,18,9,98,86,104,351}, {26,24,9,98,86,104,351}}) then return end
        state.beatSurge = true
        Q.say(L("vermilion.lt_surge_quick_on_your_feet"))
    end
    local granted, received = registry.receiveBadge(region, THUNDER)
    if not granted then return Q.say(L("vermilion.lt_surge_give_me_a_moment")) end
    if received then
        Q.say(L("vermilion.you_received_the_thunder_badge"))
        Q.say(L("vermilion.lt_surge_thats_your_clearance_to"))
    end
    if not state.gotTM24 then
        if not Q.player:receiveItem(TM24) then
            Q.say(L("vermilion.lt_surge_free_up_some_space"))
            return
        end
        state.gotTM24 = true
        Q.reward(TM24, L("vermilion.tm24"), L("vermilion.thunderbolt"), items.keyItemJingle)
        Q.say(L("vermilion.you_received_tm24_thunderbolt"))
    end
    Q.say(L("vermilion.lt_surge_thunderbolt_can_paralyze_its"))
end)
