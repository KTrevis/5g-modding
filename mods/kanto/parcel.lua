local Q = Mod.Quest()
local player, state = Q.player, Q.data
local chen = require("npcs").chen
local items = require("items")

Q.define {
    id = "parcel", title = "Une visite à Jadielle", requires = {"blue"},
    description = "Passe à la boutique du Centre Pokémon de Jadielle.",
    start = {
        zone = 439,
        step = function(e) return e.x == 9 and (e.z == 16 or e.z == 17) end,
        give = {item = items.parcel, title = "Colis de Chen", caption = "Objets rares", jingle = items.keyItemJingle},
        full = {"Vendeur : Ton sac est plein ! Reviens avec une place libre."},
        dialogue = {
            "Vendeur : Tu viens de Bourg Palette ? Tu connais le Professeur Chen, alors !",
            "Vendeur : Sa commande vient d'arriver. Tu pourrais la lui apporter ?",
        },
        after = {
            "Tu reçois le Colis de Chen !",
            "Vendeur : Rapporte-le au labo de Bourg Palette. La Route 1 est au sud de Jadielle.",
        },
    },
    objectives = {{id = "parcel", kind = "deliverItem", text = "Retourner voir Chen après la boutique", item = items.parcel}},
    turnIn = chen,
    remindWhen = Q.completed("starter"),
    missing = {"Chen : Je n'ai pas reçu le colis. Repasse me voir !"},
    incomplete = {"Chen : La Route 1 mène à Jadielle. Tu y trouveras une boutique dans le Centre Pokémon."},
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
