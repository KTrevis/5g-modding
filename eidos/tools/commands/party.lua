local game = Mod.Game
local function slot(i)
    return assert(math.tointeger(args[i]), "expected a slot number")
end
local function inspect(mon, i)
    return {slot = i, species = mon.species, level = mon.level, hp = mon.hp,
            maxHp = mon.maxHp, item = mon.item, ability = mon.ability,
            moves = {mon.move1, mon.move2, mon.move3, mon.move4}}
end
local action = args[1] or "list"
if action == "set" or action == "get" or action == "deposit" then
    local i = slot(2)
    local mon = assert(game.GetPartyMember(i), "empty party slot")
    if action == "deposit" then
        assert(game.PartyCount() > 1, "cannot deposit last member")
        assert(mon:ToBox(args[3] and slot(3)), "cannot deposit")
    else
        if action == "set" then
            local field, n = args[3], assert(math.tointeger(args[4]), "expected an integer")
            local max = {level = 100, hp = mon.maxHp, friendship = 255, item = 65535}
            assert(max[field] and n >= (field == "level" and 1 or 0) and n <= max[field],
                   "invalid field or value")
            if field == "item" and n > 0 then assert(game.GetItem(n), "invalid item") end
            mon[field] = n
            assert(mon[field] == n, "write failed")
        end
        return inspect(mon, i)
    end
elseif action == "add" then
    local level = slot(3)
    assert(level >= 1 and level <= 100 and game.AddPartyMember(slot(2), level), "cannot add member")
elseif action == "withdraw" then
    local mon = assert(game.GetBoxMember(slot(2), slot(3)), "empty box slot")
    assert(mon:Withdraw(), "cannot withdraw")
elseif action == "heal" then
    for _, mon in ipairs(game.GetParty()) do mon.hp = mon.maxHp end
else
    assert(action == "list", "party list|get|set|add|withdraw|deposit|heal")
end
local result = {}
for i, mon in ipairs(game.GetParty()) do result[i] = inspect(mon, i) end
return result
