local Q = require("mods.scenario-kit.quest")
local Shop = require("mods.shop-kit.shop")(Q)
local state, player = Q.data, Q.player
local actors, items = require("actors"), require("items")

local moves = require("field_moves")

actors.place {id = "gym-tree", zone = 545, x = 129, z = 286, sprite = moves.cutTreeSprite, dir = 1,
    when = function() return not state.clearedGymDoor end,
    talk = function(actor)
        if moves.cut("Use Cut on this tree?",
            "A small tree blocks the Gym. The captain at the port can teach you about Cut.")
            and actor:Despawn() then
            state.clearedGymDoor = true
            Q.say("The path to the Gym is clear!")
        end
    end}

local function gift(flag, id, label)
    if player:hasItem(id) then state[flag] = true return end
    if not player:receiveItem(id) then
        Q.say("Make some room in your Bag and come back.")
        return
    end
    state[flag] = true
    Q.say("You received the " .. label .. "!")
    Q.reward(id, label, "Key Items", items.keyItemJingle)
end

actors.place {id = "fan-chair", zone = 548, x = 7, z = 9, sprite = 44, dir = 1,
    talk = function()
        if state.gotBicycle or player:hasItem(items.bicycle) then
            Q.say("How does the new Bicycle ride? Ring the bell when you pass our club!")
            return
        end
        if state.gotBikeVoucher then
            Q.say("Show your voucher at the Bike Shop in Cerulean City.")
            return
        end
        if not state.heardFanClubStory then
            if Q.ask("I chair the Fan Club! Would you like to hear about my favorite Pokémon?") ~= 1 then
                return Q.say("Oh. Come back when you want to hear my story!")
            end
            Q.say("My Rapidash is so graceful, so clever, so warm! Its mane lights up the whole stable.")
            Q.say("And when it runs, its hooves barely touch the ground! Oh dear, look at the time!")
            state.heardFanClubStory = true
        end
        Q.say("My Fearow can Fly me anywhere. Take this voucher to the Bike Shop in Cerulean City!")
        gift("gotBikeVoucher", items.bikeVoucher, "Bike Voucher")
    end}

local function shop()
    if state.gotBicycle or player:hasItem(items.bicycle) then
        Q.say("Keep your tires pumped up for the ride back to Vermilion!")
    elseif not player:hasItem(items.bikeVoucher) then
        if Q.ask("This Bicycle costs 1,000,000. Would you like it?") == 1 then
            Q.say("Sorry! You can't afford it. We also accept Bike Vouchers from the Vermilion Fan Club.")
        else
            Q.say("Come back again sometime!")
        end
    elseif Q.ask("Trade your Bike Voucher for this Bicycle?") == 1 then
        local ok, why = Shop.buy({item=items.bicycle, price=1}, Shop.items(items.bikeVoucher))
        if not ok then
            if why == "inventory" then Q.say("Here's your voucher back. Make room in your Bag first.") end
            return
        end
        state.gotBicycle = true
        Q.say("You traded the Bike Voucher for a Bicycle!")
        Q.reward(items.bicycle, "Bicycle", "Key Items", items.keyItemJingle)
    end
end
local cycles = Q.map(465)
actors.onTalk(cycles:npc(0), shop)
cycles:onInteract(11, 5, shop)

actors.place {id = "harbor-angler", zone = 546, x = 9, z = 6, sprite = 12574, dir = 1,
    talk = function()
        if state.gotOldRod then
            Q.say("The best part of fishing? Watching the sun come up over the harbor.")
        elseif Q.ask("Want my first fishing rod? I learned to cast right here in Vermilion.") == 1 then
            gift("gotOldRod", items.oldRod, "Old Rod")
        end
    end}

require("harbor_residents")
