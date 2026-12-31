local L = require("campaign.kanto_text")
local Economy = require("mods.shop-kit.economy")
local wallet = require("systems.services.wallet")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors = require("characters.actors")
local room = Q.map(584)

local function guest(id, sprite, x, z, dir, line)
    actors.place {zone = 584, id = "casino-" .. id, sprite = sprite, x = x, z = z, dir = dir,
        talk = type(line) == "function" and line or function() Q.say(line) end}
end

local state, items = Q.data, require("data.items")
local partnerReward = require("systems.services.partner_reward")
local slots = require("systems.casino.slots")

local function caseReady()
    if Q.player:hasItem(items.coinCase) then return true end
    Q.say(L("casino.youll_need_a_coin_case_ask"))
end

guest("regular", 12561, 7, 10, 2, L("casino.keep_your_voice_down_they_say"))
guest("dealer", 52, 12, 8, 2, L("casino.games_can_be_scary_i_sat"))
guest("fan", 45, 4, 9, 3, L("casino.my_grandson_says_these_are_old"))
guest("worker", 53, 17, 9, 2, L("casino.i_used_to_think_i_could"))
guest("visitor", 12554, 14, 11, 3, function()
    Q.say(state.beatErika and L("casino.those_rare_pok_mon_next_door")
        or L("casino.hey_champ_in_the_making_erika"))
end)
guest("watcher", 17, 4, 11, 3, L("casino.welcome_exchange_your_coins_for_prizes"))

local function coins(flag, amount, offer, after)
    return function()
        if state[flag] then return Q.say(after) end
        if not caseReady() then return end
        if wallet.balance() >= 9990 then return Q.say(L("casino.youve_got_plenty_of_coins_already")) end
        if not Economy.credit(wallet, amount) then return end
        state[flag] = true
        Q.say(L("casino.1_you_received_2_coins", offer, amount))
    end
end
guest("fisher", 63, 9, 10, 3, coins("casinoFisher", 10, L("casino.want_to_play_here"), L("casino.wins_come_and_go")))
guest("clerk-off-duty", 52, 14, 9, 3, coins("casinoClerk", 20, L("casino.have_some_of_mine"), L("casino.i_still_need_more_coins_for")))
guest("gentleman", 44, 17, 11, 2, coins("casinoGentleman", 20, L("casino.youre_throwing_me_off_take_these"), L("casino.watch_the_reels_closely")))

actors.place {zone=585, id="prize-collector", sprite=25, x=4, z=8, dir=3,
    talk=function() Q.say(L("casino.i_have_my_eye_on_porygon")) end}
actors.place {zone=585, id="prize-winner", sprite=19, x=8, z=7, dir=2,
    talk=function() Q.say(L("casino.i_hit_the_jackpot_today_now")) end}

local function cashier()
    if not caseReady() then return end
    if not state.casinoWelcome then
        if not Economy.credit(wallet, 10) then return end
        state.casinoWelcome = true
        Q.say(L("casino.your_first_ten_coins_are_on"))
    end
    local choice = Q.choose(L("casino.you_have_1_coins_buy_more", wallet.balance()),
        {L("casino.50_coins_1_000"), L("casino.500_coins_10_000"), L("casino.no_thanks")})
    if choice == 1 or choice == 2 then
        local n = choice == 1 and 50 or 500
        if Q.ask(L("casino.buy_1_coins_for_2", n, n*20)) ~= 1 then return end
        Q.say(slots.buy(n) and L("casino.you_now_have_1_coins", wallet.balance()) or L("casino.not_enough_money"))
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
    {L("casino.abra"),180,63,9}, {L("casino.clefairy"),500,35,8}, {L("casino.nidorina"),1200,30,17},
    {L("casino.dratini"),2800,147,18}, {L("casino.scyther"),5500,123,25}, {L("casino.porygon"),9999,137,26},
    {L("casino.tm15_hyper_beam"),5500,342}, {L("casino.tm90_substitute"),7700,417},
}
local supplies = {
    {L("casino.smoke_ball"),650,228}, {L("casino.miracle_seed"),900,239}, {L("casino.charcoal"),900,249},
    {L("casino.mystic_water"),900,243}, {L("casino.yellow_flute"),1200,66},
}
local machines = {
    {L("casino.tm13_ice_beam"),4000,340}, {L("casino.tm23_smack_down"),2000,350}, {L("casino.tm24_thunderbolt"),4000,351},
    {L("casino.tm30_shadow_ball"),4000,357}, {L("casino.tm35_flamethrower"),4000,362},
}
local function exchange(stock)
    if not caseReady() then return end
    local balance = wallet.balance()
    local labels = {}
    for i,p in ipairs(stock) do labels[i] = p[1] .. " - " .. p[2] end
    local index = Q.choose(L("casino.prize_exchange_1_coins", balance),labels)
    if not stock[index] then return end
    local name,cost,id,level = table.unpack(stock[index])
    if balance < cost then Q.say(L("casino.you_need_1_more_coins", (cost-balance))) return end
    if stock ~= supplies and not level and Q.player:hasItem(id) then Q.say(L("casino.you_already_have_that_tm")) return end
    if Q.ask(L("casino.trade_1_coins_for_2", cost, name)) ~= 1 then return end
    local destination = Economy.transaction(wallet, cost, function()
        if level then return G.GivePokemon(id, level) end
        return Q.player:receiveItem(id)
    end)
    if not destination then
        Q.say(level and L("casino.make_room_in_your_party_or") or L("casino.make_room_in_your_bag_first"))
        return
    end
    if level then partnerReward(id,name,level)
    else Q.reward(id,name,L("casino.prize_exchange"),items.keyItemJingle) end
    Q.say(destination == "box" and L("casino.prize_box", name, wallet.balance())
        or L("casino.prize_party", wallet.balance()))
end
local function counter(id, x, first, last, stock)
    local function talk() exchange(stock) end
    actors.place {zone=585,id=id,sprite=77,x=x,z=4,dir=1,talk=talk}
    for column=first,last do Q.map(585):onInteract(column,5,talk) end
end
counter("prize-items",5,3,5,supplies)
counter("prize-clerk",6,6,6,prizes)
counter("prize-machines",7,7,9,machines)
