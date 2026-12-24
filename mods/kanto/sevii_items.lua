-- Only the first load of a pre-inventory save reconstructs possessions.
-- From then on the bag is authoritative, including for the ferry.
local Q, I = require("mods.scenario-kit.quest"), require("items")
local s, player = Q.data, Q.player
local M = {}
local names = {
    [I.meteorite]="Meteorite", [I.triPass]="Tri-Pass", [I.rainbowPass]="Rainbow Pass",
    [I.ruby]="Ruby", [I.sapphire]="Sapphire",
    [I.mysticTicket]="MysticTicket", [I.auroraTicket]="AuroraTicket",
}
function M.show(id)
    Q.reward(id,names[id],"Key Items",I.keyItemJingle)
end
function M.give(id)
    if player:hasItem(id) then return true end
    if player:receiveItem(id) then return true end
    Q.say("There's no room for the "..names[id]..". Make room in your Bag and try again.")
    return false
end

-- No dialogue or coroutine yield between removals, replacement and rollback.
function M.exchange(ids, replacement)
    for _,id in ipairs(ids) do
        if not player:hasItem(id) then
            Q.say("You'll need to bring the "..names[id]..".")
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
    Q.say("I couldn't complete the exchange. Check your Bag and try again.")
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
