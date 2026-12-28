local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, Trainer, moves = require("actors"), require("trainer"), require("field_moves")
local fx, M = require("mods.visual-effects.field"), require("mods.actors.patrol").Move
local s = Q.data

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
-- The original seven starting positions and pressure plates, translated by (+8,+8).
-- Keep each boulder where it was pushed across saves within this visit.
local initial = {{15,14},{16,14},{16,17},{14,18},{16,18},{14,17},{14,14}}
local seats = {{15,10},{12,12},{18,12},{13,14},{17,14},{13,16},{17,16}}
local rocks, strength = {}, false
local function plate(x,z)
    for i,seat in ipairs(seats) do
        if x==seat[1] and z==seat[2] then return 1 << (i-1) end
    end
end
local function remember()
    local cells = {}
    for i,r in ipairs(rocks) do cells[i]=string.char(r.x,r.z) end
    s.tanobyLayout=table.concat(cells)
end
actors.onEnter(816,function()
    -- Leaving the cave resets a jammed puzzle. The seven occupied plates are permanent.
    if s.tanobyStones~=127 then s.tanobyStones=nil end
    s.tanobyLayout=nil
    strength=false
end)
actors.onEnter(948,function()
    strength=false
    local p=Q.player:position()
    if not p then return false end
    local legacy = not s.tanobyLayout and s.tanobyStones~=127 and s.tanobyStones~=nil
    for _,cell in ipairs(initial) do
        if p.x==cell[1] and p.z==cell[2] then legacy=true end
    end
    for i,r in ipairs(rocks) do
        if s.tanobyLayout then
            r.x,r.z=s.tanobyLayout:byte(i*2-1,i*2)
        elseif ((s.tanobyStones or 0) & (1 << (i-1)))~=0 then
            r.x,r.z=table.unpack(seats[i])
        elseif legacy then
            -- A pre-update save can put the player on a new starting tile.
            local x,z=table.unpack(seats[i])
            r.x,r.z=x+(x==15 and 0 or x<15 and 1 or -1), z+(x==15 and 1 or 0)
        else
            r.x,r.z=table.unpack(initial[i])
        end
    end
    remember()
end)
local function push(rock,actor)
    if plate(rock.x,rock.z) then return Q.say("The stone fits snugly into its socket.") end
    local p = Q.player:position()
    local dx,dz = rock.x-p.x,rock.z-p.z
    if math.abs(dx)+math.abs(dz)~=1 then return end
    local x,z = rock.x+dx,rock.z+dz
    if z>21 then return Q.say("Keep the way out clear.") end
    if not strength then
        if not moves.strength("Use Strength to move boulders until you leave the cave?") then return end
        strength=true
    end
    local step = dx==-1 and M.left or dx==1 and M.right or dz==-1 and M.up or M.down
    local ok,_,info = Q.walk(actor,{step(1)},120)
    if not ok or info.x~=x or info.z~=z then
        return Q.say("It won't budge that way. Leave and reenter the cave to reset the stones.")
    end
    rock.x,rock.z=x,z
    remember()
    local flag=plate(x,z)
    if flag then s.tanobyStones=(s.tanobyStones or 0) | flag end
    Q.player:walkTo(x-dx,z-dz)
    if s.tanobyStones==127 then return quake() end
    if flag then
        G.PlaySound(1370)
        Q.say("Click! The switch sank into the floor.")
    end
end
for i,cell in ipairs(initial) do
    local rock={zone=948,id="tanoby-rock-"..i,sprite=206,x=cell[1],z=cell[2],dir=1}
    rock.talk=function(actor) push(rock,actor) end
    rocks[i]=rock
    actors.place(rock)
end

Mod.On("encounter.wild", function(e)
    if e.zone >= 949 and e.zone <= 955 and s.tanobyStones ~= 127 then return true end
end)

local function bug(i, name, x, z, sprite, class, party, hello, after)
    Trainer.place {zone=888, id="patternTrainer"..i, x=x, z=z, dir=1, sight=2,
        sprite=sprite, class=class, name=name, party=party, before=hello, after=after}
end
bug(1,"Bethany",48,15,35,18,{{113,50,30,47,121,111,113}},
    "I packed a whole basket of eggs for this hike.", "Chansey likes to share hers with tired travelers.")
bug(2,"Allison",10,5,35,18,{{35,48,56,322,236,113,309}, {35,48,56,322,236,113,309}, {36,48,56,47,3,107,118}},
    "Watch the pattern of their steps.", "The biggest one leads the dance.")
bug(3,"Garret",51,6,11,2,{{214,49,62,280,68,36,179}},
    "I found a champion on this very tree!", "That horn can lift a whole log!")
bug(4,"Jonah",12,13,11,2,{{193,45,3,197,253,17,48}, {15,45,68,228,42,97,283}, {193,46,3,197,253,17,48}, {15,47,68,228,42,97,283}},
    "Get ready for a whole swarm!", "I can tell them apart by the pitch of their buzz.")
bug(5,"Vance",37,23,11,2,{{48,48,14,78,60,79,94}, {49,48,19,78,16,60,79}},
    "I followed a trail of sparkling dust.", "It leads right back to this clearing.")
bug(6,"Nash",32,5,11,2,{{70,47,34,78,51,230,75}, {70,47,34,78,51,230,75}, {71,49,34,22,79,230,75}},
    "Those leaves have teeth. Want to see?", "Nobody ever asks for a closer look.")
bug(7,"Cordell",52,20,11,2,{{83,48,51,14,97,163,206}, {83,48,51,14,97,163,206}},
    "I sent them out for firewood.", "Both came back with leeks.")
bug(8,"Dalia",8,21,15,3,{{187,46,34,79,73,178,72}, {187,47,34,79,73,178,72}, {188,47,34,79,73,178,72}, {188,48,34,79,73,178,72}},
    "One gust and my team will take off!", "I always carry a net on windy days.")
bug(9,"Joana",39,6,15,3,{{209,49,22,122,46,99,36}},
    "Don't let that scowl scare you.", "She just wants someone to play with.")
bug(10,"Riley",6,9,11,2,{{127,49,52,280,12,66,14}, {214,50,62,280,68,36,179}},
    "Which is stronger, pincers or a horn?", "I think we'll call it a draw.")
bug(11,"Marcy",19,23,15,3,{{46,48,27,147,163,74,202}, {46,48,27,147,163,74,202}, {47,49,27,141,147,163,74}},
    "I collect mushrooms in the shade.", "These are already spoken for.")
bug(12,"Layton",30,19,64,74,{{28,48,8,40,163,129,154}, {95,48,69,225,201,21,231}, {28,48,8,40,163,129,154}},
    "Look at all these bare patches!", "I wonder what tunnels run beneath them.")
