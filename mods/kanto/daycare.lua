local Q, G = require("mods.scenario-kit.quest"), Mod.Game

local function compatibility(first, route5)
    local score = first.compatibility
    if score == 70 then return Q.say("They really seem to like each other!") end
    if score == 50 then return Q.say("The two seem to get along.") end
    if score == 20 then
        return Q.say(route5 and "They might have an Egg, but it could take a while."
            or "They don't seem to like each other much.")
    end
    if route5 then return Q.say("These two won't have an Egg together.") end
    return Q.say("They prefer playing with other Pokémon.")
end

local function label(mon)
    return (mon.name or "Pokémon") .. " Lv. " .. mon.level
end

local function offerEgg()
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

local function attendant()
    if G.DaycareEggReady() then return offerEgg() end
    local first = G.GetDaycare(true)
    if not first then return Q.say("I'm the Day-Care Man. Talk to my wife inside to leave a Pokémon here.") end
    local second = G.GetDaycare(true, 2)
    if not second then return Q.say(label(first) .. " is doing fine!") end
    Q.say(label(first) .. " and " .. label(second) .. " are doing fine!")
    return compatibility(first)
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
    if why == "occupied" then return Q.say("We're already looking after two Pokémon.") end
    if why == "last" then return Q.say("Keep a healthy Pokémon with you.") end
    if why == "egg" then return Q.say("We can't board Eggs.") end
    Q.say("Please check your party and try again.")
end

local function desk(route5)
    if G.DaycareEggReady() then
        if route5 then return offerEgg() end
        return Q.say("My husband was looking for you. He's outside with an Egg!")
    end
    local first, reason = G.GetDaycare(true)
    if not first then
        if reason ~= "empty" then return Q.say("Please give me a moment to check the register.") end
        local welcome = route5 and "I can raise two Pokémon. They might even have an Egg! Want to leave one?"
            or "We can raise two Pokémon here. Would you like us to raise one?"
        if Q.ask(welcome) ~= 1 then return end
        if deposit() and G.PartyCount() > 1 and Q.ask("We can look after one more. Leave another Pokémon?") == 1 then deposit() end
        return
    end
    local second = G.GetDaycare(true,2)
    if second then
        if route5 then compatibility(first, true) end
        local choice = Q.choose("Pick up which Pokémon?",{label(first),label(second),"Cancel"})
        if choice == 1 then return withdraw(first,1) end
        if choice == 2 then return withdraw(second,2) end
        return
    end
    local choice = Q.choose("Day Care", {"Withdraw "..label(first), "Leave another Pokémon", "Cancel"})
    if choice == 1 then return withdraw(first,1) end
    if choice == 2 then deposit() end
end

return {
    route5 = function() return desk(true) end,
    desk = function() return desk(false) end,
    attendant = attendant,
}
