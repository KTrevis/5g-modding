local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local Q = require("mods.scenario-kit.quest")
local retry = require("scene_retry")(16)
local actors, Trainer, plateau = require("actors"), require("trainer"), require("plateau")
local league = require("league")

local members = {
    {
        name = "Lorelei", sprite = 113, class = 78,
        intro = "Ice sings just before it breaks. Listen closely. Can you hear it under your feet?",
        won = "You found the thin spot! Bruno's training hall is through that door.",
        after = "A frozen lake can look perfectly still. Always watch the current underneath.",
        party = {{87,54,47,62,58,156}, {91,53,75,131,128,62}, {80,54,12,93,55,133},
            {124,56,12,142,8,37}, {131,56,11,34,109,59}},
    },
    {
        name = "Bruno", sprite = 205, class = 79,
        intro = "Feel that tremor? My Onix is warming up. Plant your feet and show me your stance!",
        won = "I gave it everything. You held your ground! Agatha is waiting.",
        after = "Rest your hands. A steady grip helps when the lights go out.",
        party = {{95,53,5,88,21,99}, {107,55,51,7,8,9}, {106,55,7,24,26,136},
            {95,56,5,157,21,20}, {68,58,62,66,2,90}},
    },
    {
        name = "Agatha", sprite = 114, class = 80,
        intro = "Oak used to count every shadow in this room. He never caught the one behind him. Will you?",
        won = "Ha! You kept an eye on me all along. Go on, give Lance a fright!",
        after = "If you see Oak, tell him I still have the quicker Gengar.",
        party = {{94,56,26,95,138,109}, {42,56,39,44,109,17}, {93,55,26,101,95,138},
            {24,58,22,44,137,51}, {94,60,26,95,138,92}},
    },
    {
        name = "Lance", sprite = 207, class = 81,
        intro = "The gate has shut. My dragons can hear your heartbeat from here. Give them a reason to remember it!",
        won = "My dragons bow to you. You've beaten the Elite Four! One Trainer got here first. The Champion is just ahead.",
        after = "Take a breath before you go in. The Champion knows your team well.",
        party = {{130,58,22,56,82,63}, {148,56,61,86,21,63}, {148,56,61,35,97,63},
            {142,60,69,44,48,63}, {149,62,39,21,112,63}},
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
                mon[7] = mon[7] or 182 -- Protect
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
