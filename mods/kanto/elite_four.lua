local World = require("mods.world-kit.world")
local classes = require("classes")
local Patrol = require("mods.actors.patrol")
local Q = require("mods.scenario-kit.quest")
local retry = require("scene_retry")(16)
local actors, Trainer, plateau = require("actors"), require("trainer"), require("plateau")
local league = require("league")

local members = {
    {
        name = "Lorelei", sprite = 12559, class = classes.lorelei,
        intro = "Ice sings just before it breaks. Listen closely. Can you hear it under your feet?",
        won = "You found the thin spot! Bruno's training hall is through that door.",
        after = "A frozen lake can look perfectly still. Always watch the current underneath.",
        party = {{87,52,47,58,57,258,219}, {91,51,75,191,182,258,291},
            {80,52,12,58,57,133,281}, {124,54,12,8,3,142,213},
            {131,54,11,109,58,57,34}},
    },
    {
        name = "Bruno", sprite = 12563, class = classes.bruno,
        intro = "Feel that tremor? My Onix is warming up. Plant your feet and show me your stance!",
        won = "I gave it everything. You held your ground! Agatha is waiting.",
        after = "Rest your hands. A steady grip helps when the lights go out.",
        party = {{95,51,69,89,317,231,46}, {107,53,51,327,183,317,68},
            {106,53,7,25,193,280,263}, {95,54,69,38,89,231,328},
            {68,56,62,238,339,184,317}},
    },
    {
        name = "Agatha", sprite = 12560, class = classes.agatha,
        intro = "Oak used to count every shadow in this room. He never caught the one behind him. Will you?",
        won = "Ha! You kept an eye on me all along. Go on, give Lance a fright!",
        after = "If you see Oak, tell him I still have the quicker Gengar.",
        party = {{94,54,26,325,109,92,104}, {42,54,39,109,305,314,44},
            {93,53,26,95,138,174,212}, {24,56,22,188,103,231,44},
            {94,58,26,247,188,95,171}},
    },
    {
        name = "Lance", sprite = 12564, class = classes.lance,
        intro = "The gate has shut. My dragons can hear your heartbeat from here. Give them a reason to remember it!",
        won = "My dragons bow to you. You've beaten the Elite Four! One Trainer got here first. The Champion is just ahead.",
        after = "Take a breath before you go in. The Champion knows your team well.",
        party = {{130,56,22,63,82,239,44}, {148,54,61,63,219,82,200},
            {148,54,61,63,219,86,200}, {142,58,69,63,246,17,184},
            {149,60,39,63,219,200,17}},
    },
}

for stage, member in ipairs(members) do
    local zone, id = 755 + stage, "league-" .. member.name
    local map = Q.map(zone)
    local exitZ, centerZ = 20, stage == 2 and 11 or 10
    local eligible, cleared, advance = league.round(stage)
    local function closed() return not cleared() end
    local function gates()
        return World.block(6, 4, closed())
            and World.block(6, exitZ, true)
    end
    local function speak(line) Q.say(member.name .. ": " .. line) end
    local function open()
        if World.block(6, 4, false, retry) then return true end
        Q.say("The north gate is stuck. Press A at the gate to try again.")
        return false
    end
    local function challenge(actor)
        if not closed() then
            if open() then speak(member.after) end
            return
        end
        if not eligible() then return plateau.returnToHall() end
        local party = member.party
        if Q.data.seviiComplete and Q.data.leagueChampion then
            speak("I've been training in the Sevii Islands. Let's see how you handle my new team!")
            party = {}
            for i, original in ipairs(member.party) do
                local mon = {table.unpack(original)}
                mon[2] = mon[2] + 10
                mon[7] = 182 -- Protect
                party[i] = mon
            end
        else
            speak(member.intro)
        end
        if not Trainer.fight(map:npc(actor:Inspect().object), member.name, member.class, party, {onDefeat = plateau.defeat}) then return end
        if not advance() then return plateau.returnToHall() end
        if open() then speak(member.won) end
    end
    actors.place {zone = zone, id = id, sprite = member.sprite, x = 6, z = centerZ, dir = 1, talk = challenge}
    actors.onEnter(zone, gates)
    map:onInteract(6, 4, function()
        if closed() then Q.say("The north gate opens only after a victory.") else open() end
    end)
    map:onStep(function(e)
        if league.idle() then return Q.run(id .. "-return", plateau.returnToHall) end
        if e.z == exitZ - 1 and e.x == 6 then
            Q.run(id .. "-lock", function()
                Q.say("The entrance is sealed. The only way through is north.")
                Q.player:walkTo(e.x, exitZ - 2)
            end)
        end
    end)
    map:onEnter(function()
        Q.run(id .. "-entry", function()
            if not eligible() and closed() then
                return plateau.returnToHall()
            end
            local p = Q.player:position()
            if p.z >= exitZ - 1 then
                Q.player:walkTo(6, centerZ + 3)
                if stage == 4 and closed() then
                    Q.player:walkTo(6, centerZ + 1)
                    local actor = Patrol.GetNPC(id)
                    if actor then challenge(actor) end
                end
            end
        end)
    end)
end
