local Economy = require("mods.shop-kit.economy")
-- Only a successful exit clears both counters. One empty counter records
-- a pending return and survives a field transition or a save reload.
local function visit(state, steps, balls)
    assert(steps ~= balls, "Safari steps and balls need distinct save fields")
    local ticket = {}
    function ticket.active()
        return (state[steps] or 0) > 0 and (state[balls] or 0) > 0
    end
    function ticket.expired()
        return not ticket.active() and ((state[steps] or 0) > 0 or (state[balls] or 0) > 0)
    end
    function ticket.clear()
        state[steps], state[balls] = 0, 0
    end
    function ticket.admit(price, budget, stock, enter)
        assert(math.type(price) == "integer" and price >= 0 and math.type(budget) == "integer"
            and budget > 0 and math.type(stock) == "integer" and stock > 0, "Invalid Safari ticket")
        if ticket.active() or ticket.expired() then return false end
        if not Economy.transaction(Economy.money, price, enter) then return false end
        state[steps], state[balls] = budget, stock
        return true
    end
    function ticket.step()
        if not ticket.active() then return false end
        state[steps] = state[steps] - 1
        return state[steps] > 0
    end
    return ticket
end

return visit --[[@as BuildSafariVisit]]
