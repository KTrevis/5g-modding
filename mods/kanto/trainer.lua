-- Only narrative duels select fixed native rows for their VS introductions.
local rivals = require("rival_sprites")
local rowsBySize = {26, 33, 34, 42, 575, 434}
-- Each leader uses an exclusive intro and a fixed native party size.
local leaderRows = {
    [78] = {row = 228, size = 5}, -- Lorelei
    [79] = {row = 229, size = 5}, -- Bruno
    [80] = {row = 230, size = 5}, -- Agatha
    [81] = {row = 231, size = 5}, -- Lance
    [104] = {row = 11, size = 2}, -- Brock
    [11] = {row = 12, size = 2},  -- Misty
    [19] = {row = 21, size = 4}, -- Koga
    [20] = {row = 22, size = 3},  -- Lt. Surge
    [21] = {row = 23, size = 3},  -- Erika
    [23] = {row = 25, size = 4}, -- Sabrina
    [54] = {row = 131, size = 4}, -- Blaine
    [22] = {row = 24, size = 3},  -- Giovanni
}
local function resolve(name, class, party)
    local leader = leaderRows[class]
    local row
    if class == rivals.red.class and name == "Red" then
        row = rivals.red.vs[#party] or rowsBySize[#party]
    elseif class == rivals.blue.class and name == "Blue" then
        row = rivals.blue.vs[#party] or rowsBySize[#party]
    elseif class == 22 and #party == 5 then
        row = rowsBySize[5] -- Viridian Gym
    elseif class == 22 and #party == 4 then
        row = 13 -- Silph Co. uses Giovanni’s intro with a fourth party slot.
    elseif leader then
        assert(#party == leader.size, "Wrong party size for this leader introduction")
        row = leader.row
    else
        row = assert(rowsBySize[#party], "Unsupported Kanto trainer party size")
    end
    return row
end

local trainer = require("mods.trainer-kit.trainer")({
    onSight = require("encounter_music"),
    looks = require("trainer_looks"),
    classes = require("trainer_profile"),
    defeat = "You got the better of me!",
    resolve = resolve,
    onTalk = function(...) return require("actors").onTalk(...) end,
    place = function(spec) return require("actors").place(spec) end,
})
return require("rematches").install(trainer)
