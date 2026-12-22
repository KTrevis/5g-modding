local healParty = require("heal_party")
local Q, G = Mod.Quest(), Mod.Game
local retry = require("scene_retry")(16)
local actors = require("actors")
local hall, state = Q.map(755), Q.data
local plateau = {}

Q.map(754):onInteract(18, 12, function()
    Q.say("Indigo Plateau. League registration straight ahead. Route 23 to the south.")
end)

local function staff(id, sprite, x, z, talk)
    actors.place {zone = 755, id = "indigo-" .. id, sprite = sprite, x = x, z = z, dir = id == "clerk" and 3 or 1, talk = talk}
end

local function heal()
    if Q.ask("Your team made the climb, too. Shall I give them a rest?") ~= 1 then return end
    healParty()
    Q.say("All rested! You'll come back here if you lose a League match.")
end

local function shop()
    local index, why = Q.shop("What do you need for the League?", {
        {item = 25, label = "Hyper Potion", price = 1200},
        {item = 23, label = "Full Restore", price = 3000},
        {item = 28, label = "Revive", price = 1500},
        {item = 27, label = "Full Heal", price = 600},
    })
    if index then Q.say("Packed and ready. Good luck in there!")
    elseif why == "funds" then Q.say("You're a little short on cash.")
    elseif why ~= "cancelled" then Q.say("There's no room in your Bag. You can keep your money.") end
end

staff("nurse", 78, 16, 11, heal)
staff("clerk", 77, 2, 9, shop)
hall:onInteract(16, 12, heal)
hall:onInteract(3, 9, shop)

staff("challenger", 31, 9, 12, function()
    Q.say("I saved my last Revive for the Champion. Next time I'll use it when I need it.")
end)
staff("guide", 135, 8, 6, function()
    Q.say("Once you go through that door, there's no turning back. Beat the Elite Four in a row to face the Champion.")
end)

local function gate()
    return G.SetTileBlocked(6, 4, state.leagueStage ~= 1)
end
hall:onEnter(function() state.leagueStage = 0 end)
actors.onEnter(755, gate)

local function register()
    for badge = 0, 7 do
        if G.BadgeHas(badge) ~= 1 then
            return Q.say("Registration requires all eight Gym Badges. Check your Badge case before you return.")
        end
    end
    if G.PartyCount() == 0 then return Q.say("Bring a Pokémon with you to enter the League.") end
    if Q.ask("Eight Badges confirmed. You can't turn back once you enter. Start the League challenge?") == 1 then
        if retry(G.SetTileBlocked, 6, 4, false) then
            state.leagueStage = 1
        else
            Q.say("The gate is stuck. Please register again.")
        end
    end
end

hall:onInteract(6, 4, register, function() return state.leagueStage ~= 1 end)
hall:onStep(function(e)
    if e.x == 6 and e.z == 5 and state.leagueStage ~= 1 then
        Q.run("league-registration", register)
    elseif state.leagueStage == 1 and (e.x ~= 6 or e.z > 5) then
        state.leagueStage = 0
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
    state.leagueStage = 0
    if retry(G.Warp, 755, 16, 13, 0) then return true end
    Q.say("The way back is blocked. Take a step to try again.")
    return false
end

return plateau
