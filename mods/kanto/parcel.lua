local G, state = Mod.Game, Mod.Session
local Scene = require("scene")
local PARCEL, KEY_ITEM_JINGLE = 627, 1303
local CENTER, LAB = 439, 433
local CHEN = 0
local UP, DOWN, LEFT, RIGHT = 0, 1, 2, 3
local COUNTER_X, COUNTER_Z = 9, 16

local bag = G.GetInventory()
local function ensureParcel()
    local count = bag:Count(PARCEL)
    return count and (count > 0 or bag:Add(PARCEL))
end

-- Saves from before the bag item existed only recorded "carrying".
local checkBag = true
Mod.On("save.load", function() checkBag = true end)

-- The seller stands at (11, 16), across the counter at x=10.
local function walkToCounter()
    local last, stalled = nil, 0
    while stalled < 90 do
        local pos = G.GetPlayer().position
        if not pos then return end
        if pos.x == COUNTER_X and pos.z == COUNTER_Z then return end
        if last and pos.x == last.x and pos.z == last.z then
            stalled = stalled + 1
        else
            stalled = 0
        end
        last = pos
        if pos.z ~= COUNTER_Z then
            Scene.wait(pos.z > COUNTER_Z and UP or DOWN)
        else
            Scene.wait(pos.x < COUNTER_X and RIGHT or LEFT)
        end
    end
    -- A blocked aisle must not lock input or prevent the handoff.
end

local function pickup()
    Scene.message("Vendeur : Hé ! Par ici, au comptoir !")
    walkToCounter()
    if not ensureParcel() then
        Scene.message("Vendeur : Ton sac est plein ! Reviens avec une place libre.")
        return
    end
    Scene.message("Vendeur : C'est toi qui viens chercher la commande du Professeur Chen ?")
    Scene.message("Vendeur : Tiens, elle vient d'arriver. Attention, c'est fragile !")
    state.chenParcel = "carrying"
    Scene.reward(PARCEL, "Colis de Chen", "Objets rares", KEY_ITEM_JINGLE)
    Scene.message("Tu reçois le Colis de Chen !")
    Scene.message("Vendeur : Rapporte-le au labo de Bourg Palette. La Route 1 est au sud de Jadielle.")
end

local function delivery()
    if not bag:Remove(PARCEL) then
        Scene.message("Chen : Je n'ai pas reçu le colis. Repasse me voir !")
        checkBag = true
        return
    end
    local player = G.GetPlayer().position
    local chen = G.ControlNPC("chen", CHEN)
    if chen and player then
        chen:Face(player.x < 7 and LEFT or player.x > 7 and RIGHT or DOWN)
        chen:Stop()
    end
    Scene.message("Tu remets le colis au Prof. Chen.")
    Scene.message("Chen : Ah, ma Poké Ball spéciale ! Merci. Dis-moi, tu as croisé beaucoup de Pokémon sur la Route 1 ?")
    -- The Unova regional Dex omits the Kanto starters.
    if not G.GivePokedex() or G.NationalDexSet() ~= 0 then
        checkBag = true
        Scene.message("Chen : Le Pokédex n'est pas prêt. Reviens me voir un peu plus tard.")
        return
    end
    Scene.message("Chen : J'aimerais que tu m'aides à recenser les différentes espèces de la région.")
    Scene.message("Chen : Pour ça, j'ai conçu le Pokédex. Tiens, il est à toi !")
    state.chenParcel = "delivered"
    Scene.reward("pokedex", "Pokédex", "Modèle national", KEY_ITEM_JINGLE)
    Scene.message("Tu reçois le Pokédex !")
    Scene.message("Chen : Il enregistre les Pokémon que tu rencontres et captures.")
    Scene.message("Chen : La prochaine fois que tu traverseras la Route 1, regarde quelles espèces tu as déjà rencontrées !")
end

Mod.On("route.change", function(e)
    if not state.blueBattleCompleted then return end
    -- Jadielle's shop shares the Pokémon Center with the nurse.
    if e.zone == CENTER and not state.chenParcel then
        Scene.run("pickup", pickup)
    end
end)

Mod.On("npc.talk", function(e)
    if e.zone ~= LAB or e.object_id ~= CHEN then return end
    if not (state.starterChoice1g or state.blueBattleCompleted) then return end
    if state.chenParcel == "delivered" then return end
    if state.activeScene then return true end
    if state.chenParcel == "carrying" then
        Scene.run("delivery", delivery)
    else
        Scene.run("reminder", function()
            Scene.message("Chen : Suis la Route 1 vers le nord. Le vendeur du Centre Pokémon de Jadielle garde mon colis pour toi.")
        end)
    end
    return true
end)

return function()
    if checkBag then
        if state.chenParcel ~= "carrying" then
            checkBag = false
        elseif G.FieldReady() then
            checkBag = false
            if not ensureParcel() then
                state.chenParcel = nil
                G.ShowMessage("Sac plein ! Repasse au Centre de Jadielle pour le colis.")
            end
        end
    end
end
