local L = require("campaign.kanto_text")
local Movement = require("mods.actors.movement")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local healParty = require("systems.services.heal_party")
local actors = require("characters.actors")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local npcs, player, M = require("data.npcs"), Q.player, Patrol.Move
local met = Q.completed("intro")
local needsPartner = Q.notCompleted("starter")

local state, items = Q.data, require("data.items")
local names = {}
function names.player() return G.GetPlayer().name or L("character.red") end
function names.rival() return state.rivalName or L("character.blue") end

Q.map(431):onInteract(3, 3, (require("systems.services.item_pc")))

npcs.oak:visibleWhen(met)
actors.onTalk(npcs.blue, function()
    if not met() then
        Q.say(L("intro.1_yo_2_gramps_isnt_around", names.rival(), names.player()))
    elseif needsPartner() then
        Q.say(L("intro.1_go_ahead_and_choose_2", names.rival(), names.player()))
    else
        Q.say(L("intro.1_my_pok_mon_looks_a", names.rival()))
    end
end, Q.notCompleted("blue"))

local function restAtHome()
    Q.say(L("intro.mom_1_you_should_take_a", names.player()))
    healParty()
    Q.say(L("intro.mom_oh_good_you_and_your"))
end

actors.onTalk(npcs.mom, function()
    if needsPartner() then
        Q.say(G.GetPlayer().sex == 1 and L("intro.mom_my_little_girl_is_off")
            or L("intro.mom_i_packed_an_extra_pair"))
        Q.say(L("intro.prof_oak_next_door_is_looking"))
    else
        restAtHome()
    end
end)

-- Only a blackout arrives beside Mom. The door and stairs lead elsewhere.
Q.map(430):onEnter(function(previous, reason)
    if reason ~= "route" or not previous then return end
    local function besideMom()
        local p = player:position()
        return p and p.x == 10 and p.z == 6
    end
    if G.FieldReady() and not besideMom() then return end
    Q.run("home-recovery", function()
        if not besideMom() then return end
        local before = npcs.mom:position()
        npcs.mom:face(3)
        for _ = 1, 24 do
            if G.GetPlayerFacing() == 2 then break end
            G.HoldDirections(2)
            coroutine.yield()
        end
        G.HoldDirections()
        restAtHome()
        if before and before.dir then npcs.mom:face(before.dir) end
    end)
end)

actors.place {zone = 428, id = "pallet-girl", sprite = 14, x = 41, z = 264, dir = 1,
    talk = function()
        Q.say(L("intro.im_raising_pok_mon_too_when"))
    end}
actors.place {zone = 428, id = "pallet-fisher", sprite = 12574, x = 50, z = 272, dir = 2,
    talk = function()
        Q.say(L("intro.technology_is_incredible_you_can_store"))
    end}

local function townSign()
    Q.say(L("intro.pallet_town_north_to_route_1"))
    state.readPalletSign = true
end
Q.map(428):onInteract(46, 264, townSign)
actors.place {zone = 428, id = "pallet-reader", sprite = 26, x = 47, z = 264, dir = 2,
    talk = function(actor)
        if state.readPalletSign then
            return Q.say(L("intro.i_painted_that_arrow_twice_the"))
        end
        Q.say(L("intro.lost_stand_next_to_a_sign"))
        actor:Face(2)
        townSign()
    end}

local lab = Q.map(433)
actors.onTalk(lab:npc(2), function()
    Q.say(L("intro.prof_oak_is_the_authority_on"))
end)
for id = 3, 4 do
    actors.onTalk(lab:npc(id), function()
        if not state.leagueChampion then return Q.say(L("intro.i_study_pok_mon_as_prof")) end
        Q.say(id == 3 and L("intro.the_professor_is_recording_a_radio")
            or L("intro.daisy_can_groom_a_pok_mon"))
    end)
end

-- After returning to town with the map, Daisy switches to her care advice.
local blueHouse = Q.map(432)
Q.map(428):onEnter(function()
    if state.townMapReceived then state.daisyAdvice = true end
end)
blueHouse:onInteract(7, 6, function() Q.say(L("intro.its_a_big_map_this_looks")) end,
    function() return not state.townMapReceived and not player:hasItem(items.townMap) end)
Mod.On("player.step", function()
    if state.groomingSteps then
        state.groomingSteps = state.groomingSteps > 1 and state.groomingSteps - 1 or nil
    end
end)
local function groom()
    if state.groomingSteps then
        return Q.say(L("intro.im_washing_my_brushes_take_a", state.groomingSteps))
    end
    if Q.ask(L("intro.youve_come_a_long_way_champion")) ~= 1 then
        return Q.say(L("intro.ill_put_the_brush_away_for"))
    end
    local mon, why = Q.choosePokemon(L("intro.who_needs_a_little_care"), function(p) return p:Name() end)
    if why == "empty" then return Q.say(L("intro.bring_a_pok_mon_with_you")) end
    if not mon then return end
    if mon.isEgg == 1 then return Q.say(L("intro.lets_wait_until_it_hatches")) end
    if mon.friendship == 255 then return Q.say(L("intro.1_already_feels_completely_at_home", mon:Name())) end
    mon.friendship = math.min(255, mon.friendship + 10)
    state.groomingSteps = 256
    Q.say(L("intro.daisy_gently_brushes_1_it_nestles", mon:Name()))
