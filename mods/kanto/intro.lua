local Q, G = Mod.Quest(), Mod.Game
local npcs, player, M = require("npcs"), Q.player, G.Move
local met = Q.completed("intro")
local needsPartner = Q.notCompleted("starter")

npcs.chen:visibleWhen(met)
npcs.blue:onTalk(function()
    Q.say("Blue : Tu cherches mon grand-père ? Il est parti observer les Pokémon au nord du village.")
end, Q.notCompleted("intro"))

npcs.mom:onTalk(function()
    if needsPartner() then
        Q.say("Maman : Tu vas faire un tour ? Reste à Bourg Palette tant que tu n'as pas de Pokémon.")
    else
        Q.say("Maman : Vous avez fait du chemin, tous les deux ! Reposez-vous un peu.")
        player:heal()
    end
end)

-- The outdoor maps share world coordinates. Route 1 starts at the north
-- edge of town (z=256). Its first tall grass is at z=243 in both lanes.
local function guide(zone, x, z, dir)
    local spec = {id = "guide", zone = zone, sprite = 203, x = x, z = z, dir = dir}
    for _ = 1, 90 do
        local actor, why = G.SpawnNPC(spec)
        if why ~= "busy" then return actor end
        G.HoldDirections()
        coroutine.yield()
    end
end

local function waitForGuide(actor)
    for _ = 1, 600 do
        local pos = actor:Inspect()
        if not pos or pos.state ~= "playing" then return end
        G.HoldDirections()
        coroutine.yield()
    end
end

local function meet()
    local x = player:position().x
    Q.say("Chen : Attends ! Ne fais pas un pas de plus !")
    local chen = guide(429, x, 249, 0)
    if chen then
        chen:Play(M.sequence({M.up(4)}))
        waitForGuide(chen)
        -- Turn towards Chen while he blocks the tile behind the player.
        G.HoldDirections(1)
        coroutine.yield()
        G.HoldDirections()
    end
    Q.say("Chen : Tu vois les herbes qui bougent ? Un Pokémon sauvage peut en surgir à tout moment. Il te faut un partenaire !")
    Q.say("Chen : Viens avec moi au laboratoire. J'ai une idée.")

    if chen then chen:Play(M.sequence({M.down(10)})) end
    local arrived = player:walkTo(x, 254)
    if chen then chen:Despawn() end
    return arrived
end

local function backToTown()
    player:walkTo(player:position().x, 256)
end

Q.define {
    id = "intro", title = "Aux portes de Bourg Palette",
    description = "Explore le village et suis le chemin du nord.",
    start = {
        zone = 429, step = function(e) return e.z == 244 end,
        scene = meet, onStarted = backToTown,
    },
    objectives = {{id = "meet", kind = "scene", text = "Explorer la sortie nord"}},
    read = function() return Q.data.metChen and "REWARDED" or nil end,
    write = function() Q.data.metChen = true end,
}

-- Crossing the map boundary ends the route scene. Resume in the village.
Q.map(428):onEnter(function(from)
    if from ~= 429 or not met() or not needsPartner() then return end
    Q.run("escort", function()
        local x = player:position().x
        local chen = guide(428, x, 258, 1)
        if chen then chen:Play(M.sequence({M.down(11), M.right(86 - x)})) end
        local arrived = player:walkTo(x, 269) and player:walkTo(85, 269)
        if chen then waitForGuide(chen) chen:Despawn() end
        if not arrived then return end
        if player:walkTo(86, 269) then player:walkTo(86, 268) end
    end)
end)

-- A player who left the escort early still needs a partner to go north.
Q.map(429):onStep(function(e)
    if e.z == 244 and met() and needsPartner() then
        Q.run("return", backToTown)
    end
end)
