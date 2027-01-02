-- lua mods/kanto/tests/rival_music.lua
package.path = "mods/kanto/?.lua;" .. package.path
local music, library = 1018, true
Mod = {Game = {
    Zone = function() return 748 end,
    FieldMusic = function() return music end,
    ChangeMusic = function(id)
        if type(id) == "string" then
            assert(id == "HGSS:SEQ_1088")
            if not library then return false end
            id = 3000
        end
        music = id
        return true
    end,
}}
local start = require("systems.trainers.rival_music")
local function check(rival, expected, battle)
    local restore, theme = start(rival)
    assert(theme == battle)
    assert(music == expected)
    start(rival)() -- A nested start keeps the theme and its owner.
    assert(music == expected)
    restore()
    assert(music == 1018)
end
check(nil, 3000, 3031)
check("red", 2157)
library = false
check(nil, 1087)
print("Rival encounter themes OK")
