local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local classes = require("data.classes")
local Movement = require("mods.actors.movement")
local Patrol = require("mods.actors.patrol")
local partnerReward = require("systems.services.partner_reward")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("systems.trainers.rival_music")
local state, actors = Q.data, require("characters.actors")
local Trainer, silph, items = require("systems.trainers.trainer"), require("zones.saffron.silph"), require("data.items")
local SEVENTH, OFFICE = 487, 491
local seventh, office = Q.map(SEVENTH), Q.map(OFFICE)

-- The original rival victory still unlocks the panel and Lapras on old saves.
local P = require("mods.progression-kit.progression")
local waiting = P.define("silph.rival", {
    P.flag(state, "beatSilphRival", L("silph_office.panel_still_guarded_by_team_rocket"), false),
    P.flag(state, "beatSilphBoss", L("silph_office.before_defeating_giovanni"), false),
})
local function panel() return World.block(22, 7, (waiting())) end
seventh:onInteract(22, 7, function() Q.say(L("silph_office.team_rocket_is_guarding_the_warp")) end, waiting)
actors.onEnter(SEVENTH, panel)

-- Red took the remaining starter. Each ally brings one fully evolved partner.
local venusaur = {3, 37, 345, 188, 202, 36}
local charizard = {6, 37, 53, 403, 337, 163}
local blastoise = {9, 37, 352, 58, 44, 401}
local partners = {{blastoise, charizard}, {venusaur, blastoise}, {charizard, venusaur}}
local squad = {
    {110, 35, 26, 124, 108, 351, 372}, -- Weezing
    {229, 38, 18, 53, 555, 44, 123},   -- Houndoom
    {24, 35, 22, 242, 305, 137, 44},   -- Arbok
}
local looks = require("data.rival_sprites")
local function hasBattler()
    for _, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 and mon.hp > 0 then return true end
    end
    return false
end

local function defend()
    if not waiting() then return end
    local blue, red = Patrol.GetNPC("silph-rival"), Patrol.GetNPC("silph-red")
    local guard = Patrol.GetNPC("silph-archer")
    local ariana, petrel = Patrol.GetNPC("silph-ariana"), Patrol.GetNPC("silph-petrel")
    local info = guard and guard:Inspect()
    if not blue or not red or not ariana or not petrel or not info then return end
    local name = state.rivalName or L("character.blue")
    if not hasBattler() then
        Q.say(L("silph_office.1_you_need_a_pok_mon", name))
        return
    end
    local restore = startRivalMusic("red")
    blue:Face(0)
    Q.say(L("silph_office.1_over_here_that_panel_leads", name))
    blue:Face(1)
    guard:Face(0)
    ariana:Face(0)
    petrel:Face(0)
    Q.say(L("silph_office.archer_giovanni_gave_us_one_order"))
    Q.say(L("silph_office.ariana_ill_take_the_one_in"))
    Q.say(L("silph_office.petrel_then_the_loud_ones_mine"))
    red:Face(3)
    Q.say(L("silph_office.red"))
    blue:Face(2)
    Q.say(L("silph_office.1_oh_i_get_it_three", name))
    local p = Q.player:position()
    if p.z == 5 then
        Q.player:walkTo(18, 5)
        Q.player:walkTo(18, 6)
    end
    Q.say(L("silph_office.1_take_the_middle_red_and", name))
    blue:Face(1)
    red:Face(1)
    while not partners[state.starterChoice1g] do
        state.starterChoice1g = Q.choose(L("silph_office.which_pok_mon_did_you_choose"),
            {L("silph_office.bulbasaur"), L("silph_office.charmander"), L("silph_office.squirtle")})
    end
    local pair = partners[state.starterChoice1g]
    local won = Trainer.fight(seventh:npc(info.object), L("silph_office.executives"), classes.executives, squad,
        {id = "silph-executives", ai = 7, moneyRate = 12, defeat = L("silph_office.all_three_of_us_defeated"),
         rivals = {pair[1], pair[2], names = {L("character.red"), name, L("silph_office.ariana"), L("silph_office.archer"), L("silph_office.petrel")}}})
    restore()
    if not won then return end
    state.beatSilphRival = true
    panel()
    local M = Patrol.Move
    Q.say(L("silph_office.archer_ariana_petrel_fall_back"))
    actors.leave(petrel, {M.right(2)}, "warp")
    actors.leave(guard, {M.right(3)}, "warp")
    actors.leave(ariana, {M.right(4)}, "warp")
    blue:Face(2)
    red:Face(3)
    Q.say(L("silph_office.1_heh_you_two_almost_kept", name))
    actors.leave(blue, {M.up(2), M.right(2)}, "warp")
    Q.say(L("silph_office.red_2"))
    actors.leave(red, {M.up(2), M.right(4)}, "warp")
    -- The allies can finish the battle after the player's last Pokemon faints.
    -- Keep their win, but never leave a party with no usable member on the field.
    if not hasBattler() and G.Whiteout() ~= 0 then Q.player:heal() end
