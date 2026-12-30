local player = Mod.Game.GetPlayer()
local action = args[1] or "get"
if action == "money" then
    if args[2] then
        local n = assert(math.tointeger(args[2]), "expected an integer")
        assert(n >= 0 and n <= 9999999, "money out of range")
        player.money = n
        assert(player.money == n, "money write failed")
    end
    return player.money
end
assert(action == "get", "player get | money [amount]")
return {name = player.name, zone = player.zone, position = player.position,
        badges = player.badges, money = player.money}
