local G = Mod.Game
local retry = require("systems.field.scene_retry")(120)
-- Blue uses HeartGold's rival encounter (SEQ_GS_E_RIVAL1) from the HGSS library.
-- Checkouts without that library keep Black's rival theme (SEQ_BGM_E_RIVAL).
local themes = {blue = {"HGSS:SEQ_1088", 1087}, red = {2157}} -- Red: HG_1336
-- A named track reads back as a number that depends on the loaded mods.
local started = {}
-- SEQ_GS_VS_RIVAL (1119) is 31 sequences after 1088 in the fixed HGSS library.
-- Duels take a number, so derive it from the one the field track reads back.
local BATTLE_OFFSET = 31

local function play(tracks)
    for _, track in ipairs(tracks) do
        if G.ChangeMusic(track, 4, 0) then return true end
    end
    return false
end

-- The native duel temporarily replaces the field track. Also returns Blue's
-- battle theme, or nil to keep the native one when the library is missing.
return function(rival)
    rival = rival or "blue"
    local zone, previous = G.Zone(), G.FieldMusic()
    local playing = previous and previous ~= started[rival] and retry(play, themes[rival])
    if playing then started[rival] = G.FieldMusic() end
    local theme, battle = started[rival], nil
    if rival == "blue" and math.type(theme) == "integer" and theme ~= 1087 then
        battle = theme + BATTLE_OFFSET
    end
    return function()
        if not playing then return end
        -- A whiteout may move the player while the battle music fades out.
        retry(function() return G.Zone() ~= zone or G.ChangeMusic(previous, 4, 0) end)
    end, battle
end
