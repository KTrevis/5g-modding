local Q, G = Mod.Quest(), Mod.Game
local state, player = Q.data, Q.player
local npcs = require("npcs")
local chen, blue = npcs.chen, npcs.blue
local TRAINER, CLASS = 1, 103
local DOWN, LEFT, RIGHT = 1, 2, 3
local rival = require("starter")

blue:visibleWhen(Q.notCompleted("blue"))

Mod.On("battle.trainer_mon", function(e)
    if Q.active() ~= "blue" or e.trainer_id ~= TRAINER then return end
    local mon = rival()
    e.species, e.level, e.ability = mon.id, 5, mon.ability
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
    -- Blue occupies (6,10) in the left lane. Keep Chen in the centre aisle.
    if p.x == 8 then
        chen:walkTo(7, p.z - 1)
        chen:walkTo(8, p.z - 1)
    else
        chen:walkTo(player)
    end
    chen:face(p.x < 7 and LEFT or DOWN)
end

local function returnToDesk()
    local pos = chen:position()
    if pos and pos.x > 7 then chen:walkTo(7, pos.z) end
    chen:walkTo(7, 3)
    chen:face(DOWN)
end

local function challenge()
    blue:say("Blue : Hé, attends !")
    local p = assert(player:position())
    blue:walkTo(6, p.x > 6 and 11 or 10)
    blue:face(p.x > 6 and RIGHT or DOWN)
    blue:say("Blue : Avant de partir, voyons un peu comment tu te débrouilles avec ton Pokémon !")
    Q.say("Allez, " .. rival().name .. " ! Montre-moi ce que tu sais faire !")
    local outcome = blue:battle(TRAINER, "Blue", CLASS)
    Q.say(outcome == G.OUTCOME_WIN and "Blue : Quoi ?! J'ai perdu ?! La prochaine fois, tu verras !"
        or "Blue : Et voilà ! La prochaine fois, je veux un vrai défi !")
    approachPlayer()
    chen:say("Chen : Quel premier combat ! Laissez-moi soigner vos Pokémon avant de partir.")
    player:heal()
end

local function farewell()
    chen:say("Chen : Et voilà ! Vos Pokémon sont en pleine forme.")
    returnToDesk()
    blue:say("Blue : Direction la Route 1 ! Le dernier à Jadielle a perdu !")
    leaveLab()
end

Q.define {
    id = "blue", title = "Premier duel", requires = {"starter"},
    description = "Blue te défie à la sortie du laboratoire.",
    start = {
        zone = 433, scene = challenge, onStarted = farewell,
        -- The entrance and exit share the same tiles.
        step = function(e) return e.z == 11 and e.x >= 6 and e.x <= 8 and e.dir == DOWN end,
    },
    objectives = {{id = "duel", kind = "scene", text = "Affronter Blue", trainer = TRAINER, npc = blue}},
    read = function() return state.blueBattleCompleted and "REWARDED" or nil end,
    write = function() state.blueBattleCompleted = true end,
}
