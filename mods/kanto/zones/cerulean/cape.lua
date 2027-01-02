local L = require("campaign.kanto_text")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Trainer = require("systems.trainers.trainer")
local rocket = require("characters.rocket")
local classes = require("data.classes")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, player, M = Q.data, Q.player, Patrol.Move
local actors, items = require("characters.actors"), require("data.items")
local bridge, cape, cottage = Q.map(468), Q.map(469), Q.map(470)

-- The channel narrows to one water tile just before Route 24.
-- The sixth trainer is off the bridge. Bill's return retires the recruiter.
actors.onEnter(458, function()
    local cleared = state.beatCeruleanRival and (state.gotNugget or state.billStage == "returned")
    for i = 1, 5 do cleared = cleared and state["beatRoute24Trainer" .. i] end
    return World.block(171, 64, not cleared)
end)

local function watches(e, x, z, dir, range)
    if dir == 0 then return e.x == x and e.z < z and e.z >= z - range end
    if dir == 1 then return e.x == x and e.z > z and e.z <= z + range end
    if dir == 2 then return e.z == z and e.x < x and e.x >= x - range end
    return e.z == z and e.x > x and e.x <= x + range
end

local function trainer(route, index, x, z, dir, range, sprite, class, name, party, before, after)
    local zone = route == 24 and 468 or 469
    Trainer.place {zone = zone, id = "beatRoute" .. route .. "Trainer" .. index,
        x = x, z = z, dir = dir, sight = range, sprite = sprite,
        name = name, class = class, party = party,
        before = before, after = after}
end

-- The bridge has three walkable columns, from x = 167 to 169.
trainer(24, 1, 169, 54, 2, 2, 0x3129, classes.bugCatcher, L("cape.bug_catcher"), {{10,10,19,33,81}, {13,10,19,40,81}, {11,10,61,106}, {14,10,61,106}},
    L("cape.welcome_to_nugget_bridge_im_the"), L("cape.four_more_to_go_try_to"))
trainer(24, 2, 167, 51, 3, 2, 15, 3, L("cape.ali"), {{16,12,51,33,28,16}, {43,12,34,71,230}, {69,12,34,22,74,35}},
    L("cape.im_number_two_lets_see_how"), L("cape.you_got_past_my_pidgey_in"))
trainer(24, 3, 169, 48, 2, 2, 0x312B, classes.youngster, L("cape.timmy"), {{27,14,8,10,111,28}, {23,14,22,35,43,40,44}},
    L("cape.third_in_line_my_partners_love"), L("cape.i_should_have_asked_for_the"))
trainer(24, 4, 167, 45, 3, 2, 15, 3, L("cape.reli"), {{32,16,38,43,64,116,24}, {29,16,38,45,10,39,24}},
    L("cape.im_fourth_my_team_trains_with"), L("cape.only_one_trainer_stands_between_you"))
trainer(24, 5, 169, 42, 2, 2, 30, 50, L("cape.ethan"), {{56,18,72,43,67,2,154}},
    L("cape.last_match_my_mankey_has_been"), L("cape.you_beat_all_five_of_us"))
trainer(24, 6, 162, 44, 0, 4, 30, 50, L("cape.shane"), {{19,14,50,33,39,98,158}, {23,14,22,35,43,40,44}},
    L("cape.i_came_here_to_train_where"), L("cape.someday_ill_be_up_there_on"))

local function recruit(actor, onBridge)
    if state.beatBridgeRocket then
        Q.say(L("cape.team_rocket_could_use_a_trainer"))
        return
    end
    local info = actor:Inspect()
    if not info then return end
    if not state.gotNugget then
        Q.say(L("cape.you_made_it_across_heres_the"))
        if not player:receiveItem(items.nugget) then
            Q.say(L("cape.your_bag_is_full_make_room"))
            if onBridge then player:walkTo(player:position().x, 39) end
            return
        end
        state.gotNugget = true
        Q.reward(items.nugget, L("cape.nugget"), L("cape.nugget_bridge"))
    end
    Q.say(L("cape.how_about_a_job_with_team"))
    if Trainer.fight(bridge:npc(info.object), L("cape.grunt"), rocket.male[2], {{23,15,22,35,43,40,44}, {41,15,39,141,310,48}}, {id = "bridge-rocket"}) then
        state.beatBridgeRocket = true
        Q.say(L("cape.you_could_run_your_own_crew"))
    end
