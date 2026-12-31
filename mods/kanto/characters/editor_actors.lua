-- Keep editor data declarative. The game owns interaction and victory state.
local L = require("campaign.kanto_text")
local entries = require("kenon_npcs")
local editor = {}

local function translated(spec, field)
    local key = "npc." .. spec.id .. "." .. field
    local text = L(key)
    return text == key and spec[field] or text
end

function editor.declare(fields)
    local seen = {}
    for _, spec in ipairs(entries) do
        assert(spec.id:match("^kenon_[%w_]+$") and #spec.id <= 64 and not seen[spec.id]
            and not fields[spec.id], "Invalid or duplicate editor NPC: " .. spec.id)
        seen[spec.id] = true
        if spec.party then fields[spec.id] = "boolean" end
    end
end

function editor.place()
    local Q, actors, trainer = require("mods.scenario-kit.quest"), require("characters.actors"), require("systems.trainers.trainer")
    for _, spec in ipairs(entries) do
        if spec.party then
            assert(spec.behavior == "still", "Trainers must be stationary: " .. spec.id)
            local entry = {}
            for key, value in pairs(spec) do entry[key] = value end
            for _, field in ipairs({"name", "before", "after", "defeat"}) do
                if spec[field] then entry[field] = translated(spec, field) end
            end
            entry.sight = spec.range
            trainer.place(entry)
        else
            actors.place {id=spec.id, zone=spec.zone, x=spec.x, z=spec.z, dir=spec.dir,
                sprite=spec.sprite, behavior=spec.behavior, radius=spec.radius,
                talk=function() Q.say(translated(spec, "text")) end}
        end
    end
end

return editor
