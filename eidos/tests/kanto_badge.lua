-- Installed by kanto_badge.py only in its disposable campaign VM.
local G, items = Mod.Game, assert(Mod.Loaded["data.items"])
local combat = assert(Mod.Loaded["mods.scenario-kit.combat"])
local Q = assert(Mod.Loaded["mods.scenario-kit.quest"])
local S = assert(Mod.Loaded["mods.scenario-kit.scene"])
assert(not Mod.Session.badgeTest and not S.exploring)
-- Keep the profile key alongside the runtime ID assigned to each copy.
local profiles, copyTrainer = {}, G.CopyTrainer
function G.CopyTrainer(name, source, slots, lines, intro, key)
    local row = copyTrainer(name, source, slots, lines, intro, key)
    assert(row >= 616, "Expected a new trainer after Black's 616 records")
    profiles[row] = key
    return row
end
local fights = {}
S.skipWild = true
function combat.trainer(row, name, class)
    S.running()
    local outcome = Mod.Session.nextLoss and G.OUTCOME_LOSS or G.OUTCOME_WIN
    Mod.Session.nextLoss = nil
    fights[#fights+1] = {row=row, profile=profiles[row], name=name, class=class, loss=outcome==G.OUTCOME_LOSS}
    return outcome
end

-- Floor encounters registered before this fixture retain the original
-- wildBattle function. Decline its native start as well as grass rolls.
G.StartWildBattle = function() return false end
function Q.wildBattle(species)
    S.running()
    if species == 105 or species == 143 then
        fights[#fights+1] = {species=species, loss=false}
        return G.OUTCOME_WIN
    end
    return G.OUTCOME_FLED
end

function Mod.Session.badgeTest(full)
    local ready, s = G.FieldReady(), Q.data
    local p = ready and G.GetPlayer().position or nil
    local scene = S.current()
    return {zone=G.Zone(), x=p and p.x, z=p and p.z, dir=p and G.GetPlayerFacing(),
        scene=Q.active(), waiting=scene and scene.label, fights=full and fights or nil,
        firstFight=fights[1], lastFight=fights[#fights], fightCount=#fights,
        oak=s.metChen, starter=s.starterChoice1g, blue=s.blueBattleCompleted,
        parcel=s.chenParcel, brock=s.beatBrock, prize=s.gotTM34,
        badge=G.BadgeHas(0), badges=s.kantoBadges, tm=G.GetInventory():Count(items.tm34),
        parcels=G.GetInventory():Count(items.parcel),
        party=G.PartyCount()}
end
return Mod.Session.badgeTest()