end

-- The recruiter keeps his civilian disguise on the bridge.
actors.place {id = "bridge-rocket", zone = 468, sprite = 61, x = 169, z = 38, dir = 2,
    when = function() return state.billStage ~= "returned" end, talk = recruit}
bridge:onStep(function(e)
    if state.gotNugget or not watches(e, 169, 38, 2, 2) then return end
    local actor = Patrol.GetNPC("bridge-rocket")
    if actor then Q.run("bridge-prize", function() recruit(actor, true) end) end
end)

-- The routes meet at x = 192. Sight lines stop at the bushes.
trainer(25, 1, 199, 25, 1, 2, 11, 2, L("cape.joey"), {{19,15,50,33,39,98,158}, {21,15,51,64,45,43,31}},
    L("cape.my_dad_took_me_up_mt"), L("cape.i_still_need_to_practice_with"))
trainer(25, 2, 203, 27, 0, 2, 0x312B, classes.youngster, L("cape.dan"), {{79,17,12,33,45,55,93}},
    L("cape.my_slowpoke_takes_a_while_to"), L("cape.i_think_its_only_just_noticed"))
trainer(25, 3, 209, 27, 1, 3, 30, 50, L("cape.flint"), {{19,14,50,33,39,98,158}, {23,14,22,35,43,40,44}},
    L("cape.this_stretch_of_the_cape_is"), L("cape.theres_a_shortcut_through_the_bushes"))
trainer(25, 4, 203, 31, 3, 3, 15, 3, L("cape.kelsey"), {{32,15,38,43,64,116,24}, {29,15,38,45,10,39,24}},
    L("cape.my_two_nidoran_do_everything_together"), L("cape.even_their_naps_start_at_the"))
trainer(25, 5, 217, 27, 2, 4, 11, 2, L("cape.chad"), {{23,14,22,35,43,40,44}, {27,14,8,10,111,28}},
    L("cape.i_had_a_feeling_someone_would"), L("cape.i_didnt_see_that_loss_coming"))
trainer(25, 6, 223, 28, 1, 3, 15, 3, L("cape.haley"), {{43,13,34,71,230}, {16,13,51,33,28,16,98}, {43,13,34,71,230}},
    L("cape.have_you_met_bill_he_knows"), L("cape.his_cottage_is_just_up_ahead"))
trainer(25, 7, 192, 27, 3, 3, 64, 74, L("cape.franklin"), {{66,15,62,67,43,116,2}, {74,15,69,33,111,300,88}},
    L("cape.a_long_hike_calls_for_a"), L("cape.im_taking_a_breather_here"))
trainer(25, 8, 208, 32, 0, 3, 64, 74, L("cape.nob"), {{74,13,69,33,111,300,88}, {74,13,69,33,111,300,88}, {66,13,62,67,43,116,2}, {74,13,69,33,111,300,88}},
    L("cape.guess_how_many_geodude_i_brought"), L("cape.three_the_fourth_rock_was_just"))
trainer(25, 9, 198, 30, 3, 2, 64, 74, L("cape.wayne"), {{95,17,69,33,103,20,88}},
    L("cape.my_onix_can_find_its_way"), L("cape.good_thing_it_knows_the_way"))

local groundItem = require("systems.field.pickup")
local function machine(zone, flag, x, z, item, number, move)
    groundItem(zone, flag, x, z, item, number, {
        full = L("cape.theres_no_room_in_your_bag"),
        found = function() Q.reward(item, number, move, items.keyItemJingle) end,
    })
end
machine(468, "gotTM45", 168, 27, items.tm45, L("cape.tm45"), L("cape.thunder_wave"))
machine(469, "gotTM19", 207, 25, items.tm19, L("cape.tm19"), L("cape.seismic_toss"))
cape:onInteract(229, 27, function() Q.say(L("cape.sea_cottage_bills_pok_mon_research")) end)

-- Bill enters the right pod. The left one opens behind the PC desk.
local function askForHelp(actor)
    Q.say(L("cape.bill_wait_im_bill_a_test"))
    if Q.ask(L("cape.will_you_help_me_get_out")) ~= 1 then
        Q.say(L("cape.bill_please_i_cant_even_reach"))
    end
    Q.say(L("cape.bill_ill_get_into_the_right"))
    local pos = player:position()
    if not pos then return end
    local steps = {M.up(2)}
    if pos.x == 12 and pos.z == 7 then steps = {M.right(1), M.up(2), M.left(1)} end
    if not Q.walk(actor, steps) then
        Q.say(L("cape.bill_give_me_some_room_to"))
        return
    end
    actor:Face(0)
    if actor:Despawn() then
        G.PlaySound(1366)
        state.billStage = "machine"
    end
