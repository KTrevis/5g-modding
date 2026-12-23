local vendored = ... == "scenario_kit.persistence"
local codec = vendored and require("scenario_kit.codec") or require("mods.scenario-kit.codec")

-- Attach save handling only to a manager that needs persistent state.
local function install(Q, S)
    local G, setStorageBlocked = Mod.Game, Mod.Storage.SetBlocked
    local encode, decode = codec.encode, codec.decode
    -- One save payload per mod. Keep the table identity across save switches.
    local stateFields, storageError, retryTicket, retryDelay
    local function blocked() return storageError ~= nil end
    local resets, beforeSave = {}, {}
    function Q.onReset(fn) resets[#resets+1] = fn end
    function Q.onBeforeSave(fn) beforeSave[#beforeSave+1] = fn end

    function Q.state(spec)
        assert(not Q.data, "quest state already declared")
        assert((spec.decode == nil) == (spec.encode == nil), "provide both quest codecs")
        assert(not spec.migrate or (type(spec.migrate) == "function" and not spec.decode),
            "migrate requires the default quest codec")
        stateFields = spec.fields
        local data = Mod.Session
        Q.data = data
        local function read(bytes)
            local values
            if spec.decode then values = spec.decode(bytes)
            elseif spec.migrate and bytes ~= "" and bytes:sub(1, 2) ~= "Q1" then
                values = spec.migrate(bytes)
            else values = decode(spec.fields, bytes) end
            for key, kind in pairs(spec.fields) do
                local value = values[key]
                assert(value == nil or type(value) == kind, "invalid quest field " .. key)
            end
            return values
        end
        local function restore(fresh)
            -- Throw away the previous session before decoding, including on
            -- errors. An unreadable file moved aside by the host must not turn
            -- into a blank quest on the next retry.
            local retry = blocked()
            retryTicket, retryDelay = nil, 0
            data._questLoaded = false
            for key in pairs(spec.fields) do data[key] = nil end
            local bytes = fresh and "" or Mod.Storage.Load()
            if bytes == nil or (retry and not fresh and bytes == "") then
                storageError = "Quest data is unavailable."
            elseif not fresh and Mod.Storage.InStep and Mod.Storage.InStep() == false then
                storageError = "Quest data belongs to a different save."
            else
                -- The mod sandbox has no pcall. Keep a malformed payload or
                -- a failed custom migration from unregistering save.load.
                local decoder = coroutine.create(read)
                local ok, values = coroutine.resume(decoder, bytes)
                if ok and coroutine.status(decoder) == "dead" then
                    for key in pairs(spec.fields) do data[key] = values[key] end
                    data._questLoaded, storageError = true, nil
                else
                    print("Quest decode failed: " .. tostring(values))
                    storageError = "Quest data is damaged."
                end
            end
            if setStorageBlocked then setStorageBlocked(blocked()) end
            if storageError then print(storageError .. " Quest progress paused.") end
            return not blocked()
        end
        if not data._questLoaded then restore(false) end
        local function switchSave(fresh)
            if Mod.Publish then Mod.Publish("quests", nil) end
            for _, fn in ipairs(resets) do fn(data) end
            restore(fresh)
        end
        function Q.retryStorage()
            if not blocked() then return true end
            return restore(false)
        end
        Mod.On("game.new", function() switchSave(true) end)
        Mod.On("save.load", function() switchSave(false) end)
        Mod.On("save.begin", function()
            if not data._questLoaded then return end
            for _, fn in ipairs(beforeSave) do fn(data) end
            local bytes = spec.encode and spec.encode(data) or encode(spec.fields, data)
            assert(Mod.Storage.Store(bytes), "quest save failed")
        end)
        return data
    end

    S.blocked = blocked
    Mod.On("confirm.done", function(e)
        if retryTicket and e.ticket == retryTicket then
            retryTicket = nil
            if e.answer == 1 then Q.retryStorage() else retryDelay = 300 end
            return
        end
    end)
    function S.recover()
        if G.FieldReady() and not retryTicket then
            S.hold()
            if retryDelay > 0 then retryDelay = retryDelay - 1
            elseif G.Ask then
                retryTicket = G.Ask(storageError .. " Progress paused. Restore the matching files, then retry. Try again?", 1)
            end
        end
    end
    return function() return stateFields end
end

return install --[[@as ScenarioPersistence]]
