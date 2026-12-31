local G = Mod.Game
local retry = require("systems.field.scene_retry")(120)

local kanto = require("campaign.region")

-- Appended in wb_sound_data.sdat/sdat.txt. The three Kanto variants are
-- HG_1113, HG_1114 and HG_1115. Team Rocket uses HG_1112 in both regions.
local girl, boy, suspicious, rocket = 2153, 2154, 2155, 2156
local themes = {
    [15]=girl, [17]=girl, [31]=girl, [35]=girl, [37]=girl, [47]=girl, [41]=girl, [84]=girl,
    [36]=suspicious, [54]=suspicious, [56]=suspicious, [61]=suspicious,
    [62]=suspicious, [73]=suspicious, [184]=suspicious, [12563]=suspicious,
    [12570]=suspicious, [12573]=suspicious, [12576]=suspicious, [12578]=girl,
    [12550]=rocket, [12551]=rocket,
}
-- Native gym actors expose their trainer class instead of a field sprite.
local gymThemes = {[3]=girl, [35]=suspicious, [36]=suspicious}

return function(sprite, class)
    local zone = G.Zone()
    if not kanto.contains(zone) or not G.FieldMusic then return end
    local theme = themes[sprite] or gymThemes[class] or boy
    local previous = G.FieldMusic()
    if not previous or previous == theme or not G.ChangeMusic(theme, 4, 0) then return end
    return function()
        -- A whiteout may move the player while the battle music fades out.
        retry(function() return G.Zone() ~= zone or G.ChangeMusic(previous, 4, 0) end)
    end
end
