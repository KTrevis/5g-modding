-- No menus or scene runtime. Wallet operations are synchronous and always
-- read the current balance, including after a save switch or a failed write.
local Economy = {}
local function amount(n)
    return math.type(n) == "integer" and n >= 0
end

Economy.money = {
    balance = function() return Mod.Game.Money() end,
    set = function(n) return amount(n) and n <= 9999999 and Mod.Game.MoneySet(n) == 0 end,
}

function Economy.currency(state, key, limit)
    assert(type(key) == "string" and key ~= "", "missing currency key")
    assert(limit == nil or amount(limit), "invalid currency limit")
    return {
        balance = function() return state[key] or 0 end,
        set = function(n)
            if not amount(n) or (limit and n > limit) then return false end
            state[key] = n
            return true
        end,
    }
end

function Economy.items(item)
    assert(amount(item) and item > 0 and item <= 65535, "invalid item currency")
    return {
        balance = function() return Mod.Game.GetInventory():Count(item) end,
        set = function(value)
            if not amount(value) then return false end
            local bag = Mod.Game.GetInventory()
            local delta = value - bag:Count(item)
            if delta < 0 then return bag:Remove(item, -delta) end
            return delta == 0 or bag:Add(item, delta)
        end,
    }
end

-- Sandbox callbacks cannot use pcall. Never resume a suspended payment.
local function sync(fn, ...)
    local task = coroutine.create(fn)
    local ok, result, why = coroutine.resume(task, ...)
    if coroutine.status(task) ~= "dead" then
        coroutine.close(task)
        return false, "interrupted"
    end
    if not ok then
        print("Transaction failed: " .. tostring(result))
        return false, "error"
    end
    return result, why
end

local function write(wallet, before, value)
    if before == value then return true end
    if sync(wallet.set, value) and wallet.balance() == value then return true end
    if wallet.balance() ~= before then
        assert(sync(wallet.set, before) and wallet.balance() == before, "wallet restore failed")
    end
    return false
end

function Economy.credit(wallet, n)
    assert(amount(n), "invalid credit")
    local balance = wallet.balance()
    if not amount(balance) or n > math.maxinteger - balance then return false end
    return write(wallet, balance, balance + n)
end

function Economy.transaction(wallet, price, deliver)
    assert(amount(price) and type(deliver) == "function", "invalid transaction")
    local balance = wallet.balance()
    if not amount(balance) then return false, "unavailable" end
    if balance < price then return false, "funds" end
    local due = balance - price
    if not write(wallet, balance, due) then return false, "payment" end
    local result, reason = sync(deliver)
    if result then return result end
    assert(write(wallet, due, balance), "shop refund failed")
    return false, reason or "inventory"
end

function Economy.exchange(wallet, price, destination, n)
    assert(wallet ~= destination and amount(n) and n > 0, "invalid currency exchange")
    return Economy.transaction(wallet, price, function()
        if Economy.credit(destination, n) then return true end
        return false, "capacity"
    end)
end

return Economy --[[@as ShopEconomy]]
