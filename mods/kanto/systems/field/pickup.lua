local L = require("campaign.kanto_text")
local Q, actors, items = require("mods.scenario-kit.quest"), require("characters.actors"), require("data.items")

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
            return Q.say(opts.full or L("pickup.your_bag_is_full"))
        end
        Q.data[flag] = true
        if actor then actor:Despawn() end
        if opts.found then return opts.found(item, label) end
        local who = opts.named and Mod.Game.GetPlayer().name or L("pickup.you")
        local message = opts.message or (L("pickup.1_found_2", who, label))
        -- The single-screen overlay is not present in the DS layout.
        Q.say(message)
        if opts.key then
            Q.reward(item, opts.key.title, opts.key.location, items.keyItemJingle)
        else
            local title = opts.title or label:gsub("^an? ", "")
            Q.reward(item, title, opts.location or (opts.hidden and L("pickup.hidden_item") or L("pickup.added_to_the_bag")))
        end
    end
    if opts.hidden then
        Q.map(zone):onInteract(x, z, function() take() end, available)
    else
        actors.place {zone = zone, id = flag, sprite = 110, dir = 1, x = x, z = z,
            when = available, talk = take}
    end
end
