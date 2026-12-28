local World = require("mods.world-kit.world")
local healParty = require("heal_party")
local Q = require("mods.scenario-kit.quest")
local Shop = require("mods.shop-kit.shop")(Q)
local retry = require("scene_retry")(16)
local actors = require("actors")
local hall, league = Q.map(755), require("league")
local plateau = {}
local toHall = World.warp {zone=755, x=16, z=13, dir=0, retry=retry}

Q.map(754):onInteract(18, 12, function()
    Q.say("Indigo Plateau. League registration straight ahead. Route 23 to the south.")
end)

local interview = require("field_journal").interview
local facing = {clerk = 3, challenger = 3, ["black-belt"] = 2}
local function staff(id, sprite, x, z, talk)
    if id == "black-belt" then talk = interview(9, talk) end
    if id == "challenger" then talk = interview(10, talk) end
    actors.place {zone = 755, id = "indigo-" .. id, sprite = sprite, x = x, z = z, dir = facing[id] or 1, talk = talk}
end

local function heal()
    if Q.ask("Your team made the climb, too. Shall I give them a rest?") ~= 1 then return end
    healParty()
    Q.say("All rested! You'll come back here if you lose a League match.")
end

local shop = Shop.counter {
    prompt = "What do you need for the League?",
    offers = {
        {item = 25, label = "Hyper Potion", price = 1200},
        {item = 23, label = "Full Restore", price = 3000},
        {item = 28, label = "Revive", price = 1500},
        {item = 27, label = "Full Heal", price = 600},
        {item = 2, label = "Ultra Ball", price = 1200},
        {item = 3, label = "Great Ball", price = 600},
        {item = 24, label = "Max Potion", price = 2500},
        {item = 77, label = "Max Repel", price = 700},
    },
    success = "Packed and ready. Good luck in there!",
    funds = "You're a little short on cash.",
    failed = "There's no room in your Bag. You can keep your money.",
}

staff("nurse", 78, 16, 11, heal)
staff("clerk", 77, 2, 9, shop)
hall:onInteract(16, 12, heal)
hall:onInteract(3, 9, shop)

staff("challenger", 31, 9, 12, function()
    Q.say("I saved my last Revive for the Champion. Next time I'll use it when I need it.")
end)
staff("guide", 12554, 8, 6, function()
    Q.say("Once you go through that door, there's no turning back. Beat the Elite Four in a row to face the Champion.")
end)

staff("guard", 72, 5, 5, function()
    if Q.data.leagueChampion then
        if Mod.Game.NationalDex and Mod.Game.NationalDex() == 0 then
            Q.say("Professor Oak can expand your Pokédex once you've caught 60 species in Kanto.")
        end
        return Q.say(Q.data.seviiComplete and "The Elite Four have finished training on the islands. Expect a tougher challenge!"
            or "Celio needs a Champion's help at the Net Center on One Island.")
    end
    Q.say("Stand in front of the door to register. Each victory opens the door to the next room. Good luck!")
end)
staff("black-belt", 46, 20, 14, function()
    Q.say("Your team won't get a rest between battles. Check your supplies before you go in!")
end)

local function gate()
    return World.block(6, 4, not league.registered())
end
hall:onEnter(league.reset)
actors.onEnter(755, gate)

local function register()
    local accepted, why = league.register()
    if not accepted then
        if why == "party" then return Q.say("Bring a Pokémon with you to enter the League.") end
        return Q.say("Registration requires all eight Gym Badges. Check your Badge case before you return.")
    end
    if Q.ask("Eight Badges confirmed. You can't turn back once you enter. Start the League challenge?") == 1 then
        if World.block(6, 4, false, retry) then
            league.start()
        else
            Q.say("The gate is stuck. Please register again.")
        end
    end
end

hall:onInteract(6, 4, register, function() return not league.registered() end)
hall:onStep(function(e)
    if e.x == 6 and e.z == 5 and not league.registered() then
        Q.run("league-registration", register)
    elseif league.registered() and (e.x ~= 6 or e.z > 5) then
        league.reset()
        Q.run("league-close", function() retry(gate) end)
    end
end)

-- Called from the battle scene before a native whiteout can choose another Center.
function plateau.defeat()
    Q.player:heal()
    return plateau.returnToHall()
end

function plateau.returnToHall()
    -- A failed attempt must never permit a rematch in the same room.
    league.reset()
    if toHall() then return true end
    Q.say("The way back is blocked. Take a step to try again.")
    return false
end

return plateau
