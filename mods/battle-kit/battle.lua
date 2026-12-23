-- Profile factories run in the campaign's VM. Each interactive encounter
-- owns its counter and turn closure, including a cast that never gets a bite.
local battle = {stay = 0, player = 1, opponent = 2, hidden = 1, reveal = 2}

local function integer(value, low, high)
    assert(math.type(value) == "integer" and value >= low and value <= high, "invalid battle value")
    return value
end

function battle.text(key, fallback)
    local value = Mod.GetString and Mod.GetString(key)
    if not value or value == "" or value == key then value = fallback end
    assert(#value <= 127 and not value:find("\0", 1, true), "invalid battle text: " .. key)
    return value
end

local function validate(p, interactive)
    local mask = integer(p.mask or 0, 0, 2)
    assert(not p.demo or mask == 0 and not p.commands, "demonstrations cannot use a mask or menu")
    assert(not p.trainer or interactive or p.demo, "trainer requires an interactive menu or demo")
    assert(not p.instructor or p.demo and p.trainer, "unexpected instructor skin")
    if p.trainer then integer(p.releaseFrame, 1, 599) end
    if p.demo and p.trainer then
        integer(p.frames, p.releaseFrame + 1, 600)
        integer(p.ball, 1, 16)
    end
    if mask == battle.reveal then integer(p.frames, 1, 600) end
    if mask ~= 0 or p.demo and p.trainer then assert(p.intro, "missing opening messages") end
    if not p.commands then
        assert(not interactive and mask ~= battle.hidden, "expected a command menu")
        return
    end
    assert(p.status and #p.commands == 4, "expected a status and four commands")
    local exit = false
    for _, command in ipairs(p.commands) do
        integer(command.ball or 0, 0, 16)
        integer(command.cost or 0, 0, 255)
        if integer(command.escape or 0, 0, 2) ~= 0 then exit = true end
        if command.icon and command.icon ~= 0 then
            assert(p.trainer, "a projectile requires a trainer")
            integer(p.flightFrames, 1, 600)
            integer(p.throwFrames, p.releaseFrame + p.flightFrames, 600)
        end
    end
    assert(interactive or exit, "scripted menu has no exit")
end

function battle.profile(spec)
    validate(spec, spec.turn ~= nil)
    return spec
end

function battle.menu(spec)
    validate(spec, true)
    return function(stock, resolve)
        local remaining = integer(stock or 0, 0, 255)
        local profile = {}
        for key, value in pairs(spec) do profile[key] = value end
        profile.stockCount = remaining
        function profile.turn(choice)
            local command = spec.commands[integer(choice, 1, 4)]
            local result = resolve(choice, remaining)
            remaining = integer(result.stock or math.max(0, remaining - (command.cost or 0)), 0, 255)
            local ball = integer(result.ball or command.ball or 0, 0, 16)
            local escape = integer(result.escape or command.escape or battle.stay, 0, 2)
            assert(not result.caught or ball > 0, "capture without a ball")
            return {caught = not not result.caught, shakes = integer(result.shakes or 0, 0, 3),
                    state = integer(result.state or 0, 0, 3), stock = remaining, ball = ball, escape = escape}
        end
        return profile
    end
end

return battle --[[@as BattleKit]]
