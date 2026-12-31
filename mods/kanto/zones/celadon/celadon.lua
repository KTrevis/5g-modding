local L = require("campaign.kanto_text")
local partnerReward = require("systems.services.partner_reward")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Shop = require("mods.shop-kit.shop")(Q)
local state, player = Q.data, Q.player
local actors, items = require("characters.actors"), require("data.items")

local function gift(key, id, label, subtitle)
    if not player:hasItem(id) and not player:receiveItem(id) then
        Q.say(L("celadon.make_some_room_in_your_bag"))
        return
    end
    state[key] = true
    Q.say(L("celadon.you_received_1", label))
    Q.reward(id, label, subtitle, items.keyItemJingle)
end

actors.onTalk(Q.map(597):npc(0), function()
    if state.gotCoinCase then
        Q.say(L("celadon.i_still_come_here_for_the"))
    elseif Q.ask(L("celadon.i_traded_the_slot_machines_for")) == 1 then
        gift("gotCoinCase", items.coinCase, L("celadon.coin_case"), L("celadon.key_items"))
    end
end)

actors.place {zone = 591, id = "celadon-eevee", x = 5, z = 6, dir = 1, sprite = 110,
    when = function() return not state.gotEevee end,
    talk = function(actor)
        if Q.ask(L("celadon.a_note_is_tied_to_the")) ~= 1 then return end
        local destination = G.GivePokemon(133, 25)
        if not destination then
            Q.say(L("celadon.make_room_in_your_party_or"))
            return
        end
        state.gotEevee = true
        actor:Despawn()
        partnerReward(133, L("celadon.eevee"), 25)
        Q.say(destination == "box" and L("celadon.eevee_was_sent_to_your_pc") or L("celadon.eevee_joined_your_team"))
    end}

actors.place {zone = 580, id = "celadon-counter", x = 9, z = 8, dir = 1, sprite = 24,
    talk = function()
        if state.gotTM18 then
            Q.say(L("celadon.counter_only_works_if_a_physical"))
        elseif Q.ask(L("celadon.my_little_brother_always_attacks_first")) == 1 then
            gift("gotTM18", items.tm18, L("celadon.tm18"), L("celadon.counter"))
        end
    end}

local roof = Q.map(577)
local drinks = {
    {item = 30, label = L("celadon.fresh_water"), price = 200, tm = items.tm13, number = L("celadon.tm13"), move = L("celadon.ice_beam")},
    {item = 31, label = L("celadon.soda_pop"), price = 300, tm = items.tm48, number = L("celadon.tm48"), move = L("celadon.rock_slide")},
    {item = 32, label = L("celadon.lemonade"), price = 350, tm = items.tm49, number = L("celadon.tm49"), move = L("celadon.tri_attack")},
}
for i, drink in ipairs(drinks) do
    local buy = Shop.counter {
        prompt = L("celadon.1_costs_2_buy_one", drink.label, drink.price), offers = {drink},
        success = L("celadon.you_took_the_1_from_the", drink.label),
        funds = L("celadon.you_dont_have_enough_money"), failed = L("celadon.the_machine_returned_your_money"),
    }
    local left = 9 + (i - 1) * 2
    roof:onInteract(left, 5, buy)
    roof:onInteract(left + 1, 5, buy)
end

actors.place {zone = 577, id = "celadon-thirsty", x = 10, z = 8, dir = 1, sprite = 9,
    talk = function()
        local pending = false
        for _, drink in ipairs(drinks) do
            local key = "got" .. drink.number
            if not state[key] then
                pending = true
                if player:hasItem(drink.item) and Q.ask(L("celadon.trade_your_1_for_2", drink.label, drink.number)) == 1 then
                    local ok, why = Shop.buy({item = drink.tm, price = 1}, Shop.items(drink.item))
                    if not ok then
                        if why == "inventory" then Q.say(L("celadon.heres_your_drink_back_make_room")) end
                        return
                    end
                    state[key] = true
                    Q.say(L("celadon.thanks_heres_1_it_teaches_2", drink.number, drink.move))
                    Q.reward(drink.tm, drink.number, drink.move, items.keyItemJingle)
                    return
                end
            end
        end
        Q.say(pending and L("celadon.i_trade_tms_for_drinks_from")
            or L("celadon.ive_tried_all_three_lemonade_wins"))
    end}

require("zones.celadon.celadon_residents")
