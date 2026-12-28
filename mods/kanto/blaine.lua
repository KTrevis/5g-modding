local slidingGate = require("sliding_gate")
local classes = require("classes")
local World = require("mods.world-kit.world")
local Patrol = require("mods.actors.patrol")
local region = require("region")
local registry = require("mods.regions.registry")
local Q = require("mods.scenario-kit.quest")
local state, gym, actors = Q.data, Q.map(739), require("actors")
local Trainer, items = require("trainer"), require("items")
local VOLCANO, TM38 = 6, 365 -- Native Fire Blast

local P = require("mods.progression-kit.progression")
local unlocked = P.define("cinnabar.gym", {{label="Find the Secret Key", test=function()
    return Q.player:hasItem(items.secretKey)
end}})
local function gymLocked() return not unlocked() end
actors.onEnter(726, function()
    return World.block(55, 394, gymLocked())
end)
Q.map(726):onInteract(55, 394, function()
    Q.say("The Gym is locked. The keyhole bears the same crest as the old mansion.")
end, gymLocked)

actors.place {id = "cinnabarGuide", zone = 739, sprite = 12554, x = 18, z = 27, dir = 1,
    talk = function()
        if state.beatBlaine then return Q.say("I could hear Blaine laughing all the way down here!") end
        Q.say("Check the terminal beside each gate. Get the answer right and you can skip a battle.")
        Q.say("Miss one and the Trainer takes over. You can also challenge them directly.")
    end}
local function plaque()
    Q.say("Cinnabar Island Gym. Leader: Blaine. Specialty: Fire Pokémon.")
    if state.beatBlaine then Q.say("Your name is etched into the brass beside your rival's!") end
end
gym:onInteract(12, 28, plaque)
gym:onInteract(18, 28, plaque)

local function growlithe(lv) return {58, lv, 18, 44, 52, 36} end
local function vulpix(lv) return {37, lv, 18, 52, 98, 109} end
local function ponyta(lv) return {77, lv, 50, 52, 23, 39} end
local function rapidash(lv) return {78, lv, 50, 83, 23, 36} end
local function ninetales(lv) return {38, lv, 18, 52, 98, 83} end

-- Trainer zero is an optional challenger. Each other Trainer controls one gate.
local function station(i, name, party, before, after, question, answer)
    local flag, gate = "beatCinnabarTrainer" .. i, "cinnabarGate" .. i
    local left, z = i % 2 == 1, i == 0 and 26 or 30 - 4 * i
    local open
    local function unlock()
        open()
        Q.say("Gate " .. i .. " slides open!")
    end
    local function challenge(actor)
        if not state[flag] and not state.beatBlaine then
            Q.say(name .. ": " .. before)
            if not Trainer.fight(gym:npc(actor:Inspect().object), name, left and 57 or 52, party, {id = flag}) then return end
            state[flag] = true
            if question and not state[gate] then unlock() end
        end
        Q.say(name .. ": " .. after)
    end
    actors.place {id = flag, zone = 739, x = left and 12 or 18, z = z,
        sprite = left and 61 or 73, dir = 1, talk = challenge}
    if not question then return end
    open = slidingGate {
        key=gate, zone=739, x=15, z=z-1, cleared="beatBlaine",
        panels={{15.5,z-.375,-1.25,0}}, reader={16,z-1},
        inspect = function()
            local choice = Q.choose(question, {"Yes", "No"})
            if not choice then return end
            if choice == answer then
                Q.say("Correct!")
                unlock()
            else
                Q.say("Wrong! " .. name .. " steps in for a battle!")
                challenge(Patrol.GetNPC(flag))
            end
        end}
end

station(0, "Avery", {vulpix(36), vulpix(36), ninetales(36)},
    "Can you count all those tails before they move?", "Fifteen? Try again. Each Vulpix has six!")
station(1, "Quinn", {growlithe(36), vulpix(36), ninetales(36)},
    "I used to pick locks. Now I set the questions.", "That first one takes two steps.",
    "Can a Caterpie eventually become a Butterfree?", 1)
station(2, "Erik", {ponyta(34), {4, 34, 66, 52, 10, 43}, vulpix(34), growlithe(34)},
    "My team keeps the lab warm all winter.", "Eight Badges fit in a Kanto case.",
    "Does Kanto issue nine different Gym Badges?", 2)
station(3, "Ramon", {ponyta(41)},
    "See those hoofprints? That's my starting line!", "Two evolutions take Poliwag to Poliwrath.",
    "Does Poliwag evolve three times to reach Poliwrath?", 2)
station(4, "Derek", {rapidash(41)},
    "My stopwatch broke trying to time Rapidash.", "Ground types can shrug off a Thunderbolt.",
    "Can Thunderbolt hit an ordinary Diglett?", 2)
station(5, "Dusty", {vulpix(37), growlithe(37)},
    "Two flames never flicker quite the same way.", "How you train makes a difference.",
    "Can two Vulpix at the same level have different stats?", 1)
station(6, "Zac", {growlithe(37), vulpix(37)},
    "Blaine let me write the last question.", "He made me cross out my invented move.",
    "Is Tombstoner a real Pokémon move?", 2)

actors.place {id = "blaine", zone = 739, x = 15, z = 3, dir = 1, sprite = 12557,
    when = require("vs_seeker").home(7), talk = function(actor)
    if not state.beatBlaine then
        Q.say("Blaine: Six clicks! I can tell when a challenger is coming without looking up.")
        Q.say("Blaine: One last question. What burns hotter than a volcano? Show me your answer!")
        if not Trainer.fight(gym:npc(actor:Inspect().object), "Blaine", classes.blaine, {
            growlithe(42), ponyta(40), rapidash(42), {59, 47, 22, 126, 36, 44},
        }) then return end
        state.beatBlaine = true
        Q.say("Blaine: Ha! That look in your eyes when Arcanine came out. There's my answer!")
    end
    local granted, received = registry.receiveBadge(region, VOLCANO)
    if not granted then return Q.say("Blaine: Come talk to me again for your Badge.") end
    if received then
        Q.say("You received the Volcano Badge!")
    end
    if state.gotTM38 then return Q.say("Blaine: Keep that fire alive all the way to the League!") end
    if not Q.player:hasItem(TM38) and not Q.player:receiveItem(TM38) then
        return Q.say("Blaine: Make room in your Bag. I'll keep your TM safe.")
    end
    state.gotTM38 = true
    Q.reward(TM38, "TM38", "Fire Blast", items.keyItemJingle)
    Q.say("You received TM38, Fire Blast!")
    Q.say("Blaine: Watch the flames spread into five points. That's my signature!")
end}
