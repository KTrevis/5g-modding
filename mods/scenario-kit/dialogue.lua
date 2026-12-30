local vendored = ... == "scenario_kit.dialogue"
local S = vendored and require("scenario_kit.scene") or require("mods.scenario-kit.scene")
---@cast S ScenarioScheduler
local G, field = Mod.Game, Mod.Field
local pause, ready = S.pause, S.ready
local D = {}

Mod.On("confirm.done", function(e)
    local scene = S.current()
    if scene and scene.ticket and scene.ticket == e.ticket then scene.answer = e.answer end
end)

function D.say(text)
    if Mod.ReportAction then Mod.ReportAction(1) end
    assert(G.ShowMessage(text), "message rejected")
    pause("message")
    ready("message", true, true)
end

function D.ask(text)
    if Mod.ReportAction then Mod.ReportAction(2) end
    local scene = S.running()
    scene.ticket = assert(G.Ask(text, 1), "choice rejected")
    while scene.answer == nil do pause("choice " .. scene.ticket, nil, true) end
    local answer = scene.answer
    scene.ticket, scene.answer = nil, nil
    ready("choice closed")
    return answer
end

function D.choose(prompt, options, cursor)
    if Mod.ReportAction then Mod.ReportAction(3) end
    S.running()
    local ticket = assert(G.Choose(prompt, options, cursor), "menu rejected")
    local index
    repeat
        pause("menu " .. ticket, nil, true)
        index = G.TakeChoice(ticket)
    until index ~= nil
    ready("menu closed")
    if index > 0 then return index end
    return nil
end

Mod.On("text_input.done", function(e)
    local scene = S.current()
    if not scene or scene.inputTicket ~= e.ticket then return end
    scene.inputTicket = nil
    if e.cancelled == 0 then
        local chars = {}
        for i = 1, e.count do
            local unit = e.units[i]
            if unit >= 0xd800 and unit <= 0xdfff then unit = 0xfffd end
            chars[i] = utf8.char(unit)
        end
        scene.inputText = table.concat(chars)
    end
end)

function D.textInput(title, limit, kind)
    if Mod.ReportAction then Mod.ReportAction(4) end
    local scene = S.running()
    scene.inputTicket = assert(G.TextInput(title, limit, kind), "text input rejected")
    while scene.inputTicket do
        -- NameIn starts after several quiet field frames. Only the
        -- keyboard should get directions once its event is running.
        if G.FieldReady() then S.hold() end
        pause("text input", nil, true)
    end
    local value = scene.inputText
    scene.inputText = nil
    ready("text input closed")
    return value
end

if field then
    function field.waitTrade()
        local scene = S.current()
        if scene and scene.thread == coroutine.running() then
            pause("trade", nil, true)
            ready("trade", true)
        end
    end
end

function D.dexPage(species)
    local previous, tick = 3, 0
    while true do
        local held = field.dexPage(species, tick)
        if not held or (tick >= 16 and held & ~previous & 3 ~= 0) then return end
        previous, tick = held, math.min(16, tick + 1)
        pause("dex", nil, true)
    end
end

function D.choosePokemon(prompt, label, box)
    if Mod.ReportAction then Mod.ReportAction(5) end
    local members
    if box then members = G.GetBox(box) else members = G.GetParty() end
    if not members then return nil, "unavailable" end
    local labels, slots = {}, {}
    for slot = 1, box and 30 or 6 do
        local mon = members[slot]
        if mon then
            local text = label(mon, slot)
            if text then
                labels[#labels+1], slots[#slots+1] = text, slot
            end
        end
    end
    if #slots == 0 then return nil, "empty" end
    if not box and field and field.selectParty then
        if field.selectParty(1) ~= 1 then return nil, "unavailable" end
        pause("party", nil, true)
        ready("party", true)
        local slot = field.selectParty(0)
        if slot == 0 then return nil, "cancelled" end
        local mon = G.GetPartyMember(slot)
        if not mon or not label(mon, slot) then return nil, "stale" end
        return mon, slot
    end
    local index = D.choose(prompt, labels)
    if not index then return nil, "cancelled" end
    local slot = slots[index]
    if not members[slot]:IsValid() then return nil, "stale" end
    return members[slot], slot
end

if field and field.catalog then
    function D.catalog(rows)
        S.running()
        if field.catalog(rows) ~= 1 then return false end
        pause("shop", nil, true)
        ready("shop", true)
        return true
    end
end

-- Existing Q.shop call sites use the same implementation as Shop.open.
if not vendored and S.hasLibrary("shop-kit") then
    D.shop = require("mods.shop-kit.shop")(D).open
end

function D.openShop(mode)
    S.running()
    if not G.OpenShop(mode) then return false end
    pause("shop", nil, true)
    ready("shop", true)
    return true
end

function D.openPC()
    S.running()
    if not G.OpenPC() then return false end
    pause("PC", nil, true)
    ready("PC", true)
    return true
end

function D.starter()
    while not G.OpenStarterCase() do pause("open starter case") end
    local choice
    repeat
        pause("starter choice", nil, true)
        choice = G.TakeStarterChoice()
    until choice
    ready("starter closed")
    return choice
end

function D.reward(sprite, title, caption, jingle)
    assert(G.ShowReward(sprite, title, caption, jingle), "reward rejected")
    pause("reward")
    ready("reward")
end

return D --[[@as ScenarioDialogue]]
