local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
Q.map(509):onInteract(271, 115, function()
    Q.say("Power Plant - Maintenance notice: If a capsule starts humming, step back!")
end)

local function place(key, x, z, sprite, action)
    actors.place {zone = 511, id = key, sprite = sprite, x = x, z = z, dir = 1,
        when = function() return not state[key] end,
        talk = function(actor)
            if action() then
                state[key] = true
                actor:Despawn()
            end
        end}
end

local function pickup(key, x, z, id, label)
    place(key, x, z, 110, function()
        if not Q.player:receiveItem(id) then Q.say("Your Bag is full.") return false end
        Q.say("You found " .. label .. "!")
        return true
    end)
end
pickup("plantHeal", 10, 42, 23, "a Full Restore")
pickup("plantStone", 15, 27, 83, "a Thunder Stone")
pickup("plantCandy", 32, 34, 50, "a Rare Candy")
pickup("plantElixir", 49, 21, 40, "an Elixir")
pickup("plantRope", 23, 21, 78, "an Escape Rope")

local function encounter(key, x, z, species, level, sprite)
    place(key, x, z, sprite or 110, function()
        if sprite then
            if Q.ask("Lightning runs between its wings. Approach the bird?") ~= 1 then return false end
        else
            Q.say("The capsule is humming. It just rolled towards you!")
        end
        local result = Q.wildBattle(species, level)
        return result == G.OUTCOME_WIN or result == G.OUTCOME_CAUGHT or result == G.OUTCOME_FLED
    end)
end

encounter("plantBall1", 14, 42, 100, 40)
encounter("plantBall2", 10, 36, 100, 40)
encounter("plantBall3", 23, 31, 100, 40)
encounter("plantBall4", 34, 41, 101, 43)
encounter("plantBall5", 48, 34, 100, 40)
encounter("plantBall6", 53, 32, 100, 40)
encounter("plantBall7", 44, 21, 101, 43)
encounter("plantBall8", 32, 20, 100, 40)
encounter("plantZapdos", 12, 15, 145, 50, 4242)
