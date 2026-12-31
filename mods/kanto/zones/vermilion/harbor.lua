local L = require("campaign.kanto_text")
local Q = require("mods.scenario-kit.quest")
local Shop = require("mods.shop-kit.shop")(Q)
local state, player = Q.data, Q.player
local actors, items = require("characters.actors"), require("data.items")

local moves = require("systems.field.field_moves")

actors.place {id = "gym-tree", zone = 545, x = 129, z = 286, sprite = moves.cutTreeSprite, dir = 1,
    when = function() return not state.clearedGymDoor end,
    talk = function(actor)
        if moves.cut(L("harbor.use_cut_on_this_tree"),
            L("harbor.a_small_tree_blocks_the_gym"))
            and actor:Despawn() then
            state.clearedGymDoor = true
            Q.say(L("harbor.the_path_to_the_gym_is"))
        end
    end}

local function gift(flag, id, label)
    if player:hasItem(id) then state[flag] = true return end
    if not player:receiveItem(id) then
        Q.say(L("harbor.make_some_room_in_your_bag"))
        return
    end
    state[flag] = true
    Q.say(L("harbor.you_received_the_1", label))
    Q.reward(id, label, L("harbor.key_items"), items.keyItemJingle)
end

actors.place {id = "fan-chair", zone = 548, x = 7, z = 9, sprite = 44, dir = 1,
    talk = function()
        if state.gotBicycle or player:hasItem(items.bicycle) then
            Q.say(L("harbor.how_does_the_new_bicycle_ride"))
            return
        end
        if state.gotBikeVoucher then
            Q.say(L("harbor.show_your_voucher_at_the_bike"))
            return
        end
        if not state.heardFanClubStory then
            if Q.ask(L("harbor.i_chair_the_fan_club_would")) ~= 1 then
                return Q.say(L("harbor.oh_come_back_when_you_want"))
            end
            Q.say(L("harbor.my_rapidash_is_so_graceful_so"))
            Q.say(L("harbor.and_when_it_runs_its_hooves"))
            state.heardFanClubStory = true
        end
        Q.say(L("harbor.my_fearow_can_fly_me_anywhere"))
        gift("gotBikeVoucher", items.bikeVoucher, L("harbor.bike_voucher"))
    end}

local function shop()
    if state.gotBicycle or player:hasItem(items.bicycle) then
        Q.say(L("harbor.keep_your_tires_pumped_up_for"))
    elseif not player:hasItem(items.bikeVoucher) then
        if Q.ask(L("harbor.this_bicycle_costs_1_000_000")) == 1 then
            Q.say(L("harbor.sorry_you_cant_afford_it_we"))
        else
            Q.say(L("harbor.come_back_again_sometime"))
        end
    elseif Q.ask(L("harbor.trade_your_bike_voucher_for_this")) == 1 then
        local ok, why = Shop.buy({item=items.bicycle, price=1}, Shop.items(items.bikeVoucher))
        if not ok then
            if why == "inventory" then Q.say(L("harbor.heres_your_voucher_back_make_room")) end
            return
        end
        state.gotBicycle = true
        Q.say(L("harbor.you_traded_the_bike_voucher_for"))
        Q.reward(items.bicycle, L("harbor.bicycle"), L("harbor.key_items"), items.keyItemJingle)
    end
end
local cycles = Q.map(465)
actors.onTalk(cycles:npc(0), shop)
cycles:onInteract(11, 5, shop)

actors.place {id = "harbor-angler", zone = 546, x = 9, z = 6, sprite = 12574, dir = 1,
    talk = function()
        if state.gotOldRod then
            Q.say(L("harbor.the_best_part_of_fishing_watching"))
        elseif Q.ask(L("harbor.want_my_first_fishing_rod_i")) == 1 then
            gift("gotOldRod", items.oldRod, L("harbor.old_rod"))
        end
    end}

require("zones.vermilion.harbor_residents")
