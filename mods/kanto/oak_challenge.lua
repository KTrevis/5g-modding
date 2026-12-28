-- Professor Oak's challenge, once the eight Gym Leaders of the VS Seeker are
-- beaten. The first win adds a gold star to the Champion's diploma. He can be
-- fought again with the same team.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Trainer, team = require("trainer"), require("oak_team")
local classes, certificate = require("classes"), require("certificate")
local items = require("items")
local s = Q.data
local Oak = {}

local LEADERS = 0xff
local CALL = 1327 -- SEQ_ME_CALL, the Xtransceiver of Black.

-- True until the first win, once every Leader is beaten.
function Oak.waiting() return s.vsBeaten == LEADERS and not s.oakBeaten end

function Oak.invite()
    Q.reward(items.vsSeeker, "Incoming call", "Prof. Oak", CALL)
    Q.say("Oak: All eight Gym Leaders at full strength? I haven't been this excited in years! Come see me at my lab. Bring your best team!")
end

local function diploma(stamp)
    local name = G.GetPlayer().name
    if not name or name == "" then name = "Trainer" end
    return G.PixelScreen and certificate.show({title = "Kanto Champion Diploma", name = name,
        lines = {"For beating the 8 Gym Leaders", "and Professor Oak"}, signature = "Prof. Oak"}, true, stamp)
end

local function battle(oak)
    while not team(s.starterChoice1g) do
        s.starterChoice1g = Q.choose("Oak: Remind me, which Pokémon did you choose that day?",
            {"Bulbasaur", "Charmander", "Squirtle"})
    end
    Q.say("Oak: I was a serious Trainer once, you know. Don't go easy on an old man!")
    local won = Trainer.fight(oak, "Oak", classes.oak, team(s.starterChoice1g), {
        id = "vs-oak", ai = 7, moneyRate = 25, defeat = "Oak: Ah! So this is what your Pokédex could never tell me!",
        onDefeat = function()
            Q.player:heal()
            Q.say("Oak: I've still got it! Your Pokémon are rested. Come back whenever you like.")
        end,
    })
    if not won then return end
    if s.oakBeaten then
        return Q.say("Oak: You win again! I never get tired of watching you battle.")
    end
    s.oakBeaten = true
    Q.say("Oak: The day you picked your first partner, right here, I never imagined this. I'm proud of you!")
    Q.say("Oak: You deserve more than words. Here!")
    if diploma(true) then
        Q.say("Oak: That star is the only one I've ever given. Ask me if you want to see your diploma again.")
    else
        Q.say("You received the Kanto Champion Diploma, with Prof. Oak's gold star!")
    end
end

-- Returns true when the visit was about the challenge.
function Oak.talk(oak)
    if s.vsBeaten ~= LEADERS then return false end
    if not s.oakBeaten then
        if Q.ask("Oak: You beat all eight Gym Leaders at full strength! Would you battle me, too?") ~= 1 then
            Q.say("Oak: Take your time. I'll keep my Poké Balls close.")
            return false
        end
        battle(oak)
        return true
    end
    local choice = Q.choose("Oak: Good to see you! What can I do for you?", {"Battle", "Diploma", "Records"})
    if choice == 1 then battle(oak) return true end
    if choice == 2 then
        if not diploma() then Q.say("Your Kanto Champion Diploma bears Prof. Oak's gold star.") end
        return true
    end
    return choice ~= 3
end

return Oak
