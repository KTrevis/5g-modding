local G, Field = Mod.Game, Mod.Field
local levels = require("levels")
local encounters = require("encounters")
local rolls = require("rolls")
local view = require("view")
local tracker = Mod.HasLibrary("ui-kit") and require("mods.ui-kit.chain")

local ITEM = 676
Mod.Publish("navdex.item", tostring(ITEM))
-- Saves keep this code for the Y button, so it must never change.
local SHORTCUT = 200
Mod.ExportTable("item_shortcuts", {[SHORTCUT]=ITEM})
Mod.ExportTable("item_codes", {[ITEM]=SHORTCUT})

local POKEDEX = 0x962 -- event flag of the menu's Pokédex button
local KEY = {A=1, B=2, right=16, left=32, up=64, down=128, R=256, L=512, X=1024, Y=2048}
local RUNNING, CYCLING = 1, 2
local TOO_FAR = 16
local NO_SPOT = {grass="No tall grass nearby", darkGrass="No dark grass nearby",
    surf="Surf on the water first", fishing="No water nearby", floor="No room to search here"}

local mode          -- nil, "panel", "rewards", "hunt", "fled", "battle", "result"
local ui, hunt, spot, gained, note
local timer, held, repeats, wanted, ready = 0, 0, 0, false, 0
local size = {width=640, height=360, top=0}
local locked, loaded, moving = false, false, false

local function unlock()
    if locked then
        Mod.SceneLock(false)
        locked = false
    end
end

-- Forget the search without a word: another zone, save or scene took over.
local function reset()
    if mode == "hunt" then G.StopWildSpot() end
    Mod.Publish("navdex.search", nil)
    Mod.Publish("navdex.spot", nil)
    Mod.Publish("navdex.target", nil)
    Mod.Publish("navdex.battle", nil)
    mode, ui, spot, gained, wanted = nil, nil, nil, nil, false
    unlock()
end

-- take: nothing to own the pad, true to leave it to the player, or key names.
local function show(draw, take)
    local p = G.FieldPanel()
    draw(p)
    local input = p:show(take)
    if input then size = input end
    return input
end

-- Newly pressed keys, with the arrows repeating while they are held.
local function pressed(buttons)
    local edge = buttons & ~held
    local arrows = buttons & 240
    repeats = arrows ~= 0 and arrows == held & 240 and repeats + 1 or 0
    if repeats > 20 and repeats % 5 == 0 then edge = edge | arrows end
    held = buttons
    return edge
end

local function restore(fresh)
    reset()
    hunt = nil
    loaded = levels.decode(fresh and "" or Mod.Storage.Load() or "?")
    if not loaded then print("NavDex: unreadable save data, search levels are paused") end
    ready = 0
end
Mod.On("game.new", function() restore(true) end)
Mod.On("save.load", function() restore(false) end)
Mod.On("save.begin", function() if loaded then assert(Mod.Storage.Store(levels.encode())) end end)
Mod.On("route.change", function() if mode ~= "battle" then reset() end end)
Mod.On("map.warp", function() reset() end)

Mod.OnFieldItem(function(e)
    if e.item ~= ITEM then return end
    if mode == "hunt" then return true end
    wanted = true
    return true
end)

