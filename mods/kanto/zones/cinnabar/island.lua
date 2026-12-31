local L = require("campaign.kanto_text")
local tradeGift = require("systems.services.trade_gift")
local Patrol = require("mods.actors.patrol")
local lighting = require("systems.field.field_lighting")
local kit = require("mods.cutscene-kit.cutscene")
local scene = require("mods.scenario-kit.scene")
local partnerReward = require("systems.services.partner_reward")
local Trainer = require("systems.trainers.trainer")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Shop = require("mods.shop-kit.shop")(Q)
local state, player = Q.data, Q.player
local actors, items = require("characters.actors"), require("data.items")

local function resident(zone, id, sprite, x, z, talk, dir)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir or 1, talk = talk}
end

resident(726, "island-local", 31, 45, 396, function()
    Q.say(L("island.the_old_mansion_lost_its_roof"))
end, 3)
resident(726, "island-guide", 73, 42, 406, function()
    Q.say(L("island.see_that_orange_roof_we_brought"))
end, 0)
resident(728, "island-clerk", 77, 7, 6, Shop.counter {
    prompt = L("island.stock_up_before_you_sail"),
    offers = {
        {item = 2, label = L("island.ultra_ball"), price = 1200},
        {item = 25, label = L("island.hyper_potion"), price = 1200},
        {item = 28, label = L("island.revive"), price = 1500},
        {item = 78, label = L("island.escape_rope"), price = 550},
        {item = 3, label = L("island.great_ball"), price = 600},
        {item = 27, label = L("island.full_heal"), price = 600},
        {item = 77, label = L("island.max_repel"), price = 700},
    },
    success = L("island.keep_it_dry_out_there"),
    funds = L("island.you_need_a_little_more_money"),
    failed = L("island.your_bag_is_full_heres_your"),
})
resident(729, "lab-guide", 74, 9, 6, function()
    Q.say(L("island.looking_for_a_trade_take_the"))
end)

local fossils = {
    {items.domeFossil, L("island.dome_fossil"), 140, L("island.kabuto"), 4237},
    {items.helixFossil, L("island.helix_fossil"), 138, L("island.omanyte"), 4235},
    {items.oldAmber, L("island.old_amber"), 142, L("island.aerodactyl"), 4239},
}
Q.map(726):onEnter(function()
    if state.islandFossil then state.islandReady = true end
end)

