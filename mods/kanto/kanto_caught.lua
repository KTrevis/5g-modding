local G = Mod.Game

-- Use the permanent caught bits, including trades and Pokémon no longer in the party.
return function()
    local total = 0
    for species = 1, 151 do
        local bit = G.DexCaught(species)
        if bit ~= 0 and bit ~= 1 then return nil end
        if bit == 1 then total = total + 1 end
    end
    return total
end
