local G = Mod.Game
local retry = require("scene_retry")(120)
local theme = 1087 -- SEQ_BGM_E_RIVAL

-- Start with Blue's first line. The native duel temporarily replaces the field track.
return function()
    local zone, previous = G.Zone(), G.FieldMusic()
    local playing = previous and previous ~= theme and retry(G.ChangeMusic, theme, 4, 0)
    return function()
        if not playing then return end
        -- A whiteout may move the player while the battle music fades out.
        retry(function() return G.Zone() ~= zone or G.ChangeMusic(previous, 4, 0) end)
    end
end
