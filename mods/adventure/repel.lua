-- Offer another Repel as soon as the current one wears off.
local Q, scene, G = require("mods.scenario-kit.quest"), require("mods.scenario-kit.scene"), Mod.Game
local kinds = {{item=79, steps=100}, {item=76, steps=200}, {item=77, steps=250}}
local USE_SOUND = 0x7CD

-- The save keeps the remaining steps, not the item. The highest count seen
-- identifies it. After a reload midway, this can pick a weaker kind.
local function choose(peak)
    local worn, stronger, weaker
    for _, kind in ipairs(kinds) do
        local held = Q.player:hasItem(kind.item)
        if kind.steps >= peak and not worn then
            worn = kind.item
            if held then return worn, true end
        end
        if held then
            if worn then stronger = stronger or kind.item else weaker = weaker or kind.item end
        end
    end
    return stronger or weaker
end

local function register(prompt)
    local peak = 0
    -- Another save has its own counter. Never carry a Repel across.
    Q.onReady(function() peak = 0 end)
    -- Mod.OnFrame holds a single callback, which the campaign may need.
    scene.onDisplay(function()
        -- The native "wore off" message keeps the field busy until it closes.
        if Q.active() or not G.FieldReady() then return end
        local steps = G.RepelSteps()
        if not steps then return end
        if steps > 0 then
            peak = math.max(peak, steps)
            return
        end
        if peak == 0 then return end
        local item, same = choose(peak)
        peak = 0
        if not item then return end
        Q.run("repel", function()
            local name = G.ItemName(item)
            local question = prompt and prompt(same, name)
            name = name or "Repel"
            if Q.ask(question or (same and "Use another " .. name .. "?" or "Use a " .. name .. " instead?")) ~= 1 then return end
            if G.UseRepel(item) then G.PlaySound(USE_SOUND) end
        end)
    end)
end

return register --[[@as RegisterRepel]]