end
actors.onTalk(blueHouse:npc(0), function()
    if state.leagueChampion and (state.townMapReceived or player:hasItem(items.townMap)) then return groom() end
    if state.daisyAdvice then
        Q.say(L("intro.pok_mon_are_living_things_if"))
    elseif state.townMapReceived or player:hasItem(items.townMap) then
        state.townMapReceived = true
        Q.say(L("intro.use_the_town_map_to_find"))
    elseif state.chenParcel ~= "delivered" then
        Q.say(L("intro.hi_1_2_is_out_at", names.player(), names.rival()))
    else
        Q.say(L("intro.grandpa_asked_you_to_run_an"))
        if not player:receiveItem(items.townMap) then
            Q.say(L("intro.you_have_too_much_stuff_with"))
            return
        end
        state.townMapReceived = true
        Q.reward(items.townMap, L("intro.town_map"), L("intro.key_items"), items.keyItemJingle)
        Q.say(L("intro.1_got_a_town_map", names.player()))
    end
end)

-- The outdoor maps share world coordinates. Route 1 starts at the north
-- edge of town (z=256). Its first tall grass is at z=243 in both lanes.
local function guide(zone, x, z, dir, nextZone)
    local spec = {id = "guide", zone = zone, nextZone = nextZone, sprite = 12549, x = x, z = z, dir = dir}
    for _ = 1, 90 do
        local actor, why = Patrol.SpawnNPC(spec)
        if why ~= "busy" then return actor end
        G.HoldDirections()
        coroutine.yield()
    end
end

local function pause(frames)
    for _ = 1, frames do
        G.HoldDirections()
        coroutine.yield()
    end
end

local function walkToLab(oak, x, z)
    oak:Play(M.sequence({M.down(269 - z), M.right(54 - x)}))
end

local oakTheme = 2093 -- HG_1067 in wb_sound_data.sdat/sdat.txt

local function meet()
    local x = player:position().x
    -- The next outdoor boundary restores the town theme automatically.
    G.ChangeMusic(oakTheme, 4, 0)
    Q.say(L("intro.oak_hey_wait_dont_go_out"))
    local oak = guide(429, x, 249, 0, 428)
    if oak and not oak:ApproachPlayer(5, 0) then
        -- If the alert was interrupted, only walk the remaining distance.
        local pos = oak:Inspect()
        if pos and pos.z > 245 then Q.walk(oak, {M.up(pos.z - 245)}, 600) end
        G.HoldDirections(1)
        coroutine.yield()
        G.HoldDirections()
    end
    Q.say(L("intro.oak_its_unsafe_wild_pok_mon"))
    Q.say(L("intro.you_need_your_own_pok_mon"))

    -- The same movement continues while the player crosses into town.
    if oak then walkToLab(oak, x, 245) end
    return player:walkTo(x, 254)
end

local function backToTown()
    player:walkTo(player:position().x, 256)
end

Q.define {
    id = "intro", title = L("intro.leaving_pallet_town"),
    description = L("intro.explore_the_town_and_follow_the"),
    start = {
        zone = 429, step = function(e) return e.z == 244 end,
        scene = meet, onStarted = backToTown,
    },
    objectives = {{id = "meet", kind = "scene", text = L("intro.explore_the_north_exit")}},
    read = function() return Q.data.metChen and "REWARDED" or nil end,
    write = function() Q.data.metChen = true end,
}

-- Crossing the map boundary ends the route scene. Resume in the village.
World.connection(Q, 429, 428, function()
    if not met() or not needsPartner() then return end
    Q.run("escort", function()
        local x = player:position().x
        local oak = Patrol.GetNPC("guide")
        if not oak then
            -- A save resumed on Route 1 can have no active escort.
            oak = guide(428, x, 258, 1)
            if oak then walkToLab(oak, x, 258) end
        end
        local arrived = Movement.escort {
            actor = oak, optional = true, timeout = 600,
            waypoints = {{x, 269}, {53, 269}},
        }
        if oak then
            local pos = oak:Inspect()
            if arrived and pos and pos.x == 54 and pos.z == 269 and oak:Face(0) then
                pause(10)
                if oak:OpenDoor() then
                    pause(20)
                    Q.walk(oak, {M.up(1)}, 600)
                    pause(16) -- Let the door close before releasing the model.
                end
            end
            oak:Despawn()
        end
        if not arrived then return end
        if player:walkTo(54, 269) then player:walkTo(54, 268) end
    end)
end)

-- A player who left the escort early still needs a partner to go north.
Q.map(429):onStep(function(e)
    if e.z == 244 and met() and needsPartner() then
        Q.run("return", backToTown)
    end
end)

return names