end
actors.place {zone = SEVENTH, id = "silph-rival", x = 19, z = 6, dir = 1, sprite = looks.blue.sprite,
    when = waiting, talk = defend}
actors.place {zone = SEVENTH, id = "silph-red", x = 17, z = 6, dir = 1, sprite = looks.red.sprite,
    when = waiting, talk = defend}
actors.place {zone = SEVENTH, id = "silph-ariana", x = 17, z = 8, dir = 0, sprite = 0x3126,
    when = waiting, talk = defend}
actors.place {zone = SEVENTH, id = "silph-archer", x = 18, z = 8, dir = 0, sprite = 0x3127,
    when = waiting, talk = defend}
actors.place {zone = SEVENTH, id = "silph-petrel", x = 19, z = 8, dir = 0, sprite = 0x3128,
    when = waiting, talk = defend}
seventh:onStep(function(e)
    if waiting() and e.z == 5 and e.x >= 17 and e.x <= 19 then Q.run("silph-rival", defend) end
end)

actors.onTalk(seventh:npc(0), function()
    if waiting() then Q.say(L("silph_office.please_stop_those_three")) return end
    if state.gotLapras then Q.say(L("silph_office.lapras_loves_to_carry_people_across")) return end
    if Q.ask(L("silph_office.ive_kept_lapras_safe_here_will")) ~= 1 then return end
    local destination = G.GivePokemon(131, 25)
    if not destination then Q.say(L("silph_office.make_some_room_first_lapras_can")) return end
    state.gotLapras = true
    partnerReward(131, L("silph_office.lapras"), 25)
    Q.say(destination == "box" and L("silph_office.lapras_was_sent_to_your_pc") or L("silph_office.lapras_joined_your_team"))
end)

local function occupied() return not state.beatSilphBoss end
local function boss(actor)
    local info = actor:Inspect()
    if not info or not occupied() then return end
    Q.say(L("silph_office.giovanni_you_again_i_was_just"))
    Q.say(L("silph_office.giovanni_i_wont_let_you_ruin"))
    if not Trainer.fight(office:npc(info.object), L("silph_office.giovanni"), classes.giovanni, {{33,37,38,40,30,270,31}, {115,35,48,39,252,5,99}, {111,37,69,23,31,184,350}, {31,41,38,39,24,40,34}}) then return end
    state.beatSilphBoss = true
    Q.say(L("silph_office.giovanni_the_deal_is_off_all"))
    local M, p = Patrol.Move, Q.player:position()
    -- Both corridors can be visible. Send the east guard to the lift while
    -- the west guard walks back to the warp panel.
    local east = Patrol.GetNPC("silphTrainer29")
    local pos = east and east:Inspect()
    local routes = {}
    if pos and pos.z > 4 then
        routes[1] = {actor = east, optional = true, steps = {M.up(pos.z - 4), M.left(3)}}
    end
    Movement.parallel(routes, function()
        local guard = Patrol.GetNPC("silphTrainer30")
        local a = guard and guard:Inspect()
        if a and a.z > 6 then actors.leave(guard, {M.up(a.z - 6)}, "warp") end
    end)
    local path = p.x == 13 and {M.left(1), M.down(7)} or {M.down(7)}
    path[#path + 1] = M.left(p.x == 13 and 4 or 5)
    path[#path + 1] = M.up(12)
    path[#path + 1] = M.right(1)
    actors.leave(actor, path, "warp", function(boss)
        boss:Despawn()
        silph.liberate()
    end)
    Q.say(L("silph_office.the_building_is_quiet_again_the"))
end
actors.place {zone = OFFICE, id = "silph-boss", x = 13, z = 11, dir = 1, sprite = 12556,
    when = occupied, talk = boss}
office:onStep(function(e)
    if not occupied() or e.z ~= 14 or (e.x ~= 12 and e.x ~= 13) then return end
    local actor = Patrol.GetNPC("silph-boss")
    if actor then Q.run("silph-boss", function() boss(actor) end) end
end)

actors.onTalk(office:npc(0), function()
    if occupied() then Q.say(L("silph_office.please_help_us_giovanni_wants_our")) return end
    if state.gotMasterBall then Q.say(L("silph_office.thank_you_for_saving_everyone_at")) return end
    Q.say(L("silph_office.president_you_saved_our_company_id"))
    if not Q.player:receiveItem(1) then Q.say(L("silph_office.your_bag_is_full_come_back")) return end
    state.gotMasterBall = true
    Q.reward(1, L("silph_office.master_ball"), L("silph_office.silph_co"), items.keyItemJingle)
    Q.say(L("silph_office.president_the_master_ball_will_catch"))
end)

actors.place {zone = OFFICE, id = "silph-secretary", x = 14, z = 12, dir = 1, sprite = 53,
    talk = function()
        Q.say(occupied() and L("silph_office.the_president_wont_give_giovanni_the")
            or L("silph_office.you_rescued_everyone_at_silph_co"))
    end}
