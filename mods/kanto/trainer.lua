-- Coordonnées de la matrice. Une portée nulle réserve le duel au dialogue direct.
local Q = Mod.Quest()
local actors, fight = require("actors"), require("pewter_npcs")
local watch = require("trainer_sight")

return function(spec)
    local map, state, flag = Q.map(spec.zone), Q.data, spec.id
    local function retired()
        return state[flag] or (spec.leader and state[spec.leader])
    end
    local function challenge(actor)
        if retired() then return Q.say(spec.after) end
        local info = actor:Inspect()
        if not info then return end
        Q.say(spec.before)
        local won, spoke = fight(map:npc(info.object), spec.name, spec.class, spec.party, spec)
        if not won then return end
        state[flag] = true
        if not spoke then Q.say(spec.defeat or spec.after) end
    end
    actors.place {zone = spec.zone, id = flag, sprite = spec.sprite,
        x = spec.x, z = spec.z, dir = spec.dir, talk = challenge}
    watch(map, flag, spec.x, spec.z, spec.dir, spec.range, challenge, retired)
end
