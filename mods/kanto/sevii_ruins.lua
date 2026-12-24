local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Trainer, moves = require("actors"), require("trainer"), require("field_moves")
local fx, M = require("scene_fx"), require("mods.actors.patrol").Move
local s = Q.data

local function contest()
    local found = false
    for _, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 and mon.species == 214 then found = true break end
    end
    if not found then return Q.say("I study the horns of Heracross. Bring one in from Pattern Bush and I'll measure it!") end
    if Q.ask("May I measure your Heracross? Every new record earns a Nest Ball.") ~= 1 then return end
    local mon = Q.choosePokemon("Which Pokémon?", function(m)
        if m.isEgg == 0 then return m:Name() .. " Lv. " .. m.level end
    end)
    if not mon then return end
    if mon.species ~= 214 then return Q.say("I need a Heracross. Look for that huge forked horn!") end
    local size = 1200 + (mon.personality ~ (mon.personality >> 16)) % 601
    local record = s.heracrossRecord or 0
    Q.say("From its feet to the tip of its horn... " .. size .. " mm!")
    if size == record then return Q.say("That's an exact match for my record!") end
    if size < record then return Q.say("My record is " .. record .. " mm. This one falls just short.") end
    if not Q.player:receiveItem(8) then return Q.say("No room for a Nest Ball? Bring it back when you have space.") end
    s.heracrossRecord = size
    Q.say("A new record! I'll put it on the chart.")
    Q.reward(8, "Nest Ball", "Heracross contest")
end
actors.place {zone=862, id="heracross-judge", sprite=26, x=4, z=8, dir=1, talk=contest}
local function chart()
    Q.say(s.heracrossRecord and "Largest Heracross: " .. s.heracrossRecord .. " mm." or "A blank chart for measuring Heracross.")
end
Q.map(862):onInteract(9,2,chart)
Q.map(861):onInteract(9,2,chart) -- The town keeps a copy of the latest record.

-- Each channel has one permitted direction. The bit keeps the stone on
-- its own plate after leaving, even when the puzzle is only half done.
local function quake()
    local p = Q.player:position()
    local function strike(t)
        if t == 1 or t == 23 then
            G.PlaySound(1370)
            G.FocusCamera(p.x+1, p.z, 3)
        elseif t == 5 or t == 27 then
            G.FocusCamera(p.x-1, p.z, 4)
        elseif t == 10 or t == 32 then
            G.FocusCamera(p.x, p.z, 4)
        end
    end
    fx.run(42, strike)
    G.FollowPlayer()
    G.PlaySound(1369)
    Q.say("A deep rumble rolls out to sea. Something stirred in the seven chambers of Tanoby Ruins!")
end
local function stone(index, x, z, dx, dz, move)
    local flag = 1 << (index-1)
    local function done() return ((s.tanobyStones or 0) & flag) ~= 0 end
    local function settled() Q.say("The stone fits snugly into its socket.") end
    actors.place {zone=948, id="tanoby-seat-"..index, sprite=206, x=x+dx, z=z+dz, dir=1, when=done, talk=settled}
    actors.place {zone=948, id="tanoby-rock-"..index, sprite=206, x=x, z=z, dir=1,
        when=function() return not done() end, talk=function(actor)
            if done() then return settled() end
            local p = Q.player:position()
            if p.x ~= x-dx or p.z ~= z-dz then return Q.say("Push from inside the central aisle, toward the wall.") end
            if not moves.strength("Push this stone onto the switch with Strength?") then return end
            local ok, _, info = Q.walk(actor, {move(1)})
            if not ok or info.x ~= x+dx or info.z ~= z+dz then return end
            s.tanobyStones = (s.tanobyStones or 0) | flag
            if s.tanobyStones == 127 then return quake() end
            G.PlaySound(1370)
            Q.say("Click! The switch sank into the floor.")
        end}
end
stone(1,15,11,0,-1,M.up)
stone(2,13,12,-1,0,M.left)
stone(3,17,12,1,0,M.right)
stone(4,14,14,-1,0,M.left)
stone(5,16,14,1,0,M.right)
stone(6,14,16,-1,0,M.left)
stone(7,16,16,1,0,M.right)

Mod.On("encounter.wild", function(e)
    if e.zone >= 949 and e.zone <= 955 and s.tanobyStones ~= 127 then return true end
end)

local function bug(i, name, x, z, sprite, class, party, hello, after)
    Trainer.place {zone=888, id="patternTrainer"..i, x=x, z=z, dir=1, sight=2,
        sprite=sprite, class=class, name=name, party=party, before=hello, after=after}
end
bug(1,"Bethany",48,15,15,3,{{113,50,30,3,135,47}},
    "I packed a whole basket of eggs for this hike.", "Chansey likes to share hers with tired travelers.")
bug(2,"Allison",10,5,15,3,{{35,48,56,3,47,107},{35,48,56,118,60,107},{36,48,56,3,60,115}},
    "Watch the pattern of their steps.", "The biggest one leads the dance.")
bug(3,"Garret",51,6,11,2,{{214,49,62,31,280,30}},
    "I found a champion on this very tree!", "The judge on Water Path measures Heracross.")
bug(4,"Jonah",12,13,11,2,{{193,45,3,17,48,49},{15,45,68,41,31,97},{193,46,3,17,48,49},{15,47,68,41,31,97}},
    "Get ready for a whole swarm!", "I can tell them apart by the pitch of their buzz.")
bug(5,"Vance",37,23,11,2,{{48,48,14,93,79,141},{49,48,19,60,78,16}},
    "I followed a trail of sparkling dust.", "It leads right back to this clearing.")
bug(6,"Nash",32,5,11,2,{{70,47,34,75,35,79},{70,47,34,51,75,78},{71,49,34,75,51,79}},
    "Those leaves have teeth. Want to see?", "Nobody ever asks for a closer look.")
bug(7,"Cordell",52,20,11,2,{{83,48,51,163,17,14},{83,48,51,31,17,28}},
    "I sent them out for firewood.", "Both came back with leeks.")
bug(8,"Dalia",8,21,15,3,{{187,46,34,33,78,73},{187,47,34,33,79,73},{188,47,34,72,78,73},{188,48,34,72,79,73}},
    "One gust and my team will take off!", "I always carry a net on windy days.")
bug(9,"Joana",39,6,15,3,{{209,49,22,44,184,29}},
    "Don't let that scowl scare you.", "She just wants someone to play with.")
bug(10,"Riley",6,9,11,2,{{127,49,52,11,116,69},{214,50,62,31,280,30}},
    "Which is stronger, pincers or a horn?", "I think we'll call it a draw.")
bug(11,"Marcy",19,23,15,3,{{46,48,27,147,163,71},{46,48,27,78,163,71},{47,49,27,147,163,71}},
    "I collect mushrooms in the shade.", "These are already spoken for.")
bug(12,"Layton",30,19,64,74,{{28,48,8,163,28,91},{95,48,69,88,20,103},{28,48,8,89,163,14}},
    "Look at all these bare patches!", "I wonder what tunnels run beneath them.")
