local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local healParty = require("systems.services.heal_party")
local Q = require("mods.scenario-kit.quest")
local Shop = require("mods.shop-kit.shop")(Q)
local retry = require("systems.field.scene_retry")(16)
local actors = require("characters.actors")
local hall, league = Q.map(755), require("zones.league.league")
local plateau = {}
local toHall = World.warp {zone=755, x=6, z=21, dir=0, retry=retry}

Q.map(754):onInteract(18, 12, function()
    Q.say(L("plateau.indigo_plateau_league_registration_stra"))
end)

local interview = require("systems.field.field_journal").interview
local facing = {clerk = 1, challenger = 3, ["black-belt"] = 2}
local function staff(id, sprite, x, z, talk)
    if id == "black-belt" then talk = interview(9, talk) end
    if id == "challenger" then talk = interview(10, talk) end
    actors.place {zone = 755, id = "indigo-" .. id, sprite = sprite, x = x, z = z, dir = facing[id] or 1, talk = talk}
end

local function heal()
    if Q.ask(L("plateau.your_team_made_the_climb_too")) ~= 1 then return end
    healParty()
    Q.say(L("plateau.all_rested_youll_come_back_here"))
end

local shop = Shop.counter {
    prompt = L("plateau.what_do_you_need_for_the"),
    offers = {
        {item = 25, label = L("plateau.hyper_potion"), price = 1200},
        {item = 23, label = L("plateau.full_restore"), price = 3000},
        {item = 28, label = L("plateau.revive"), price = 1500},
        {item = 27, label = L("plateau.full_heal"), price = 600},
        {item = 2, label = L("plateau.ultra_ball"), price = 1200},
        {item = 3, label = L("plateau.great_ball"), price = 600},
        {item = 24, label = L("plateau.max_potion"), price = 2500},
        {item = 77, label = L("plateau.max_repel"), price = 700},
    },
    success = L("plateau.packed_and_ready_good_luck_in"),
    funds = L("plateau.youre_a_little_short_on_cash"),
    failed = L("plateau.theres_no_room_in_your_bag"),
}

staff("nurse", 78, 6, 19, heal)
staff("clerk", 77, 15, 19, shop)
hall:onInteract(6, 20, heal)
hall:onInteract(8, 20, (require("systems.services.item_pc")))
hall:onInteract(15, 20, shop)

staff("challenger", 31, 8, 22, function()
    Q.say(L("plateau.i_saved_my_last_revive_for"))
end)
staff("guide", 12554, 14, 10, function()
    Q.say(L("plateau.once_you_go_through_that_door"))
end)

staff("guard", 72, 9, 9, function()
    if Q.data.leagueChampion then
        if Mod.Game.NationalDex and Mod.Game.NationalDex() == 0 then
            Q.say(L("plateau.professor_oak_can_expand_your_pok"))
        end
        return Q.say(Q.data.seviiComplete and L("plateau.the_elite_four_have_finished_training")
            or L("plateau.celio_needs_a_champions_help_at"))
    end
    Q.say(L("plateau.stand_in_front_of_the_door"))
end)
staff("black-belt", 46, 15, 16, function()
    Q.say(L("plateau.your_team_wont_get_a_rest"))
end)

local function gate()
    return World.block(11, 8, not league.registered())
end
hall:onEnter(league.reset)
actors.onEnter(755, gate)

local patrol = require("mods.actors.patrol")
local wait = require("mods.cutscene-kit.cutscene").wait
local duelRed, rivalMusic = require("zones.mt_silver.red_duel"), require("systems.trainers.rival_music")
local redSprite = require("data.rival_sprites").red.sprite

-- The player is still in the lobby. Leave registration closed after the duel.
local function surprise()
    local M = patrol.Move
    local red = retry(patrol.SpawnNPC, {zone=755, id="red-league", sprite=redSprite, x=11, z=8, dir=0})
    if not red then return end
    if red:ExitDoor() then
        wait(20)
        if not Q.walk(red, {M.down(1)}) then return red:Despawn() end
    else
        red:Face(1)
    end
    wait(30)
    local restore = rivalMusic("red")
    local won = duelRed("league", hall:npc(red:Inspect().object), "foughtRedLeague", restore)
    if won == false then return end
    if won then
        wait(36)
        red:Face(0)
        wait(56)
        actors.leave(red, {M.right(1), M.down(10)}, nil, function(actor)
            Q.data.foughtRedLeague = true
            return actor:Despawn()
        end)
    else
        red:Despawn()
    end
    restore()
end

local function registrationDialogue()
    local accepted, why = league.register()
    if not accepted then
        if why == "party" then
            Q.say(L("plateau.bring_a_pok_mon_with_you"))
        else
            Q.say(L("plateau.registration_requires_all_eight_gym_bad"))
        end
        return
    end
    if Q.ask(L("plateau.eight_badges_confirmed_you_cant_turn")) ~= 1 then return end
    if World.block(11, 8, false, retry) then return true end
    Q.say(L("plateau.the_gate_is_stuck_please_register"))
end

local function register()
    -- Both triggers put the player two tiles east of the guard.
    local guard = patrol.GetNPC("indigo-guard")
    local before = guard and guard:Inspect()
    local original = before and before.dir
    if original then guard:Face(3) end
    local confirmed = registrationDialogue()
    if original then guard:Face(original) end
    if not confirmed then return end
    if not Q.data.leagueChampion and not Q.data.foughtRedLeague then
        surprise()
        if Mod.Game.Zone() == 755 then retry(gate) end
        return
    end
    league.start()
end

hall:onInteract(11, 8, register, function()
    local p = Q.player:position()
    return p and p.x == 11 and p.z == 9 and not league.registered()
end)
hall:onStep(function(e)
    if e.x == 11 and e.z == 9 and not league.registered() then
        Q.run("league-registration", register)
    elseif league.registered() and (e.x ~= 11 or e.z > 9) then
        league.reset()
        Q.run("league-close", function() retry(gate) end)
    end
end)

-- Called from the battle scene before a native whiteout can choose another Center.
function plateau.defeat()
    Q.player:heal()
    return plateau.returnToHall()
end

function plateau.returnToHall()
    -- A failed attempt must never permit a rematch in the same room.
    league.reset()
    if toHall() then return true end
    Q.say(L("plateau.the_way_back_is_blocked_take"))
    return false
end

return plateau