local function open(last)
    if not loaded or not Mod.SceneLock(true) then return end
    locked = true
    ui = {area=encounters.read(), tab=1, cursor=1}
    -- Never expose unseen species through cells, totals or cursor positions.
    for _, tab in ipairs(ui.area.tabs) do
        local visible = {}
        for _, entry in ipairs(tab.entries) do
            if view.status(entry) then visible[#visible+1] = entry end
        end
        tab.entries = visible
    end
    -- Come back to the Pokémon of the last search when it lives here.
    for t, tab in ipairs(last and ui.area.tabs or {}) do
        for i, entry in ipairs(tab.entries) do
            if entry.species == last.species and entry.form == last.form and tab.id == last.method then
                ui.tab, ui.cursor = t, i
            end
        end
    end
    mode, held, repeats = "panel", 0xffff, 0
end

local function start(tab, entry)
    if G.DexCaught(entry.species) ~= 1 then return "Obtain this Pokémon first" end
    if tab.terrain == "fishing" and not tab.rod then return "You need a fishing rod" end
    local x, z, sound = G.StartWildSpot(tab.terrain, 3, 8)
    if not x then x, z, sound = G.StartWildSpot(tab.terrain, 1, 12) end
    if not x then return NO_SPOT[tab.terrain] end
    hunt = rolls.create(entry, encounters.level(entry))
    if tracker then hunt.chain = tracker.search(hunt.species, hunt.search) end
    hunt.method, hunt.owner, hunt.entry, hunt.tab = tab.id, tab.owner, entry, tab
    spot = {x=x, z=z, zone=G.Zone(), sound=sound}
    G.PlayCry(entry.species)
    Mod.Publish("navdex.search", tostring(spot.zone))
    Mod.Publish("navdex.spot", ("%d %d %d"):format(spot.zone, x, z))
    mode, timer, ui = "hunt", 0, nil
    unlock()
end

local function flee()
    G.StopWildSpot()
    Mod.Publish("navdex.search", nil)
    Mod.Publish("navdex.spot", nil)
    mode, timer, spot, held = "fled", 0, nil, 0xffff
end

local function begin()
    G.StopWildSpot()
    Mod.Publish("navdex.search", nil)
    Mod.Publish("navdex.spot", nil)
    spot = nil
    Mod.Publish("navdex.target", tostring(hunt.species))
    if hunt.owner then
        -- The campaign that owns this zone starts its own kind of battle.
        Mod.Publish("navdex.battle", rolls.encode(hunt, G.Zone()))
    elseif not G.StartWildBattle(hunt.species, hunt.level, nil, hunt.traits) then
        Mod.Publish("navdex.target", nil)
        mode = nil
        return
    end
    mode, timer = "battle", 0
end

Mod.On("battle.start", function(e)
    if mode == "hunt" then reset() return end
    if mode ~= "battle" or e.wild ~= 1 or gained then return end
    Mod.Publish("navdex.target", nil)
    Mod.Publish("navdex.battle", nil)
    local level, reward = levels.gain(hunt.species)
    gained = {level=level, reward=reward}
end)

local function step(e)
    if mode ~= "hunt" or timer < 20 then return end
    if e.zone ~= spot.zone then return reset() end
    local distance = math.abs(e.x - spot.x) + math.abs(e.z - spot.z)
    if distance <= (hunt.tab.terrain == "fishing" and 1 or 0) then
        hunt.arrived = true
    elseif distance > TOO_FAR or (moving and (e.mode == RUNNING or e.mode == CYCLING)) then
        flee()
    end
end

-- Cancel half of ordinary encounters on the way. Once reached, the target wins.
Mod.On("encounter.wild", function()
    if mode == "hunt" and (hunt.arrived or math.random(2) == 1) then return true end
end)

local last
Mod.On("player.step", function(e)
    moving = last ~= nil and (last.x ~= e.x or last.z ~= e.z)
    last = {x=e.x, z=e.z}
    step(e)
end)

local function closed()
    mode, ui = nil, nil
    -- Keep the closing key away from the player until it is released.
    if held ~= 0 then mode = "release" else unlock() end
end

local function move(keys)
    local columns = view.layout(size).columns
    local entries = ui.area.tabs[ui.tab].entries
    if keys & KEY.right ~= 0 and ui.cursor < #entries then ui.cursor = ui.cursor + 1 end
    if keys & KEY.left ~= 0 and ui.cursor > 1 then ui.cursor = ui.cursor - 1 end
    if keys & KEY.down ~= 0 then
        local rows, row = (#entries - 1)//columns, (ui.cursor - 1)//columns
        if row < rows then ui.cursor = math.min(#entries, ui.cursor + columns) end
    end
    if keys & KEY.up ~= 0 and ui.cursor > columns then ui.cursor = ui.cursor - columns end
end

local function panel()
    local input = show(function(p) view.panel(p, size, ui) end)
    if not input then return closed() end
    local keys, tabs = pressed(input.buttons), ui.area.tabs
    if keys & KEY.B ~= 0 then return closed() end
    if #tabs == 0 then return end
    local before = ui.tab * 1000 + ui.cursor
    if #tabs > 1 and keys & KEY.R ~= 0 then ui.tab, ui.cursor = ui.tab % #tabs + 1, 1 end
    if #tabs > 1 and keys & KEY.L ~= 0 then ui.tab, ui.cursor = (ui.tab - 2) % #tabs + 1, 1 end
    if input.hit and tabs[input.hit - view.TAB] then
        ui.tab, ui.cursor = input.hit - view.TAB, 1
    elseif input.hit and input.hit > view.CELL then
        ui.cursor = input.hit - view.CELL
    end
    if input.wheel ~= 0 then keys = keys | (input.wheel > 0 and KEY.up or KEY.down) end
    move(keys)
    if before ~= ui.tab * 1000 + ui.cursor then ui.message = nil end
    local entry = tabs[ui.tab].entries[ui.cursor]
    if not entry or view.status(entry) ~= "caught" then return end
    if keys & KEY.X ~= 0 or input.hit == view.REWARDS then mode = "rewards" return end
    if keys & KEY.A ~= 0 then
        local problem = start(tabs[ui.tab], entry)
        if problem then ui.message = problem end
    end
end

local function rewards()
    local entry = ui.area.tabs[ui.tab].entries[ui.cursor]
    local input = show(function(p) view.rewards(p, size, entry) end)
    if not input then return closed() end
    if pressed(input.buttons) & (KEY.B | KEY.X) ~= 0 then mode = "panel" end
end

-- Hand the item over once the Pokédex works, between two scenes.
local function receive()
    if not G.FieldReady() or not Field.playerIdle() or G.Flag(POKEDEX) ~= 1 then
        ready = 0
        return
    end
    ready = ready + 1
    if ready < 30 then return end
    ready = 0
    local count = G.ItemCount(ITEM)
    if not count or count < 0 then return end
    if count > 0 then
        levels.give()
        ready = -1
        return
    end
    -- A campaign can reserve the handover while the player is in its scene area.
    for _, packet in ipairs(Mod.Published("navdex.handover")) do
        if tonumber(packet.data) == G.Zone() then ready = 0 return end
    end
    if not Mod.SceneLock(true) then return end
    Mod.SceneLock(false)
    if G.ItemAdd(ITEM, 1) ~= 0 then ready = 0 return end
    if not levels.given() then G.ShowReward(ITEM, "NavDex", "Key Items") end
    levels.give()
    ready = -1
end

local handlers = {panel=panel, rewards=rewards}

function handlers.release()
    local input = show(function(p) p:fill(0, 0, 1, 1, 0, 0) end)
    if input and input.buttons ~= 0 then return end
    mode = nil
    unlock()
end

function handlers.hunt()
    timer = timer + 1
    local active, x, y = G.WildSpotActive()
    if not active then return flee() end
    if hunt.arrived and G.FieldReady() and Field.playerIdle() then return begin() end
    if not G.FieldReady() then return end
    if timer % 90 == 60 and (spot.sound or 0) > 0 then G.PlaySound(spot.sound) end
    show(function(p)
        if x then view.spot(p, size, x, y, timer) end
        view.banner(p, size, hunt)
    end, true)
end

function handlers.fled()
    timer = timer + 1
    if timer > 300 or not G.FieldReady() then mode = nil return end
    local input = show(function(p) view.banner(p, size, hunt, true) end, {"Y"})
    if input and pressed(input.buttons) & KEY.Y ~= 0 then
        note = start(hunt.tab, hunt.entry)
        if note then mode, timer = "note", 0 end
    end
end

function handlers.note()
    timer = timer + 1
    if timer > 90 or not G.FieldReady() then mode = nil return end
    show(function(p) view.note(p, size, note) end, true)
end

function handlers.battle()
    timer = timer + 1
    if gained then
        if G.FieldReady() then
            if tracker then
                gained.chain = tracker.search(hunt.species, gained.level)
                for _, packet in ipairs(Mod.Published("chain.result")) do
                    if packet.source == "shiny-chain" and packet.data == "broken" then gained.chain = "broken" end
                end
            end
            mode, timer = "result", 0
        end
    elseif timer > 300 and G.FieldReady() then
        Mod.Publish("navdex.target", nil)
        Mod.Publish("navdex.battle", nil)
        mode = nil
    end
end

function handlers.result()
    timer = timer + 1
    if timer > (gained.reward and 240 or 150) or not G.FieldReady() then
        mode, gained = nil, nil
        return
    end
    show(function(p) view.result(p, size, hunt, gained.level, gained.reward, gained.chain) end, true)
end

local function update()
    if not loaded then return end
    if mode and handlers[mode] then return handlers[mode]() end
    if wanted then
        if G.FieldReady() then wanted = false open(hunt) end
    elseif ready >= 0 then receive() end
end

-- Keep the passive HUD off the shared panel through hunts, retries and results.
local panelActive = false
Mod.OnFrame(function()
    update()
    if panelActive ~= (mode ~= nil) then
        panelActive = mode ~= nil
        Mod.Publish("navdex.panel", panelActive and "1" or nil)
    end
end)

if not loaded then restore(false) end
