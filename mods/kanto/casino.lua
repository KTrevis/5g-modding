local Economy = require("mods.shop-kit.economy")
local wallet = require("wallet")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors = require("actors")
local room = Q.map(584)

local function guest(id, sprite, x, z, dir, line)
    actors.place {zone = 584, id = "casino-" .. id, sprite = sprite, x = x, z = z, dir = dir,
        talk = function() Q.say(line) end}
end

guest("regular", 129, 8, 10, 3, "The dealer's good. I watched both hands and still missed the trick!")
guest("dealer", 52, 11, 8, 1, "Pick a card. Remember it. Now... check your pocket!")
guest("fan", 45, 5, 9, 0, "My grandson says these are old-fashioned. Wait till he sees three sevens!")
guest("worker", 53, 17, 9, 0, "Hear that click? That's the sound of the last reel stopping.")
guest("visitor", 19, 16, 13, 0, "Two sevens! I was so close!")
guest("watcher", 18, 4, 13, 0, "I can see the poster from here. Why would anyone guard a poster?")

local state, items = Q.data, require("items")
local partnerReward = require("partner_reward")
local slots = require("slots")

local function caseReady()
    if Q.player:hasItem(items.coinCase) then return true end
    Q.say("You'll need a Coin Case. Ask the man eating noodles at the Celadon restaurant.")
end

local function cashier()
    if not caseReady() then return end
    if not state.casinoWelcome then
        if not Economy.credit(wallet, 10) then return end
        state.casinoWelcome = true
        Q.say("Your first ten coins are on the house! Exchange your winnings next door.")
    end
    local choice = Q.choose("You have " .. wallet.balance() .. " coins. Buy more?",
        {"50 coins - 1,000", "500 coins - 10,000", "No thanks"})
    if choice == 1 or choice == 2 then
        local n = choice == 1 and 50 or 500
        if Q.ask("Buy " .. n .. " coins for " .. n*20 .. "?") ~= 1 then return end
        Q.say(slots.buy(n) and "You now have " .. wallet.balance() .. " coins." or "Not enough money.")
    end
end
actors.place {zone=584,id="casino-clerk",sprite=80,x=4,z=4,dir=1,talk=cashier}
for x=3,6 do room:onInteract(x,5,cashier) end

local function play()
    if caseReady() then slots.play() end
end
for _, z in ipairs({8, 12}) do
    for _, x in ipairs({3, 4, 5, 6, 15, 16, 17, 18}) do
        room:onInteract(x, z, play)
    end
end

-- Red's two Pokémon counters and the two compatible native TMs.
local prizes = {
    {"Abra",180,63,9}, {"Clefairy",500,35,8}, {"Nidorina",1200,30,17},
    {"Dratini",2800,147,18}, {"Scyther",5500,123,25}, {"Porygon",9999,137,26},
    {"TM15 Hyper Beam",5500,342}, {"TM90 Substitute",7700,417},
}
local function exchange()
    if not caseReady() then return end
    local balance = wallet.balance()
    local labels = {}
    for i,p in ipairs(prizes) do labels[i] = p[1] .. " - " .. p[2] end
    local index = Q.choose("Prize Exchange   /   " .. balance .. " coins",labels)
    if not index then return end
    local name,cost,id,level = table.unpack(prizes[index])
    if balance < cost then Q.say("You need " .. (cost-balance) .. " more coins.") return end
    if not level and Q.player:hasItem(id) then Q.say("You already have that TM.") return end
    if Q.ask("Trade " .. cost .. " coins for " .. name .. "?") ~= 1 then return end
    local destination = Economy.transaction(wallet, cost, function()
        if level then return G.GivePokemon(id, level) end
        return Q.player:receiveItem(id)
    end)
    if not destination then
        Q.say(level and "Make room in your party or PC first." or "Make room in your Bag first.")
        return
    end
    if level then partnerReward(id,name,level)
    else Q.reward(id,name,"Prize Exchange",items.keyItemJingle) end
    Q.say((destination=="box" and name .. " went to your PC! " or "Enjoy your prize! ") ..
        wallet.balance() .. " coins left.")
end
actors.place {zone=585,id="prize-clerk",sprite=77,x=6,z=4,dir=1,talk=exchange}
for x=3,9 do Q.map(585):onInteract(x,5,exchange) end
