-- Bind to the caller's scene scheduler. No quest registry or persistent
-- state is needed, and cancelled scenes keep no pending battle callback.
local function orchestrate(S)
    local G, field = Mod.Game, Mod.Field
    local pause, ready = S.pause, S.ready
    local combat = {}

    -- An encounter may start while a field prompt is closing, even
    -- when this scheduler did not request the encounter.
    Mod.On("battle.start", function()
        local scene = S.current()
        if scene then scene.battleActive = true end
    end)

    Mod.On("battle.end", function(e)
        local scene = S.current()
        if scene then scene.battleActive = nil end
        if scene and scene.wild and e.wild == 1 then scene.outcome = e.outcome end
        if scene and scene.trainer and e.trainer_id and e.trainer_id[1] == scene.trainer then scene.outcome = e.outcome end
    end)

    local function waitWild(profile)
        local scene = S.running()
        scene.wild = true
        -- A rejected encounter can return to the field without battle.end.
        repeat
            pause("wild battle", nil, true)
            if profile and profile.turn then
                local choice = field.battleTurn()
                if choice and choice > 0 then field.battleTurn(choice, profile.turn(choice)) end
            end
        until scene.outcome or G.FieldReady()
        local outcome = scene.outcome
        scene.wild, scene.outcome = nil, nil
        ready("return from battle")
        return outcome
    end

    function combat.wildBattle(species, level, profile, music, traits)
        S.running()
        if S.exploring then return nil end
        if profile then
            if field.startBattle(species, level, profile, music, traits) ~= 1 then return nil end
            if profile.demo then
                -- Native demonstrations have no player battle result.
                pause("battle demonstration", nil, true)
                ready("battle demonstration", true)
                return true
            end
        elseif not G.StartWildBattle(species, level, music, traits) then return nil end
        return waitWild(profile)
    end

    -- Attach to a pending cast before the first turn. A missed bite returns nil.
    function combat.attachBattle(profile, onReturn)
        if S.active() or S.blocked() then return false end
        assert(onReturn == nil or type(onReturn) == "function")
        if not S.begin("attached-battle", function()
            local outcome = waitWild(profile)
            if onReturn then onReturn(outcome) end
        end, true) then return false end
        if field.attachBattle(profile) == 1 then return true end
        S.cancel()
        return false
    end

    function combat.trainer(trainer, name, class, music, rivals)
        local scene = S.running()
        -- No outcome: the campaign records neither a win nor a loss.
        if S.exploring then return nil end
        while not G.StartTrainerDuel(trainer, name, class, music, rivals) do pause("start battle") end
        scene.trainer = trainer
        while not scene.outcome do pause("battle " .. trainer, nil, true) end
        local outcome = scene.outcome
        scene.trainer, scene.outcome = nil, nil
        ready("return from battle")
        return outcome
    end
    return combat
end

return orchestrate --[[@as BattleOrchestrate]]
