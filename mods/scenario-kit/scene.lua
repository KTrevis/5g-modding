-- One scheduler per importing mod. The field consumes each direction
-- override once, so stop renewing it whenever native UI owns the pad.
local G, field = Mod.Game, Mod.Field
local S = {}
local scene
local inspector
if ... ~= "scenario_kit.scene" and Mod.HasLibrary and Mod.HasLibrary("campaign-debugger") then
    inspector = require("mods.campaign-debugger.inspector")(S)
    S.inspector = inspector
    S.explore = require("mods.campaign-debugger.exploration")(S)
end
local reason, pending = "load", true
local listeners, displays = {}, {}

-- Field UI renews its state even when a conversation owns the controls.
-- Callbacks only draw and must not yield or start a scene.
function S.onDisplay(callback) displays[#displays + 1] = callback end

function S.onReady(callback) listeners[#listeners + 1] = callback end
function S.hasLibrary(id)
    if Mod.HasLibrary then return Mod.HasLibrary(id) end
    for _, dependency in ipairs(Mod.Manifest.dependencies or {}) do
        if dependency == id then return true end
    end
    return false
end

function S.blocked() return false end
function S.active() return scene and scene.name end
function S.current() return scene end
function S.running()
    assert(scene and scene.thread == coroutine.running(), "expected a quest scene")
    return scene
end

function S.releaseActor(owner)
    owner = owner or scene
    local actor = owner.actor
    owner.actor = nil
    if actor then actor:Stop() end
end

-- Cleanup belongs to this run only. Callbacks run in reverse order and
-- must finish synchronously, including when a warp cancels the scene.
function S.onEnd(callback)
    assert(type(callback) == "function")
    local current = S.running()
    current.cleanup = current.cleanup or {}
    table.insert(current.cleanup, callback)
end

function S.cancel(cause)
    local old = scene
    if not old then return end
    scene = nil
    if inspector then inspector.event(cause or "cancel", old.name, old.label) end
    Mod.DeferReload(false)
    if Mod.SceneLock then Mod.SceneLock(false) end
    S.releaseActor(old)
    if old.cleanup then
        for n = #old.cleanup, 1, -1 do
            local job = coroutine.create(old.cleanup[n])
            local ok, err = coroutine.resume(job)
            if not ok then print("Scene cleanup failed: " .. tostring(err))
            elseif coroutine.status(job) ~= "dead" then
                coroutine.close(job)
                print("Scene cleanup cannot yield")
            end
        end
    end
    if old.thread == coroutine.running() then coroutine.yield() end
    coroutine.close(old.thread)
end

function S.hold(dir, spin)
    if spin then field.spin(dir) else G.HoldDirections(dir) end
end

function S.pause(label, dir, interactive, spin, keepControl)
    S.running()
    if scene.label ~= label then
        scene.label, scene.elapsed = label, 0
        if inspector then inspector.event("wait", label, scene.name) end
    end
    scene.elapsed = scene.elapsed + 1
    if inspector and scene.elapsed==600 and not interactive then
        inspector.event("stall", scene.name, label)
    end
    if not interactive and scene.elapsed % 1800 == 0 then
        error(("%s @%s: %s (%d ticks)"):format(scene.name, G.Zone(), label, scene.elapsed))
    end
    scene.interactive = interactive and not keepControl
    if not scene.interactive then S.hold(dir, spin) end
    coroutine.yield()
end

function S.ready(label, interactive, keepControl)
    S.running()
    while not G.FieldReady() do S.pause(label, nil, interactive, false, keepControl) end
    S.hold()
    scene.label = nil
end

-- An attached encounter is already in progress. Waiting for the field
-- before servicing its first turn would deadlock the battle.
function S.begin(name, script, attached, source)
    if scene or S.blocked() then
        if inspector then inspector.event("refused", name, scene and "active scene" or "storage") end
        return false
    end
    assert(type(script) == "function" and type(name) == "string")
    if Mod.SceneLock and not Mod.SceneLock(true) then
        if inspector then inspector.event("refused", name, "another mod owns the field") end
        return false
    end
    scene = {name = name, reportScript = script, interactive = attached, thread = coroutine.create(function()
        if not attached then S.ready("field") end
        script()
    end)}
    Mod.DeferReload(true)
    if inspector then inspector.event("scene", name, nil, source) end
    -- Take control on the trigger itself, before a held direction can
    -- queue the next tile and before the scheduler's first update.
    if not attached then S.hold() end
    return true
end

function S.run(name, script, source) return S.begin(name, script, false, source) end

Mod.On("menu.open", function() return scene ~= nil or S.blocked() end)
local function reset(cause)
    S.cancel("cancel")
    S.entered, reason = nil, cause
    if cause ~= "route" then pending = true end
end
Mod.On("game.new", function() reset("new") end)
Mod.On("save.load", function() reset("load") end)
Mod.On("map.warp", function() S.cancel() end)
local function enter(zone, prev)
    S.entered = zone
    if inspector then inspector.event("zone", tostring(zone)) end
    if S.enter then S.enter(zone, prev, reason) end
end
Mod.On("route.change", function(e)
    reset("route")
    if not S.blocked() then enter(e.zone, e.prev_zone) end
end)

local function resume()
    if not scene or (inspector and inspector.stopped()) then return end
    local current = scene
    -- A raw coroutine.yield also retains field control. Apply the default
    -- before resuming so scripted walking can override it for this tick.
    if not current.interactive then S.hold() end
    current.interactive = false
    local ok, err = coroutine.resume(current.thread)
    if current ~= scene then coroutine.close(current.thread) return end
    if not ok or coroutine.status(current.thread) == "dead" then S.cancel(ok and "finish" or "error") end
    if not ok then error(current.name .. ": " .. tostring(err)) end
end

local trainerName
local function update()
    if Mod.ReportContext then
        local p = G.FieldReady() and G.GetPlayer().position
        -- The local editor rejects comments that include the trainer name.
        if p and (pending or not trainerName) then trainerName = G.GetPlayer().name end
        local quest, flags
        if p and S.reportQuest then quest, flags = S.reportQuest() end
        Mod.ReportContext(G.Zone(), p and p.x, p and p.y, p and p.z,
            quest, not not p, trainerName, S.active(), scene and scene.reportScript, flags)
    end
    if inspector then inspector.tick() end
    if S.blocked() then return S.recover() end
    local zone = G.Zone()
    if G.FieldReady() then
        if S.entered and zone ~= S.entered then reset("route") end
        if pending then
            pending = false
            for _, fn in ipairs(listeners) do fn() end
        end
        if not S.entered then enter(zone) end
    end
    resume()
    if S.poll and G.FieldReady() then S.poll() end
    if S.idle and not scene and G.FieldReady() then S.idle(zone) end
    if S.entered == zone then
        for _, fn in ipairs(displays) do fn(zone) end
    end
end

field.Register(function(e) return S.hidden and S.hidden(e) or false end,
    function(e) return S.blocked() or S.interact and S.interact(e) or false end, update)

return S --[[@as ScenarioScene]]
