-- Roll once per site on entry. Waiting nearby never rerolls the encounter.
return function(map, reset, update)
    local present
    map:onEnter(function()
        present = math.random(2) == 1
        reset()
    end)
    map:onIdle(function()
        if present then update() end
    end)
end
