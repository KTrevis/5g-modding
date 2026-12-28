local Q, actors, items = require("mods.scenario-kit.quest"), require("actors"), require("items")

-- Visible balls and hidden tiles share the same one-time inventory change.
return function(zone, flag, x, z, reward, defaultLabel, options)
    local opts = options or {}
    local function available()
        return not Q.data[flag] and (not opts.when or opts.when())
    end
    local function take(actor)
        if not available() then return end
        local item, label = reward, defaultLabel
        if type(reward) == "function" then item, label = reward() end
        if not (opts.key and Q.player:hasItem(item)) and not Q.player:receiveItem(item) then
            return Q.say(opts.full or "Your Bag is full.")
        end
        Q.data[flag] = true
        if actor then actor:Despawn() end
        if opts.found then return opts.found(item, label) end
        local who = opts.named and Mod.Game.GetPlayer().name or "You"
        local message = opts.message or (who .. " found " .. label .. "!")
        -- The single-screen overlay is not present in the DS layout.
        Q.say(message)
        if opts.key then
            Q.reward(item, opts.key.title, opts.key.location, items.keyItemJingle)
        else
            local title = opts.title or label:gsub("^an? ", "")
            Q.reward(item, title, opts.location or (opts.hidden and "Hidden item" or "Added to the Bag"))
        end
    end
    if opts.hidden then
        Q.map(zone):onInteract(x, z, function() take() end, available)
    else
        actors.place {zone = zone, id = flag, sprite = 110, dir = 1, x = x, z = z,
            when = available, talk = take}
    end
end
