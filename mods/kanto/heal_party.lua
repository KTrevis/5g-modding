local Q, G = Mod.Quest(), Mod.Game

return function()
    Q.player:heal()
    if G.PlaySound(2110) then -- PARTY_RESTORED
        for _ = 1, 26 do coroutine.yield() end
    end
end
