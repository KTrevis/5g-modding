local Economy = require("mods.shop-kit.economy")
local wallet = require("wallet")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors = require("actors")
local room = Q.map(584)

local function guest(id, sprite, x, z, dir, line)
    actors.place {zone = 584, id = "casino-" .. id, sprite = sprite, x = x, z = z, dir = dir,
        talk = type(line) == "function" and line or function() Q.say(line) end}
end

local state, items = Q.data, require("items")
local partnerReward = require("partner_reward")
local slots = require("slots")

local function caseReady()
    if Q.player:hasItem(items.coinCase) then return true end
    Q.say("You'll need a Coin Case. Ask the man eating noodles at the Celadon restaurant.")
end

guest("regular", 12561, 7, 10, 2, "Keep your voice down. They say Team Rocket runs this place.")
guest("dealer", 52, 12, 8, 2, "Games can be scary. I sat down for one round, and now it's dark outside!")
guest("fan", 45, 4, 9, 3, "My grandson says these are old-fashioned. Wait till he sees three sevens!")
guest("worker", 53, 17, 9, 2, "I used to think I could predict the reels. Each spin is a new chance.")
guest("visitor", 12554, 14, 11, 3, function()
    Q.say(state.beatErika and "Those rare Pokémon next door cost so many coins. What's your secret, champ?"
        or "Hey, champ in the making! Erika trains Grass types. A Fire or Flying move will help!")
end)
guest("watcher", 17, 4, 11, 3, "Welcome! Exchange your coins for prizes next door.")

local function coins(flag, amount, offer, after)
    return function()
        if state[flag] then return Q.say(after) end
        if not caseReady() then return end
        if wallet.balance() >= 9990 then return Q.say("You've got plenty of coins already!") end
        if not Economy.credit(wallet, amount) then return end
        state[flag] = true
        Q.say(offer .. " You received " .. amount .. " coins!")
    end
end
guest("fisher", 63, 9, 10, 3, coins("casinoFisher", 10, "Want to play? Here!", "Wins come and go."))
guest("clerk-off-duty", 52, 14, 9, 3, coins("casinoClerk", 20, "Have some of mine!", "I still need more coins for the Pokémon I want."))
guest("gentleman", 44, 17, 11, 2, coins("casinoGentleman", 20, "You're throwing me off! Take these and scoot!", "Watch the reels closely!"))

actors.place {zone=585, id="prize-collector", sprite=25, x=4, z=8, dir=3,
    talk=function() Q.say("I have my eye on Porygon. It's going to take a lot of coins!") end}
actors.place {zone=585, id="prize-winner", sprite=19, x=8, z=7, dir=2,
    talk=function() Q.say("I hit the jackpot today! Now, which prize should I pick?") end}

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
actors.place {zone=584,id="casino-clerk",sprite=80,x=6,z=4,dir=1,talk=cashier}
for x=3,8 do room:onInteract(x,5,cashier) end

local function play()
    if caseReady() then slots.play() end
end
for _, z in ipairs({8, 9, 10, 11}) do
    for _, x in ipairs({5, 6, 10, 11, 15, 16}) do
        room:onInteract(x, z, play)
    end
end

-- Red's two Pokémon counters and the two compatible native TMs.
local prizes = {
    {"Abra",180,63,9}, {"Clefairy",500,35,8}, {"Nidorina",1200,30,17},
    {"Dratini",2800,147,18}, {"Scyther",5500,123,25}, {"Porygon",9999,137,26},
    {"TM15 Hyper Beam",5500,342}, {"TM90 Substitute",7700,417},
}
local supplies = {
    {"Smoke Ball",650,228}, {"Miracle Seed",900,239}, {"Charcoal",900,249},
    {"Mystic Water",900,243}, {"Yellow Flute",1200,66},
}
local machines = {
    {"TM13 Ice Beam",4000,340}, {"TM23 Smack Down",2000,350}, {"TM24 Thunderbolt",4000,351},
    {"TM30 Shadow Ball",4000,357}, {"TM35 Flamethrower",4000,362},
}
local function exchange(stock)
    if not caseReady() then return end
    local balance = wallet.balance()
    local labels = {}
    for i,p in ipairs(stock) do labels[i] = p[1] .. " - " .. p[2] end
    local index = Q.choose("Prize Exchange   /   " .. balance .. " coins",labels)
    if not stock[index] then return end
    local name,cost,id,level = table.unpack(stock[index])
    if balance < cost then Q.say("You need " .. (cost-balance) .. " more coins.") return end
    if stock ~= supplies and not level and Q.player:hasItem(id) then Q.say("You already have that TM.") return end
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
local function counter(id, x, first, last, stock)
    local function talk() exchange(stock) end
    actors.place {zone=585,id=id,sprite=77,x=x,z=4,dir=1,talk=talk}
    for column=first,last do Q.map(585):onInteract(column,5,talk) end
end
counter("prize-items",5,3,5,supplies)
counter("prize-clerk",6,6,6,prizes)
counter("prize-machines",7,7,9,machines)
