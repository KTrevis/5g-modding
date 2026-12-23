local Economy = require("mods.shop-kit.economy")
local function build(dialogue)
    local G, Shop = Mod.Game, {items=Economy.items}

    local function validItem(item)
        return math.type(item) == "integer" and item > 0 and item <= 65535
    end

    local function check(offer)
        local amount = offer.count or 1
        assert(validItem(offer.item) and validItem(amount)
            and math.type(offer.price) == "integer" and offer.price >= 0 and offer.price <= 9999999,
            "invalid shop offer")
        return amount
    end

    function Shop.buy(offer, wallet)
        local amount = check(offer)
        return Economy.transaction(wallet or Economy.money, offer.price, function()
            return G.GetInventory():Add(offer.item, amount)
        end)
    end

    function Shop.open(prompt, offers, wallet)
        local labels, stock, rows = {}, {}, {}
        assert(#offers > 0, "empty shop")
        for i, offer in ipairs(offers) do
            local amount = check(offer)
            assert(type(offer.label) == "string" and #offer.label > 0, "invalid shop label")
            stock[i] = {item=offer.item, count=amount, price=offer.price}
            labels[i] = offer.label .. (amount > 1 and " x" .. amount or "") .. " - " .. offer.price
            if amount == 1 and offer.price >= 1 and offer.price <= 99999 then
                rows[#rows+1] = string.pack("<I2I4", offer.item, offer.price)
            end
        end
        if not wallet and dialogue.catalog and #rows == #stock and #rows <= 40 then
            local bag, before = G.GetInventory(), {}
            for i, offer in ipairs(stock) do before[i] = bag:Count(offer.item) end
            if not dialogue.catalog(table.concat(rows)) then return nil, "unavailable" end
            for i, offer in ipairs(stock) do
                if bag:Count(offer.item) > before[i] then return i end
            end
            return nil, "cancelled"
        end
        local index = dialogue.choose(prompt, labels)
        if not stock[index] then return nil, "cancelled" end
        local ok, reason = Shop.buy(stock[index], wallet)
        if ok then return index end
        return nil, reason
    end

    function Shop.counter(spec)
        return function()
            local index, why = Shop.open(spec.prompt, spec.offers, spec.wallet)
            if index then dialogue.say(spec.success)
            elseif why == "funds" then dialogue.say(spec.funds)
            elseif why ~= "cancelled" then dialogue.say(spec.failed) end
        end
    end
    return Shop
end

return build --[[@as BuildShopKit]]
