local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local state, potion = Q.data, require("data.items").potion

-- Older saves tracked either a single gift or a Potion balance.
local function contents()
    if not state.pcItems then
        return {[potion] = state.pcPotions or (state.bedroomPotion and 0 or 1)}
    end
    local items = {}
    for i = 1, #state.pcItems, 4 do
        local id, count = string.unpack("<I2I2", state.pcItems, i)
        items[id] = count
    end
    return items
end

local function save(items)
    local rows = {}
    for id, count in pairs(items) do
        if count > 0 then rows[#rows+1] = string.pack("<I2I2", id, count) end
    end
    table.sort(rows)
    state.pcItems, state.pcPotions = table.concat(rows), nil
end

local function selectItem(items, bag, deposit)
    local ids, labels = {}, {}
    -- ItemCount returns nil past the active mod's last item.
    for id = 1, 65535 do
        local owned = bag:Count(id)
        if owned == nil then break end
        local count = deposit and owned or (items[id] or 0)
        if count > 0 then
            local pocket = G.GetItem(id).pocket
            -- Machines and key items can be required for progression.
            if not deposit or (pocket ~= 2 and pocket ~= 4) then
                ids[#ids+1] = id
                labels[#labels+1] = L("item_pc.1_x_2", G.ItemName(id), count)
            end
        end
    end
    if #ids == 0 then
        Q.say(deposit and L("item_pc.there_is_nothing_you_can_deposit") or L("item_pc.there_is_nothing_stored"))
        return
    end
    local first = 1
    while true do
        local page = {}
        for i = first, math.min(first+7, #ids) do page[#page+1] = labels[i] end
        local last = #page
        if first+last <= #ids then page[#page+1] = L("item_pc.next_page") end
        if first > 1 then page[#page+1] = L("item_pc.previous_page") end
        local index = Q.choose(deposit and L("item_pc.your_bag") or L("item_pc.stored_items"), page)
        if not index then return end
        if index <= last then return ids[first+index-1] end
        first = first + (first + last <= #ids and index == last + 1 and 8 or -8)
    end
end

local function quantity(name, limit)
    if limit <= 1 then return limit end
    local n = 1
    while true do
        local options, changes = {L("item_pc.confirm"), L("item_pc.all")}, {}
        for _, step in ipairs({1, 10, 100, -1, -10, -100}) do
            if n+step > 0 and n+step <= limit then
                options[#options+1] = string.format("%+d", step)
                changes[#options] = step
            end
        end
        local i = Q.choose(name .. "   " .. n .. " / " .. limit, options)
        if not i or i == 1 then return i and n end
        if i == 2 then return limit end
        n = n + changes[i]
    end
end

return function()
    local action = Q.choose(L("item_pc.item_storage"), {L("item_pc.withdraw"), L("item_pc.deposit"), L("item_pc.pok_mon_storage"), L("item_pc.toss"), L("item_pc.log_off")})
    if not action or action == 5 then return end
    if action == 3 then
        if not Q.openPC() then Q.say(L("item_pc.the_pok_mon_storage_system_is")) end
        return
    end
    local items, bag = contents(), G.GetInventory()
    local id = selectItem(items, bag, action == 2)
    if not id then return end
    local stored, name = items[id] or 0, G.ItemName(id)
    local n = quantity(name, action == 2 and math.min(999-stored, bag:Count(id)) or stored)
    if not n then return end
    if n <= 0 then return Q.say(L("item_pc.there_is_no_room_for_more")) end
    local label = L("item_pc.1_x_2", name, n)
    if action == 4 and Q.ask(L("item_pc.permanently_toss_1", label)) ~= 1 then return end
    -- No yield between the Bag mutation and updating the quest save.
    if action == 2 then
        if not bag:Remove(id, n) then return Q.say(L("item_pc.check_your_bag_again")) end
        items[id] = stored + n
    else
        if action == 1 and not bag:Add(id, n) then return Q.say(L("item_pc.your_bag_is_full")) end
        items[id] = stored - n
        if id == potion then state.bedroomPotion = true end
    end
    save(items)
    Q.say(L(({[1]="item_pc.withdrew", [2]="item_pc.deposited", [4]="item_pc.tossed"})[action], label))
end