end

local function ticket()
    if state.billStage == "returned" then
        Q.say(L("cape.bill_ive_left_my_collection_open"))
        return
    end
    if not state.gotSSTicket then
        Q.say(L("cape.bill_two_arms_two_legs_im"))
        if not player:receiveItem(items.ssTicket) then
            Q.say(L("cape.bill_make_a_little_space_in"))
            return
        end
        state.gotSSTicket = true
        Q.reward(items.ssTicket, L("cape.s_s_ticket"), L("cape.key_items"), items.keyItemJingle)
    end
    Q.say(L("cape.bill_the_s_s_anne_is"))
end

local function placeBill(x, z, transformed)
    local bill = Patrol.GetNPC("bill")
    if not bill then
        bill = Patrol.SpawnNPC {id = "bill", zone = 470, sprite = transformed and 4132 or 12552,
            x = x, z = z, dir = 1}
    end
    if not bill then return nil end
    local info = bill:Inspect()
    if not info then return nil end
    actors.onTalk(cottage:npc(info.object), function()
        if transformed then askForHelp(bill) else ticket() end
    end, function() return bill:IsValid() end, bill)
    return bill
end

actors.onEnter(470, function()
    if state.billStage == "machine" then return end
    local x = state.billStage == "human" and 9 or 12
    return placeBill(x, 8, not state.billStage) ~= nil
end)
cape:onEnter(function()
    if state.gotSSTicket then state.billStage = "returned"
    elseif state.billStage == "machine" then state.billStage = nil end
end)

local function collection()
    local labels = {L("cape.eevee"), L("cape.flareon"), L("cape.jolteon"), L("cape.vaporeon"), L("cape.exit")}
    local notes = {
        L("cape.eevee_can_evolve_in_several_different"),
        L("cape.flareon_stores_heat_in_its_thick"),
        L("cape.jolteons_fur_stands_on_end_when"),
        L("cape.vaporeons_fins_help_it_swim_in"),
    }
    while true do
        local index = Q.choose(L("cape.bills_collection"), labels)
        if not notes[index] then return end
        Q.dexPage(({133, 136, 135, 134})[index])
        Q.say(notes[index])
    end
end

-- Follow the actual transfer pipe between the two pods. Light the exit
-- as Bill reappears, then return to the player at the keyboard.
local kit = require("mods.cutscene-kit.cutscene")
local lighting = require("systems.field.field_lighting")
local function separate()
    local bill
    lighting.shot(12, 6, 24, function(camera, light)
        G.PlaySound(1372)
        kit.animate(154, function(t)
            if t==31 then G.PlaySound(1709) end
            if t==48 and camera then camera.pan(5, 6, 48) end
            if t==96 then G.PlaySound(1721) end
            if t==114 then
                bill = placeBill(5, 6, false)
                if bill then G.PlaySound(1365) end
            end
            if t==130 and camera then camera.pan(6, 8, 24) end
            if t%2==0 then
                local power = math.min(1,t/45,(154-t)/40)
                local color = t>=108 and t<118 and 0xd8ffff or 0x0b163e
                light(color,math.floor(90-56*power),math.floor(175*power))
            end
        end)
    end)
    return bill
end

cottage:onInteract(6, 7, function()
    if state.billStage == "returned" then collection() return end
    if state.billStage == "human" then
        if state.gotSSTicket then Q.say(L("cape.separation_complete_bill_has_signed_off"))
        else Q.say(L("cape.separation_complete_bill_is_waiting_to")) end
        return
    end
    if state.billStage ~= "machine" then
        Q.say(L("cape.cell_separator_waiting_for_a_subject"))
        return
    end
    Q.say(L("cape.cell_separator_started_transferring_bil"))
    local bill = separate()
    if not bill then
        Q.say(L("cape.the_left_pod_is_blocked_try"))
        return
    end
    state.billStage = "human"
    Q.walk(bill, {M.right(3), M.down(2), M.right(1)})
    bill:Face(2)
end, function() return G.GetPlayerFacing() == 0 end)
