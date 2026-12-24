local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, s = require("actors"), Q.data

local function togepi()
    if s.seviiEgg then return Q.say("It was a Togepi Egg. Raise it with the same care you give your other Pokémon!") end
    if not s.seviiEggReserved then
        local first = G.GetPartyMember(1)
        if not first or first.isEgg == 1 or first.friendship ~= 255 then
            return Q.say("Let me see your lead Pokémon. Travel together a little longer, then come see me again.")
        end
        Q.say("You treat your Pokémon right. I think you can be entrusted with this.")
        s.seviiEggReserved = true
    end
    if G.PartyCount() >= 6 then return Q.say("Your party is full. I'll keep this Egg for you.") end
    if not G.GiveEgg(175) then return Q.say("I can't hand it over just now. Come back in a moment.") end
    s.seviiEgg, s.seviiEggReserved = true, nil
    Q.say("You received an Egg from the gentleman! Keep it in your party and walk with it.")
end

local function label(mon)
    return (mon.name or "Pokémon") .. " Lv. " .. mon.level
end

local function attendant()
    if not G.DaycareEggReady() then
        local first = G.GetDaycare(true)
        if not first then return Q.say("I'm the Day-Care Man. Talk to my wife inside to leave a Pokémon here.") end
        local second = G.GetDaycare(true,2)
        if not second then return Q.say(label(first) .. " is doing fine!") end
        Q.say(label(first) .. " and " .. label(second) .. " are doing fine!")
        local score = first.compatibility
        if score == 70 then return Q.say("They really seem to like each other!") end
        if score == 50 then return Q.say("The two seem to get along.") end
        if score == 20 then return Q.say("They don't seem to like each other much.") end
        return Q.say("They prefer playing with other Pokémon.")
    end
    if Q.ask("Your Pokémon had an Egg! Would you like to take it?") ~= 1 then
        -- Cancelling a menu must never throw an Egg away.
        local choice = Q.choose("If I keep it, you can't get it back.",{"Take the Egg","Let him keep it","Decide later"})
        if choice == 2 then
            if G.DeclineDaycareEgg() then return Q.say("Thank you! I'll take good care of it.") end
            return Q.say("Give me a moment. Please ask again.")
        end
        if choice ~= 1 then return end
    end
    if not G.ReceiveDaycareEgg() then return Q.say("Make room in your party and ask me again.") end
    Q.say("You received the Egg. Your Pokémon are still here with us.")
end

local function withdraw(mon, index)
    local name = label(mon)
    if Q.ask(name .. " grew " .. mon.gained .. " levels. Pick it up for " .. mon.price .. "?") ~= 1 then return end
    local slot, why = G.WithdrawDaycare(mon.personality,mon.price,true,index)
    if slot then return Q.say(name .. " is back with you!") end
    if why == "funds" then return Q.say("You don't have enough money.") end
    if why == "full" then return Q.say("Make room in your party first.") end
    Q.say("Check your party and try again. Your Pokémon is safe.")
end

local function deposit()
    if G.PartyCount() < 2 then return Q.say("Keep at least one healthy Pokémon with you.") end
    local mon, slot = Q.choosePokemon("Who should stay at the Day Care?",function(m) return m:Name() end)
    if not mon then return end
    local id = mon.personality
    if Q.ask("Leave " .. mon:Name() .. " here? It's 100 plus 100 for each level gained.") ~= 1 then return end
    local ok, why = G.DepositDaycare(slot,id,true)
    if ok then Q.say("We'll raise your Pokémon while you travel.") return true end
    Q.say(why == "occupied" and "We're already looking after two Pokémon." or "Keep a healthy Pokémon with you. We can't board Eggs.")
end

local function desk()
    if G.DaycareEggReady() then return Q.say("My husband was looking for you. He's outside with an Egg!") end
    local first, reason = G.GetDaycare(true)
    if not first then
        if reason ~= "empty" then return Q.say("Please give me a moment to check the register.") end
        if Q.ask("We can raise two Pokémon here. Would you like us to raise one?") ~= 1 then return end
        if deposit() and G.PartyCount() > 1 and Q.ask("We can look after one more. Leave another Pokémon?") == 1 then deposit() end
        return
    end
    local second = G.GetDaycare(true,2)
    if second then
        local choice = Q.choose("Pick up which Pokémon?",{label(first),label(second),"Cancel"})
        if choice == 1 then return withdraw(first,1) end
        if choice == 2 then return withdraw(second,2) end
        return
    end
    local choice = Q.choose("Day Care", {"Withdraw "..label(first), "Leave another Pokémon", "Cancel"})
    if choice == 1 then return withdraw(first,1) end
    if choice == 2 then deposit() end
end

return function(person, house)
    house(850,26,desk)
    person(814,"egg-gentleman",44,16,33,togepi)
    local refresh, displayed = {}, nil
    for i,x in ipairs({18,21}) do
        refresh[i] = actors.place {zone=813,id="sevii-daycare-"..i,sprite=44,x=x,z=29,dir=1,
            when=function() return G.DaycareEggReady() == (i==2) end,talk=attendant}
    end
    Q.map(813):onIdle(function()
        local index = G.DaycareEggReady() and 2 or 1
        if displayed == index then return end
        if refresh[3-index]() ~= false and refresh[index]() ~= false then displayed=index end
    end)
end
