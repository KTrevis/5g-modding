-- Everything the banner announces is drawn before the battle and handed to
-- the engine, so the Pokémon met is the one that was shown.
local G = Mod.Game
local levels = require("levels")
local ODDS = 8192
local rolls = {}

function rolls.stars(ivs)
    local total = 0
    for _, iv in ipairs(ivs) do total = total + iv end
    return total >= 120 and 3 or total >= 90 and 2 or 1
end

function rolls.create(entry, level)
    local searched = levels.get(entry.species)
    local ivs = {}
    for i = 1, 6 do ivs[i] = math.random(0, 31) end
    if searched >= 30 then ivs[math.random(6)] = 31 end
    local form = entry.form == 31 and 0 or entry.form
    local slot = G.SpeciesAbility(entry.species, form, 2) and math.random(2) or 1
    if searched >= 40 and math.random(5) == 1 and G.SpeciesAbility(entry.species, form, 3) then slot = 3 end
    return {
        species=entry.species, form=entry.form, level=level, search=searched,
        ability=G.SpeciesAbility(entry.species, form, slot),
        stars=rolls.stars(ivs),
        -- The game still makes its own roll: this second one doubles the odds.
        traits={form=entry.form, ability=slot, ivs=ivs, shiny=searched >= 50 and math.random(ODDS) == 1},
    }
end

-- "ticket zone species level form ability shiny iv1..iv6". A new ticket marks
-- a new battle for the campaign that reads it.
function rolls.encode(hunt, zone)
    local t = hunt.traits
    return table.concat({math.random(0, 0x7fffffff), zone, hunt.species, hunt.level,
        t.form, t.ability, t.shiny and 1 or 0, table.unpack(t.ivs)}, " ")
end

return rolls
