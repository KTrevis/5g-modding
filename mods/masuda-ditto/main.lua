local DITTO = 132

Mod.On("egg.shiny.roll", function(event)
    for _, parent in ipairs(event.parents) do
        if parent.species == DITTO and parent.otId ~= event.playerId then
            event.extraRolls = math.max(event.extraRolls, 5)
            return
        end
    end
end)
