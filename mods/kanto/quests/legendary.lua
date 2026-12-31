local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors = require("characters.actors")

-- Earlier saves also set the flag after a knockout or escape. Only repair it
-- when the permanent caught bit confirms the species was never obtained.
return function(spec)
    actors.place {
        zone = spec.zone, id = spec.id, sprite = spec.sprite, x = spec.x, z = spec.z, dir = 1,
        when = function()
            if spec.unlocked and not spec.unlocked() then return false end
            if Q.data[spec.flag] and G.DexCaught(spec.species) == 0 then
                Q.data[spec.flag] = nil
            end
            return not Q.data[spec.flag]
        end,
        talk = function(actor)
            if Q.ask(spec.prompt) ~= 1 then return end
            if spec.intro then spec.intro(actor) end
            -- Black's roaming trio and stationary legendary themes. The battle
            -- owns the track and restores the map music on return.
            local music = spec.species == 150 and 1144 or 1143
            local outcome = Q.wildBattle(spec.species, spec.level, nil, music)
            if outcome ~= G.OUTCOME_CAUGHT then
                if spec.onMiss then spec.onMiss(actor, outcome) end
                return
            end
            Q.data[spec.flag] = true
            actor:Despawn()
        end,
    }
end
