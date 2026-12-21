local Q, actors = Mod.Quest(), require("actors")
local state = Q.data

-- Azuria (17,12) in matrix 281, directly south of the entrance.
actors.place {
    zone = 458, id = "caveGuard", sprite = 72, x = 145, z = 76, dir = 1,
    when = function() return not state.leagueChampion end,
    talk = function()
        Q.say("We lost two lanterns and a whole coil of rope on our last patrol. Only a League Champion can enter Cerulean Cave.")
    end,
}

local function pickup(index, zone, x, z, item, name, hidden)
    local key = "caveItem"..index
    local function available() return not state[key] end
    local function take(actor)
        if not available() then return end
        if not Q.player:receiveItem(item) then
            return Q.say("Your Bag is full. Make room and come back.")
        end
        state[key] = true
        if actor then actor:Despawn() end
        Q.say("You found "..name.."!")
    end
    if hidden then
        Q.map(zone):onInteract(x, z, function() take() end, available)
    else
        actors.place {zone = zone, id = key, sprite = 110, dir = 1, x = x, z = z,
            when = available, talk = take}
    end
end

pickup(1, 763, 18, 25, 23, "a Full Restore")
pickup(2, 763, 50, 6, 41, "a Max Elixir")
pickup(3, 763, 24, 5, require("items").nugget, "a Nugget")
pickup(4, 764, 45, 16, 51, "a PP Up")
pickup(5, 764, 21, 22, 2, "an Ultra Ball")
pickup(6, 764, 30, 9, 23, "a Full Restore")
pickup(7, 765, 37, 16, 2, "an Ultra Ball")
pickup(8, 765, 44, 6, 29, "a Max Revive")
pickup(9, 763, 32, 17, 50, "a Rare Candy", true)
pickup(10, 765, 48, 9, 2, "an Ultra Ball", true)
