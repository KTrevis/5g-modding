local L = require("campaign.kanto_text")
-- Only the first load of a pre-inventory save reconstructs possessions.
-- From then on the bag is authoritative, including for the ferry.
local Q, I = require("mods.scenario-kit.quest"), require("data.items")
local s, player = Q.data, Q.player
local M = {}
local names = {
    [I.meteorite]=L("sevii_items.meteorite"), [I.triPass]=L("sevii_items.tri_pass"), [I.rainbowPass]=L("sevii_items.rainbow_pass"),
    [I.ruby]=L("sevii_items.ruby"), [I.sapphire]=L("sevii_items.sapphire"),
    [I.mysticTicket]=L("sevii_items.mysticticket"), [I.auroraTicket]=L("sevii_items.auroraticket"),
}
function M.show(id)
    Q.reward(id,names[id],L("sevii_items.key_items"),I.keyItemJingle)
end
function M.give(id)
    if player:hasItem(id) then return true end
    if player:receiveItem(id) then return true end
    Q.say(L("sevii_items.theres_no_room_for_the_1", names[id]))
    return false
end

-- No dialogue or coroutine yield between removals, replacement and rollback.
function M.exchange(ids, replacement)
    for _,id in ipairs(ids) do
        if not player:hasItem(id) then
            Q.say(L("sevii_items.youll_need_to_bring_the_1", names[id]))
            return false
        end
    end
    local removed = 0
    for _,id in ipairs(ids) do
        if not player:handOverItem(id) then break end
        removed = removed + 1
    end
    if removed == #ids and (not replacement or player:hasItem(replacement)
        or player:receiveItem(replacement)) then return true end
    for i=1,removed do
        if not player:receiveItem(ids[i]) then s.seviiBagReady = nil end
    end
    Q.say(L("sevii_items.i_couldnt_complete_the_exchange_check"))
    return false
end

function M.migrate()
    if s.seviiBagReady then return true end
    local trip,stage = s.seviiTrip or 0,s.seviiNetwork or 0
    local function restore(id) return player:hasItem(id) or player:receiveItem(id) end
    if (trip > 0 or stage > 0) and not restore(stage >= 3 and I.rainbowPass or I.triPass) then return false end
    if trip == 1 and not restore(I.meteorite) then return false end
    if stage == 2 and not restore(I.ruby) then return false end
    if stage == 6 and not restore(I.sapphire) then return false end
    if s.mysticTicket and not restore(I.mysticTicket) then return false end
    if s.auroraTicket and not restore(I.auroraTicket) then return false end
    s.seviiBagReady = true
    return true
end
function M.hasPass()
    return player:hasItem(I.triPass) or player:hasItem(I.rainbowPass)
end
return M
