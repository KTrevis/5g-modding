local Q = Mod.Quest()
local player, state = Q.player, Q.data
local chen = require("npcs").chen
local items = require("items")

Q.define {
    id = "parcel", title = "Le colis de Chen", requires = {"blue"},
    description = "Récupère la commande au Centre Pokémon de Jadielle et rapporte-la au labo de Bourg Palette.",
    start = {
        zone = 439,
        scene = function()
            Q.say("Vendeur : Hé ! Par ici, au comptoir !")
            local ok, why = player:walkTo(9, 16)
            return ok or why == "blocked"
        end,
        give = {item = items.parcel, title = "Colis de Chen", caption = "Objets rares", jingle = items.keyItemJingle},
        full = {"Vendeur : Ton sac est plein ! Reviens avec une place libre."},
        dialogue = {
            "Vendeur : C'est toi qui viens chercher la commande du Professeur Chen ?",
            "Vendeur : Tiens, elle vient d'arriver. Attention, c'est fragile !",
        },
        after = {
            "Tu reçois le Colis de Chen !",
            "Vendeur : Rapporte-le au labo de Bourg Palette. La Route 1 est au sud de Jadielle.",
        },
    },
    objectives = {{id = "parcel", kind = "deliverItem", text = "Remettre le colis à Chen", item = items.parcel}},
    turnIn = chen,
    remindWhen = Q.completed("starter"),
    missing = {"Chen : Je n'ai pas reçu le colis. Repasse me voir !"},
    incomplete = {"Chen : Suis la Route 1 vers le nord. Le vendeur du Centre Pokémon de Jadielle garde mon colis pour toi."},
    beforeTurnIn = function()
        local pos = player:position()
        if pos then chen:face(pos.x < 7 and 2 or pos.x > 7 and 3 or 1) end
    end,
    complete = {
        "Tu remets le colis au Prof. Chen.",
        "Chen : Ah, ma Poké Ball spéciale ! Merci. Dis-moi, tu as croisé beaucoup de Pokémon sur la Route 1 ?",
    },
    reward = {kind = "pokedex", title = "Pokédex de Kanto", caption = "Région de Kanto", jingle = items.keyItemJingle},
    failure = {"Chen : Le Pokédex n'est pas prêt. Reviens me voir un peu plus tard."},
    granted = {
        "Chen : J'aimerais que tu m'aides à recenser les différentes espèces de la région.",
        "Chen : Pour ça, j'ai conçu le Pokédex. Tiens, il est à toi !",
    },
    after = {
        "Tu reçois le Pokédex !",
        "Chen : Il enregistre les Pokémon que tu rencontres et captures.",
        "Chen : La prochaine fois que tu traverseras la Route 1, regarde quelles espèces tu as déjà rencontrées !",
    },
    read = function()
        if state.chenParcel == "carrying" then return "ACTIVE" end
        if state.chenParcel == "delivered" then return "REWARDED" end
    end,
    write = function(phase) state.chenParcel = phase == "ACTIVE" and "carrying" or "delivered" end,
}

-- Old saves only recorded "carrying". Repair the bag once the field is ready.
Q.onReady(function()
    if state.chenParcel == "carrying" and not player:hasItem(items.parcel) and not player:receiveItem(items.parcel) then
        state.chenParcel = nil
        Q.run("full", function() Q.say("Sac plein ! Repasse au Centre de Jadielle pour le colis.") end)
    end
end)
