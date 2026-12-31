local L = require("campaign.kanto_text")
local healParty = require("systems.services.heal_party")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("systems.trainers.rival_music")
local state, player = Q.data, Q.player
local npcs, names = require("data.npcs"), require("zones.pallet.intro")
local oak, blue = npcs.oak, npcs.blue
local copy, CLASS = require("data.trainer_rows"), require("data.classes").blue
-- The VS title is fixed in bank 176. Keep a custom name on legacy saves.
local function trainerRow()
    local name = names.rival()
    return copy(name == L("character.blue") and 53 or 1, name)
end
local DOWN, LEFT, RIGHT = 1, 2, 3
local rival = require("zones.pallet.starter")

blue:visibleWhen(Q.notCompleted("blue"))

Mod.On("battle.trainer_mon", function(e)
    if Q.active() ~= "blue" or e.trainer_id ~= trainerRow() then return end
    local mon = rival()
    e.species, e.level, e.ability = mon.id, 5, mon.ability
    e.form, e.item = 0, 0
    e.move1, e.move2, e.move3, e.move4 = mon.moves[1], mon.moves[2], 0, 0
end)

local function leaveLab()
    local pos, p = blue:position(), player:position()
    if not pos or not p then return end
    if pos.x == p.x then blue:walkTo(pos.x + 1, pos.z) end
    blue:walkTo(pos.x == p.x and pos.x + 1 or pos.x, 12)
end

local function approachPlayer()
    local p = assert(player:position())
    -- Blue occupies (6,10) in the left lane. Keep Oak in the centre aisle.
    if p.x == 8 then
        oak:walkTo(7, p.z - 1)
        oak:walkTo(8, p.z - 1)
    else
        oak:walkTo(player)
    end
    oak:face(p.x < 7 and LEFT or DOWN)
end

local function returnToDesk()
    local pos = oak:position()
    if pos and pos.x > 7 then oak:walkTo(7, pos.z) end
    oak:walkTo(7, 3)
    oak:face(DOWN)
end

local function challenge()
    local restoreMusic = startRivalMusic()
    local name = names.rival()
    blue:say(L("blue.1_wait_2_lets_check_out", name, names.player()))
    local p = assert(player:position())
    blue:walkTo(6, p.x > 6 and 11 or 10)
    blue:face(p.x > 6 and RIGHT or DOWN)
    blue:say(L("blue.come_on_ill_take_you_on"))
    local outcome = blue:battle(trainerRow(), name, CLASS)
    restoreMusic()
    Q.say(outcome == G.OUTCOME_WIN and L("blue.what_unbelievable_i_picked_the_wrong", name)
        or L("blue.yeah_am_i_great_or_what", name))
    approachPlayer()
    oak:say(L("blue.oak_let_me_heal_your_pok"))
    healParty()
end

local function farewell()
    returnToDesk()
    blue:say(L("blue.1_okay_ill_make_my_pok", names.rival()))
    blue:say(L("blue.1_gramps_smell_you_later", names.player()))
    leaveLab()
end

Q.define {
    id = "blue", title = L("blue.your_first_battle"), requires = {"starter"},
    description = L("blue.your_rival_wants_to_battle_before"),
    start = {
        zone = 433, scene = challenge, onStarted = farewell,
        -- The entrance and exit share the same tiles.
        step = function(e) return e.z == 11 and e.x >= 6 and e.x <= 8 and e.dir == DOWN end,
    },
    objectives = {{id = "duel", kind = "scene", text = L("blue.battle_your_rival"), npc = blue}},
    read = function() return state.blueBattleCompleted and "REWARDED" or nil end,
    write = function() state.blueBattleCompleted = true end,
}
