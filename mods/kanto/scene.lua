local G, state = Mod.Game, Mod.Session
local Scene = {}
local thread, ticket, answer

local function reset()
    Mod.DeferReload(false)
    thread, ticket, answer, state.activeScene = nil, nil, nil, nil
end

reset()
Mod.On("game.new", reset)
Mod.On("save.load", reset)
Mod.On("route.change", reset)
Mod.On("menu.open", function() return thread ~= nil end)
Mod.On("confirm.done", function(e)
    if ticket and e.ticket == ticket then answer = e.answer end
end)

function Scene.wait(direction)
    G.HoldDirections(direction)
    coroutine.yield()
end

function Scene.ready()
    while not G.FieldReady() do Scene.wait() end
    G.HoldDirections()
end

function Scene.run(name, script)
    if thread then return end
    Mod.DeferReload(true)
    state.activeScene = name
    thread = coroutine.create(function()
        Scene.ready()
        script()
    end)
end

function Scene.update()
    if not thread then return end
    local ok, err = coroutine.resume(thread)
    if not ok or coroutine.status(thread) == "dead" then reset() end
    if not ok then error(err) end
end

function Scene.message(text)
    assert(G.ShowMessage(text), "Message rejected")
    Scene.wait()
    Scene.ready()
end

function Scene.reward(sprite, title, caption, jingle)
    assert(G.ShowReward(sprite, title, caption, jingle), "Reward rejected")
    Scene.wait()
    Scene.ready()
end

function Scene.ask(text)
    answer = nil
    ticket = assert(G.Ask(text, 1))
    while answer == nil do
        if #G.ListNPCs() > 0 then G.HoldDirections() end
        coroutine.yield()
    end
    ticket = nil
    Scene.ready()
    return answer
end

function Scene.actor(name, object)
    while true do
        local actor, reason = G.ControlNPC(name, object)
        if reason ~= "busy" then return actor end
        Scene.wait()
    end
end

function Scene.walk(actor, steps)
    if #steps == 0 or not actor:Play(G.Move.sequence(steps)) then return end
    repeat
        Scene.wait()
        local info = actor:Inspect()
    until not info or info.state ~= "playing"
end

return Scene
