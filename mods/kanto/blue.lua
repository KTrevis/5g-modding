local healParty = require("heal_party")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local startRivalMusic = require("rival_music")
local state, player = Q.data, Q.player
local npcs, names = require("npcs"), require("intro")
local oak, blue = npcs.oak, npcs.blue
local look = require("rival_sprites").blue
local TRAINER, CLASS = look.vs[1], look.class
-- The VS title is fixed in bank 176. Keep a custom name on legacy saves.
local function trainerRow()
    return names.rival() == "Blue" and TRAINER or 1
end
local DOWN, LEFT, RIGHT = 1, 2, 3
local rival = require("starter")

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
    blue:say(name .. ": Wait " .. names.player() .. "! Let's check out our Pokémon!")
    local p = assert(player:position())
    blue:walkTo(6, p.x > 6 and 11 or 10)
    blue:face(p.x > 6 and RIGHT or DOWN)
    blue:say("Come on, I'll take you on!")
    local outcome = blue:battle(trainerRow(), name, CLASS)
    restoreMusic()
    Q.say(name .. (outcome == G.OUTCOME_WIN and ": WHAT? Unbelievable! I picked the wrong Pokémon!"
        or ": Yeah! Am I great or what?"))
    approachPlayer()
    oak:say("Oak: Let me heal your Pokémon before you go.")
    healParty()
end

local function farewell()
    returnToDesk()
    blue:say(names.rival() .. ": Okay! I'll make my Pokémon fight to toughen it up!")
    blue:say(names.player() .. "! Gramps! Smell you later!")
    leaveLab()
end

Q.define {
    id = "blue", title = "Your first battle", requires = {"starter"},
    description = "Your rival wants to battle before you leave the lab.",
    start = {
        zone = 433, scene = challenge, onStarted = farewell,
        -- The entrance and exit share the same tiles.
        step = function(e) return e.z == 11 and e.x >= 6 and e.x <= 8 and e.dir == DOWN end,
    },
    objectives = {{id = "duel", kind = "scene", text = "Battle your rival", trainer = TRAINER, npc = blue}},
    read = function() return state.blueBattleCompleted and "REWARDED" or nil end,
    write = function() state.blueBattleCompleted = true end,
}
