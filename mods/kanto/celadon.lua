local partnerReward = require("partner_reward")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Shop = require("mods.shop-kit.shop")(Q)
local state, player = Q.data, Q.player
local actors, items = require("actors"), require("items")

local function gift(key, id, label, subtitle)
    if not player:hasItem(id) and not player:receiveItem(id) then
        Q.say("Make some room in your Bag and come back.")
        return
    end
    state[key] = true
    Q.say("You received " .. label .. "!")
    Q.reward(id, label, subtitle, items.keyItemJingle)
end

actors.onTalk(Q.map(597):npc(0), function()
    if state.gotCoinCase then
        Q.say("I still come here for the noodles. Best lunch in Celadon!")
    elseif Q.ask("I traded the slot machines for a quiet lunch. Want my Coin Case?") == 1 then
        gift("gotCoinCase", items.coinCase, "Coin Case", "Key Items")
    end
end)

actors.place {zone = 591, id = "celadon-eevee", x = 5, z = 6, dir = 1, sprite = 110,
    when = function() return not state.gotEevee end,
    talk = function(actor)
        if Q.ask("A note is tied to the Poké Ball. Will you give Eevee a home?") ~= 1 then return end
        local destination = G.GivePokemon(133, 25)
        if not destination then
            Q.say("Make room in your party or your PC, then come back for Eevee.")
            return
        end
        state.gotEevee = true
        actor:Despawn()
        partnerReward(133, "Eevee", 25)
        Q.say(destination == "box" and "Eevee was sent to your PC!" or "Eevee joined your team!")
    end}

actors.place {zone = 580, id = "celadon-counter", x = 9, z = 8, dir = 1, sprite = 24,
    talk = function()
        if state.gotTM18 then
            Q.say("Counter only works if a physical move hits you first.")
        elseif Q.ask("My little brother always attacks first. Want the TM that made him rethink that?") == 1 then
            gift("gotTM18", items.tm18, "TM18", "Counter")
        end
    end}

local roof = Q.map(577)
local drinks = {
    {item = 30, label = "Fresh Water", price = 200, tm = items.tm13, number = "TM13", move = "Ice Beam"},
    {item = 31, label = "Soda Pop", price = 300, tm = items.tm48, number = "TM48", move = "Rock Slide"},
    {item = 32, label = "Lemonade", price = 350, tm = items.tm49, number = "TM49", move = "Tri Attack"},
}
for i, drink in ipairs(drinks) do
    local buy = Shop.counter {
        prompt = drink.label .. " costs " .. drink.price .. ". Buy one?", offers = {drink},
        success = "You took the " .. drink.label .. " from the tray.",
        funds = "You don't have enough money.", failed = "The machine returned your money.",
    }
    local left = 9 + (i - 1) * 2
    roof:onInteract(left, 5, buy)
    roof:onInteract(left + 1, 5, buy)
end

actors.place {zone = 577, id = "celadon-thirsty", x = 10, z = 8, dir = 1, sprite = 15,
    talk = function()
        local pending = false
        for _, drink in ipairs(drinks) do
            local key = "got" .. drink.number
            if not state[key] then
                pending = true
                if player:hasItem(drink.item) and Q.ask("Trade your " .. drink.label .. " for " .. drink.number .. "?") == 1 then
                    local ok, why = Shop.buy({item = drink.tm, price = 1}, Shop.items(drink.item))
                    if not ok then
                        if why == "inventory" then Q.say("Here's your drink back. Make room for the TM first.") end
                        return
                    end
                    state[key] = true
                    Q.say("Thanks! Here's " .. drink.number .. ". It teaches " .. drink.move .. "!")
                    Q.reward(drink.tm, drink.number, drink.move, items.keyItemJingle)
                    return
                end
            end
        end
        Q.say(pending and "I trade TMs for drinks from those three machines. One per flavor!"
            or "I've tried all three! Lemonade wins.")
    end}

require("celadon_residents")
