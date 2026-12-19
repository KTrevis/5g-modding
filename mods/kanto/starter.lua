local Q, G = Mod.Quest(), Mod.Game
local state, player = Q.data, Q.player
local npcs = require("npcs")
local chen, blue = npcs.chen, npcs.blue
local starters = {
    { id = 1, name = "Bulbizarre", ability = 65, moves = {33, 45} },
    { id = 4, name = "Salamèche", ability = 66, moves = {10, 45} },
    { id = 7, name = "Carapuce", ability = 67, moves = {33, 39} },
}

local function rival()
    return starters[state.starterChoice1g % 3 + 1]
end

Mod.On("starter.choices", function(e)
    if Q.active() ~= "starter" then return end
    for i, mon in ipairs(starters) do e.species[i] = mon.id end
end)

local function full()
    chen:say("Chen : Ton équipe est complète. Libère une place et reviens !")
end

local function starter()
    if G.PartyCount() >= 6 then full() return false end
    blue:say("Blue : Enfin ! Je croyais que tu allais dormir toute la journée !")
    chen:say("Chen : Venez tous les deux. J'ai quelque chose pour vous.")
    local pos = assert(player:position())
    if pos.x == 6 then assert(player:walkTo(7, pos.z)) end
    if pos.z > 5 then assert(player:walkTo(math.max(7, pos.x), 5)) end
    chen:say("Chen : Dans cette mallette, il y a trois Pokémon.")
    blue:say("Blue : Vas-y, choisis en premier. Je sais déjà qui je vais prendre !")
    chen:say("Chen : Avec qui veux-tu partir à l'aventure ?")
    local choice = Q.starter()
    local mon = starters[choice]
    if not G.AddPartyMember(mon.id, 5) then full() return false end
    return choice
end

local function briefing()
    local mon = starters[state.starterChoice1g]
    Q.say(mon.name .. " rejoint ton équipe !")
    blue:say("Blue : Alors moi, je prends " .. rival().name .. " !")
    chen:say("Chen : Maintenant que " .. mon.name .. " est avec toi, tu peux traverser les hautes herbes de la Route 1.")
    chen:say("Chen : Pour votre première sortie ensemble, j'ai une mission pour vous. Un colis m'attend au Centre Pokémon de Jadielle.")
    chen:say("Chen : Suis la Route 1 vers le nord. Demande le colis au vendeur du Centre et rapporte-le-moi au labo.")
    blue:say("Blue : Moi aussi, je vais à Jadielle ! Je veux voir quels Pokémon vivent sur la Route 1.")
end

Q.define {
    id = "starter", title = "Le premier Pokémon",
    description = "Le Professeur Chen t'attend au laboratoire de Bourg Palette.",
    start = {zone = 433, scene = starter, onStarted = briefing},
    objectives = {{id = "choose", kind = "chooseStarter", text = "Choisir un Pokémon", npc = chen}},
    read = function() return (state.starterChoice1g or state.blueBattleCompleted) and "REWARDED" or nil end,
    write = function(_, choice) state.starterChoice1g = choice end,
}

return rival