local function openTank(scientist, fossil)
    local pos, facing = player:position(), scientist:Inspect()
    local origin, z = 3.1, 5.05
    local x, restored = origin, nil
    local function reset()
        if restored then restored:Despawn() restored = nil end
        if G.Zone() == 732 and x ~= origin then G.MoveProp(x, z, origin, z) end
    end
    scene.onEnd(reset)
    scientist:Face(2)
    lighting.shot(3, 5, 24, function(camera, _, glow)
        G.PlaySound(1372) -- PC login
        kit.wait(26)
        -- Move the tank around its fractional pivot without moving its collision.
        local shake = {-0.04, 0.04, 0, -0.07, 0.07, -0.05, 0.05, 0}
        kit.animate(48, function(t)
            if t <= 24 and t%3 == 1 then
                local target = origin + shake[(t+2)//3]
                if G.MoveProp(x, z, target, z) then x = target end
            end
            -- Let the native tank flare, then follow the specimen out.
            local pulse = math.min(1, t/24, (48-t)/18)
            glow(0xbafff9, 6, 12+math.floor(pulse*12), math.floor(215*pulse), -22, -24)
            if t == 30 then
                restored = Patrol.SpawnNPC {id = "lab-specimen", zone = 732, sprite = fossil[5], x = 3, z = 6, dir = 1}
            end
        end)
        if restored then
            if camera then camera.pan(3, 7, 20) end
            Q.walk(restored, {Patrol.Move.down(1)}, 60)
            restored:Face(3)
        end
        G.PlayCry(fossil[3])
        kit.wait(42)
        if camera and pos and camera.pan(pos.x, pos.z, 18) then kit.wait(20) end
    end)
    if facing then scientist:Face(facing.dir) end
    reset()
end

resident(732, "lab-restore", 12576, 5, 6, function(scientist)
    if state.islandFossil then
        if not state.islandReady then return Q.say(L("island.still_growing_take_a_walk_outside")) end
        local fossil = fossils[state.islandFossil]
        local destination = G.GivePokemon(fossil[3], 5)
        if not destination then return Q.say(L("island.make_room_in_your_party_or")) end
        -- Commit before any dialogue or animation can yield.
        state.islandFossil, state.islandReady = nil, nil
        Q.say(L("island.look_at_the_tank_somethings_moving"))
        openTank(scientist, fossil)
        partnerReward(fossil[3], fossil[4], 5)
        Q.say(destination == "box" and L("island.restored_box", fossil[2], fossil[4])
            or L("island.restored_party", fossil[2], fossil[4]))
        return
    end
    local labels, choices = {}, {}
    for i, fossil in ipairs(fossils) do
        if player:hasItem(fossil[1]) then
            labels[#labels + 1], choices[#choices + 1] = fossil[2], i
        end
    end
    if #choices == 0 then return Q.say(L("island.bring_me_a_fossil_or_a")) end
    local i = #choices == 1 and choices[1] or choices[Q.choose(L("island.which_sample_shall_we_study"), labels)]
    if not i then return end
    local fossil = fossils[i]
    if Q.ask(L("island.restore_1_from_your_2", fossil[4], fossil[2])) ~= 1 then return end
    if not player:handOverItem(fossil[1]) then return Q.say(L("island.i_cant_find_the_sample")) end
    state.islandFossil, state.islandReady = i, nil
    G.PlaySound(1371) -- PC on
    Q.say(L("island.the_cells_are_dividing_step_outside"))
end, 2)

resident(731, "lab-metronome", 12576, 6, 6, function()
    if state.islandTM35 then return Q.say(L("island.one_wag_of_a_finger_and")) end
    if not player:receiveItem(items.tm35) then return Q.say(L("island.clear_a_space_for_my_tm")) end
    state.islandTM35 = true
    Q.say(L("island.i_tried_to_demonstrate_a_little"))
    Q.reward(items.tm35, L("island.tm35"), L("island.metronome"), items.keyItemJingle)
end, 3)

local function trade(zone, key, sprite, x, z, wanted, request, species, offer, trainer, id, nickname, dir)
    resident(zone, key, sprite, x, z, function()
        if state[key] then return Q.say(L("island.hows_1_my_2_feels_right", nickname, request)) end
        if Q.ask(L("island.trade_your_1_for_my_2", request, offer, nickname)) ~= 1 then return end
        local mon, why = Q.choosePokemon(L("island.choose_a_1", request), function(member)
            if member.isEgg == 0 then return L("island.1_lv_2", (member:Name() or L("island.pok_mon")), member.level) end
        end)
        if why == "empty" then return Q.say(L("island.bring_a_pok_mon_with_you")) end
        if not mon then return end
        if mon.species ~= wanted then return Q.say(L("island.i_need_a_1_for_my", request)) end
        if not mon:Trade {wanted = wanted, species = species, trainer = trainer, trainerId = id,
                female = sprite == 74, nickname = nickname} then
            return Q.say(L("island.the_trade_failed_check_for_held"))
        end
        state[key] = true
        tradeGift(why, species)
        Q.say(L("island.trade_complete_you_received_1_a", nickname, offer))
    end, dir)
end
trade(730, "islandDoris", 73, 4, 6, 26, L("island.raichu"), 101, L("island.electrode"), L("island.roy"), 50730, L("island.doris"), 3)
trade(730, "islandCrinkles", 74, 10, 7, 48, L("island.venonat"), 114, L("island.tangela"), L("island.ada"), 50731, L("island.crinkles"), 2)
trade(732, "islandSailor", 74, 11, 7, 77, L("island.ponyta"), 86, L("island.seel"), L("island.may"), 50732, L("island.sailor"), 2)

-- Route 21 starts at (32,288). Fishermen talk on shore. Swimmers also
-- challenge passing surfers in the direction of their initial pose.
local function trainer(i, name, x, z, dir, range, party, before, after)
    x, z = x + 32, z + 288
    Trainer.place {zone = 725, id = "beatRoute21Trainer" .. i,
        x = x, z = z, dir = dir, sight = range, sprite = range == 0 and 63 or 40,
        name = name, class = range == 0 and 29 or 84, party = party,
        before = before, after = after}
end

trainer(1,L("island.reed"),8,24,2,0,{{119,28,33,346,48,30,175}, {118,28,33,346,48,30,175}, {119,28,33,346,48,30,175}, {119,28,33,346,48,30,175}},
    L("island.count_the_horns_sticking_out_of"), L("island.four_horns_three_of_them_poked"))
trainer(2,L("island.cal"),11,27,1,0,{{129,27,33,150,33}, {129,27,33,150,33}, {129,27,33,150,33}, {129,27,33,150,33}, {129,27,33,150,33}, {129,27,33,150,33}},
    L("island.six_bites_on_one_line_what"), L("island.i_should_try_a_different_bait"))
trainer(3,L("island.bram"),16,31,0,4,{{117,33,38,108,43,55,239}, {73,33,29,132,51,61,35}},
    L("island.the_current_turned_me_around_race"), L("island.which_way_is_north_again"))
trainer(4,L("island.gus"),18,30,3,4,{{72,31,29,51,48,35}, {72,31,29,51,48,35}, {73,31,29,61,51,35}},
    L("island.left_my_bike_ashore_my_team"), L("island.try_tying_a_sidecar_to_a"))
trainer(5,L("island.lou"),22,63,1,4,{{121,37,35,229,105,129,109}},
    L("island.i_follow_the_red_light_on"), L("island.it_shines_even_on_the_seabed"))
trainer(6,L("island.dell"),11,71,3,4,{{120,33,35,293,129,61,107}, {8,33,67,55,44,229,182}},
    L("island.ive_been_practising_my_turns_watch"), L("island.my_wartortle_spins_faster_with_its"))
trainer(7,L("island.kit"),21,71,2,3,{{61,32,11,95,55,3,240}, {72,32,29,132,51,61,35}, {117,32,38,108,43,55,239}},
    L("island.can_you_hear_that_whistle_underwater"), L("island.thats_how_i_call_my_team"))
trainer(8,L("island.nico"),18,56,2,0,{{90,31,75,333,48,62,182}, {91,31,75,110,48,62,182}},
    L("island.i_thought_id_hooked_a_treasure"), L("island.it_snapped_shut_on_my_thumb"))
trainer(9,L("island.hal"),24,57,3,0,{{119,33,33,48,30,175,31}, {118,33,33,48,30,175,31}},
    L("island.look_at_the_ripples_something_big"), L("island.oh_that_was_your_wake"))

resident(728, "island-battler", 26, 4, 8, function()
    Q.say(L("island.i_came_here_looking_for_x"))
end, 3)
resident(728, "island-supplies", 73, 11, 10, function()
    Q.say(L("island.always_pack_a_few_extra_supplies"))
end, 0)
resident(730, "lab-collector", 12576, 7, 9, function()
    Q.say(L("island.i_found_a_strange_fossil_at"))
end, 0)
resident(731, "lab-evolution", 74, 10, 7, function()
    Q.say(L("island.we_gave_three_eevee_different_stones"))
end, 2)
