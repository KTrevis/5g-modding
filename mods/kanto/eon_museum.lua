local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, eon = require("actors"), require("eon_config")
local lighting = require("field_lighting")
local kit = require("mods.cutscene-kit.cutscene")
local state, player = Q.data, Q.player

local function resonance()
    local p = player:position()
    lighting.shot(p.x, p.z, 1, function(_, _, glow)
        kit.animate(72, function(t)
            if t == 36 then G.PlayCry(381) end
            local pulse = math.sin(math.pi * t / 72)
            glow(0x84e8ff, 4, 12 + math.floor(25 * pulse), math.floor(215 * pulse), 0, -6)
        end)
    end)
end

local Trainer, classes = require("trainer"), require("classes")
local team = {
    -- Species, level, ability, four moves and optional held item.
    {227,65,5,191,413,211,18},           -- Skarmory
    {344,66,26,414,94,58,115},           -- Claydol
    {306,66,69,457,89,231,38},           -- Aggron
    {346,67,21,202,246,105,92},          -- Cradily
    {348,67,4,404,157,401,14},           -- Armaldo
    {376,70,29,309,428,89,418,item=158}, -- Metagross
}

local function challenge(actor)
    if state.beatSteven then
        return Q.say("Steven: My Metagross is still puzzling over that last battle. Four brains, and you outsmarted them all!")
    end
    if Q.ask("Steven: Latios chose you. Care to face my team from Hoenn?") ~= 1 then
        return Q.say("Steven: Take your time. I could spend all day looking at these fossils.")
    end
    local npc = Q.map(444):npc(actor:Inspect().object)
    if Trainer.fight(npc, "Steven", classes.steven, team, {
        id="museum-steven", ai=7, moneyRate=25,
        defeat="You've brought out a brilliance I've never seen before!",
    }) then
        state.beatSteven = true
        Q.say("Steven: That settles it. The finest discovery I made in Kanto was meeting you.")
    end
end

local function identify(actor)
    if state.eonCaught then return challenge(actor) end
    if state.eonIdentified then
        return Q.say("Steven: Latios is waiting outside the museum. Go on, take the Soul Dew with you!")
    end
    if not player:hasItem(eon.stone) then
        return Q.say("Steven: Bring me the Enigma Stone. I'd like to see it under this light.")
    end
    Q.say("Steven: Hold it up to the light. See that blue speck inside?")
    Q.say("Steven: The shell is flaking off the Enigma Stone...")
    -- Keep the stone until the Bag accepts the reward. Do not yield mid-exchange.
    if not player:receiveItem(eon.dew) then
        return Q.say("Steven: Make some room in your Bag. I'll let you hold on to the stone for now.")
    end
    if not player:handOverItem(eon.stone) then
        player:handOverItem(eon.dew)
        return Q.say("Steven: Let me take another look at that stone.")
    end
    state.eonIdentified = true
    Q.reward(eon.dew, "Soul Dew", "Added to the Bag")
    resonance()
    Q.say("Steven: That cry came from outside! It's Latios!")
    Q.say("Steven: The Soul Dew holds the spirit of an Eon Pokémon. I think Latios heard it calling.")
end

actors.place {
    zone = 444, id = "museum-steven", sprite = eon.steven, x = 14, z = 9, dir = 3,
    when = function() return state.eonIntro end,
    talk = identify,
}

require("legendary") {
    zone = 443, id = "pewter-latios", sprite = eon.latios, x = 40, z = 35,
    species = 381, level = 65, flag = "eonCaught",
    unlocked = function() return state.eonIdentified end,
    prompt = "Latios glides closer. Challenge Latios?",
    intro = function() G.PlayCry(381) end,
}
