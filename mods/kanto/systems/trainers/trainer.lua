local L = require("campaign.kanto_text")
local classes = require("data.classes")
local copy = require("data.trainer_rows")
-- Narrative duels select a profile for their VS introductions.
local rowsBySize = {26, 33, 34, 42, 575, 434}
local redRows = {[3] = 89, [4] = 491, [6] = 594}
-- Each leader uses an exclusive intro and a fixed party size.
local leaderRows = {
    [classes.lorelei] = {row = 228, size = 5},
    [classes.bruno] = {row = 229, size = 5},
    [classes.agatha] = {row = 230, size = 5},
    [classes.lance] = {row = 231, size = 5},
    [classes.brock] = {row = 11, size = 2},
    [classes.misty] = {row = 12, size = 2},
    [classes.koga] = {row = 21, size = 4},
    [classes.surge] = {row = 22, size = 3},
    [classes.erika] = {row = 23, size = 3},
    [classes.sabrina] = {row = 25, size = 4},
    [classes.blaine] = {row = 131, size = 4},
    [classes.giovanni] = {row = 24, size = 3},
}
local function resolve(name, class, party)
    local leader = leaderRows[class]
    local row
    if class == classes.red and name == L("character.red") then
        row = redRows[#party] or rowsBySize[#party]
    elseif class == classes.blue and name == L("character.blue") and #party == 4 then
        row = 90 -- Same VS portrait as the lab duel, with four party slots.
    elseif class == classes.blue and name == L("character.blue") and #party == 5 then
        row = 91 -- Dedicated Tower duel with one extra party slot.
    elseif class == classes.giovanni and #party == 5 then
        row = rowsBySize[5] -- Viridian Gym
    elseif class == classes.giovanni and #party == 4 then
        row = 13 -- Silph Co. uses Giovanni’s intro with a fourth party slot.
    elseif leader then
        assert(#party == leader.size, "Wrong party size for this leader introduction")
        row = leader.row
    else
        row = assert(rowsBySize[#party], "Unsupported Kanto trainer party size")
    end
    return copy(row, name)
end

local trainer = require("mods.trainer-kit.trainer")({
    onSight = require("systems.trainers.encounter_music"),
    looks = require("data.trainer_looks"),
    classes = require("systems.trainers.trainer_profile"),
    empty = L("trainer.empty"),
    needTwo = L("trainer.need_two"),
    defeat = L("trainer.you_got_the_better_of_me"),
    resolve = resolve,
    onTalk = function(...) return require("characters.actors").onTalk(...) end,
    place = function(spec) return require("characters.actors").place(spec) end,
})
return trainer
