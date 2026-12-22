-- Only the embedded SDK receives the private field hooks.
local register, field, publishJournal, journalView, setStorageBlocked = ...
local manager

return function()
    if manager then return manager end
    local G, bag = Mod.Game, Mod.Game.GetInventory()
    local Q, maps, scene = {}, {}
    local player = {}
    Q.player = player
    manager = Q

    -- Named, length-prefixed scalars tolerate adding and dropping fields.
    -- Existing mods can supply their own codec without changing namespaces.
    local function encode(fields, data)
        local chunks = {"Q1"}
        for key, kind in pairs(fields) do
            local value = data[key]
            if value ~= nil then
                assert(type(value) == kind, "invalid quest field " .. key)
                chunks[#chunks+1] = string.pack("<s2s2", key, tostring(value))
            end
        end
        return table.concat(chunks)
    end

    local function decode(fields, bytes)
        local values, at = {}, 3
        if bytes == "" then return values end
        assert(bytes:sub(1, 2) == "Q1", "unknown quest save format")
        while at <= #bytes do
            local key, value
            key, value, at = string.unpack("<s2s2", bytes, at)
            local kind = fields[key]
            if kind == "boolean" then
                assert(value == "true" or value == "false", "invalid boolean " .. key)
                values[key] = value == "true"
            elseif kind == "number" then values[key] = assert(tonumber(value))
            elseif kind == "string" then values[key] = value end
        end
        return values
    end

    -- One save payload per mod. Keep the table identity across save switches.
    local stateFields, storageError, retryTicket, retryDelay
    local function blocked() return storageError ~= nil end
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
            if field and field.resetRegions then field.resetRegions() end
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
            if G.SyncRegionBadges then G.SyncRegionBadges(data) end
            local bytes = spec.encode and spec.encode(data) or encode(spec.fields, data)
            assert(Mod.Storage.Store(bytes), "quest save failed")
        end)
        return data
    end

    local function release()
        if scene.actor then
            scene.actor:Stop()
            scene.actor = nil
        end
    end

    function Q.cancel()
        if not scene then return end
        release()
        local old = scene
        scene = nil
        Mod.DeferReload(false)
        if old.thread == coroutine.running() then coroutine.yield() end
        coroutine.close(old.thread)
    end

    function Q.active() return scene and scene.name end

    local function pause(label, dir, interactive, spin)
        assert(scene and scene.thread == coroutine.running(), "expected a quest scene")
        if scene.label ~= label then scene.label, scene.elapsed = label, 0 end
        scene.elapsed = scene.elapsed + 1
        if scene.elapsed % 1800 == 0 then
            local reason = ("%s @%s: %s (%d ticks)"):format(scene.name, G.Zone(), label, scene.elapsed)
            if not interactive then error(reason) end
            print(reason)
        end
        -- Choice, starter and combat menus own their directional input.
        if spin then field.spin(dir)
        elseif not interactive or label == "message" then G.HoldDirections(dir) end
        coroutine.yield()
    end

    local function ready(label, interactive)
        while not G.FieldReady() do pause(label, nil, interactive) end
        G.HoldDirections()
        scene.label = nil
    end

    function Q.run(name, script)
        if scene or blocked() then return false end
        assert(type(script) == "function" and type(name) == "string")
        scene = {name = name, thread = coroutine.create(function()
            ready("field")
            script()
        end)}
        Mod.DeferReload(true)
        return true
    end

    Mod.On("menu.open", function() return scene ~= nil or blocked() end)
    Mod.On("confirm.done", function(e)
        if retryTicket and e.ticket == retryTicket then
            retryTicket = nil
            if e.answer == 1 then Q.retryStorage() else retryDelay = 300 end
            return
        end
        if scene and scene.ticket and scene.ticket == e.ticket then scene.answer = e.answer end
    end)
    Mod.On("battle.end", function(e)
        if scene and scene.wild and e.wild == 1 then scene.outcome = e.outcome end
        if scene and scene.trainer and e.trainer_id[1] == scene.trainer then scene.outcome = e.outcome end
    end)

    -- Wait on a spawned actor without acquiring or deleting its lease.
    -- Start a route separately when the player and NPC must walk together.
    function Q.waitForWalk(actor, timeout)
        local remaining = timeout or 240
        assert(math.type(remaining) == "integer" and remaining > 0, "expected positive walk timeout")
        while true do
            local info, why = actor:Inspect()
            if not info then return false, why or "absent" end
            if info.state ~= "playing" then
                if info.state == "done" then return true, nil, info end
                return false, info.state or "idle", info
            end
            if remaining == 0 then
                actor:Pause()
                return false, "timeout", info
            end
            pause("walking " .. (info.id or "NPC"))
            remaining = remaining - 1
        end
    end

    function Q.walk(actor, steps, timeout)
        local ok, why = actor:Play(G.Move.sequence(steps))
        if not ok then return false, why end
        return Q.waitForWalk(actor, timeout)
    end

    function Q.say(text)
        assert(G.ShowMessage(text), "message rejected")
        pause("message")
        ready("message", true)
    end

    function Q.ask(text)
        scene.ticket = assert(G.Ask(text, 1), "choice rejected")
        while scene.answer == nil do pause("choice " .. scene.ticket, nil, true) end
        local answer = scene.answer
        scene.ticket, scene.answer = nil, nil
        ready("choice closed")
        return answer
    end

    function Q.choose(prompt, options, cursor)
        assert(scene and scene.thread == coroutine.running(), "expected a quest scene")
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

    function Q.textInput(title, limit, kind)
        assert(scene and scene.thread == coroutine.running(), "expected a quest scene")
        scene.inputTicket = assert(G.TextInput(title, limit, kind), "text input rejected")
        while scene.inputTicket do
            -- NameIn starts after several quiet field frames. Only the
            -- keyboard should get directions once its event is running.
            if G.FieldReady() then G.HoldDirections() end
            pause("text input", nil, true)
        end
        local value = scene.inputText
        scene.inputText = nil
        ready("text input closed")
        return value
    end

    if field then
        function field.waitTrade()
            if scene and scene.thread == coroutine.running() then
                pause("trade", nil, true)
                ready("trade", true)
            end
        end
    end

    function Q.dexPage(species)
        local previous, tick = 3, 0
        while true do
            local held = field.dexPage(species, tick)
            if not held or (tick >= 16 and held & ~previous & 3 ~= 0) then return end
            previous, tick = held, math.min(16, tick + 1)
            pause("dex", nil, true)
        end
    end

    local function waitWild(safari)
        scene.wild = true
        -- A rejected encounter can return to the field without battle.end.
        repeat
            pause("wild battle", nil, true)
            if safari then
                local action = field.safari()
                if action and action > 0 then
                    local caught, shakes, flee, mood = safari.turn(action)
                    field.safari(action, caught and 1 or 0, shakes or 0, (mood or 0)*2 + (flee and 1 or 0))
                end
            end
        until scene.outcome or G.FieldReady()
        local outcome = scene.outcome
        scene.wild, scene.outcome = nil, nil
        ready("return from battle")
        return outcome
    end

    local function encounter(species, level, safari, start, reveal, music)
        assert(scene and scene.thread == coroutine.running(), "expected a quest scene")
        if start then
            if start(species, level, reveal) ~= 1 then return nil end
        elseif safari then
            assert(type(safari.turn) == "function" and safari.balls >= 1 and safari.balls <= 255)
            if field.startSafari(species, level, safari.balls, music) ~= 1 then return nil end
        elseif not G.StartWildBattle(species, level, music) then return nil end
        return waitWild(safari)
    end

    -- The Bag has already started a native event. Waiting for the idle
    -- field before polling would leave its first Safari turn unanswered.
    function Q.safariFishing(safari, onReturn)
        if scene or blocked() then return false end
        assert(type(safari.turn) == "function" and math.type(safari.balls) == "integer"
            and safari.balls >= 1 and safari.balls <= 255)
        assert(onReturn == nil or type(onReturn) == "function")
        if field.safariFishing(safari.balls) ~= 1 then return false end
        scene = {name = "safari-fishing", thread = coroutine.create(function()
            local outcome = waitWild(safari)
            if onReturn then onReturn(outcome) end
        end)}
        Mod.DeferReload(true)
        return true
    end

    function Q.wildBattle(species, level, safari, music)
        return encounter(species, level, safari, nil, nil, music)
    end

    function Q.catchTutorial(species, level, instructor)
        assert(scene and scene.thread == coroutine.running(), "expected a quest scene")
        -- The demo is not a wild battle and has no player outcome.
        if field.tutorial(species, level, instructor) ~= 1 then return false end
        pause("capture lesson", nil, true)
        ready("capture lesson", true)
        return true
    end

    function Q.ghostBattle(species, level, reveal)
        return encounter(species, level, nil, field.ghost, reveal)
    end

    function Q.choosePokemon(prompt, label, box)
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
        local index = Q.choose(prompt, labels)
        if not index then return nil, "cancelled" end
        local slot = slots[index]
        if not members[slot]:IsValid() then return nil, "stale" end
        return members[slot], slot
    end

    function Q.shop(prompt, offers)
        local labels, stock = {}, {}
        for i, offer in ipairs(offers) do
            local amount = offer.count or 1
            assert(math.type(offer.item) == "integer" and offer.item > 0 and offer.item <= 65535
                and math.type(amount) == "integer" and amount > 0 and amount <= 65535
                and math.type(offer.price) == "integer" and offer.price >= 0 and offer.price <= 9999999
                and type(offer.label) == "string" and #offer.label > 0, "invalid shop offer")
            stock[i] = {item=offer.item, count=amount, price=offer.price}
            labels[i] = offer.label .. (amount > 1 and " x" .. amount or "") .. " - " .. offer.price
        end
        -- Native marts sell one unit per quoted price and handle repeat purchases.
        if field and field.catalog and #stock > 0 and #stock <= 40 then
            local rows, before = {}, {}
            for i, offer in ipairs(stock) do
                if offer.count ~= 1 or offer.price < 1 or offer.price > 99999 then break end
                rows[i] = string.pack("<I2I4", offer.item, offer.price)
                before[i] = bag:Count(offer.item)
            end
            if #rows == #stock then
                if field.catalog(table.concat(rows)) ~= 1 then return nil, "unavailable" end
                pause("shop", nil, true)
                ready("shop", true)
                for i, offer in ipairs(stock) do
                    if bag:Count(offer.item) > before[i] then return i end
                end
                return nil, "cancelled"
            end
        end
        local index = Q.choose(prompt, labels)
        if not index then return nil, "cancelled" end
        local offer = stock[index]
        local balance = G.Money()
        if balance < offer.price then return nil, "funds" end
        -- Do not yield between paying, granting and any refund.
        local due = balance - offer.price
        if G.MoneySet(due) ~= 0 or G.Money() ~= due then
            if G.Money() ~= balance then assert(G.MoneySet(balance) == 0, "shop refund failed") end
            return nil, "payment"
        end
        if not bag:Add(offer.item, offer.count) then
            assert(G.MoneySet(balance) == 0, "shop refund failed")
            return nil, "inventory"
        end
        return index
    end

    function Q.openShop(mode)
        assert(scene and scene.thread == coroutine.running(), "expected a quest scene")
        if not G.OpenShop(mode) then return false end
        pause("shop", nil, true)
        ready("shop", true)
        return true
    end

    function Q.openPC()
        assert(scene and scene.thread == coroutine.running(), "expected a quest scene")
        if not G.OpenPC() then return false end
        pause("PC", nil, true)
        ready("PC", true)
        return true
    end

    function Q.starter()
        while not G.OpenStarterCase() do pause("open starter case") end
        local choice
        repeat
            pause("starter choice", nil, true)
            choice = G.TakeStarterChoice()
        until choice
        ready("starter closed")
        return choice
    end

    function Q.reward(sprite, title, caption, jingle)
        assert(G.ShowReward(sprite, title, caption, jingle), "reward rejected")
        pause("reward")
        ready("reward")
    end

    function player:hasItem(id) return (bag:Count(id) or 0) > 0 end
    function player:handOverItem(id) return bag:Remove(id) end
    function player:receiveItem(id, title, caption, jingle)
        if not bag:Add(id) then return false end
        if title then Q.reward(id, title, caption, jingle) end
        return true
    end
    -- Keep victory and its dialogue in the scene. The native badge bit decides
    -- whether a retry should grant it, skip presentation or ask the player back.
    function player:receiveBadge(region, slot)
        local name = assert(region.badgeNames[slot+1], "unknown badge")
        if G.GetRegion() ~= region.id then return false, false end
        if G.BadgeHas(slot) == 1 then return true, false end
        G.BadgeSet(slot)
        if G.BadgeHas(slot) ~= 1 then return false, false end
        if Q.data and G.SyncRegionBadges then G.SyncRegionBadges(Q.data) end
        Q.reward({badge=slot}, name .. " Badge", region.name, 1302)
        return true, true
    end
    function player:receivePokedex(national, title, caption, jingle)
        if not G.GivePokedex() or (national and G.NationalDexSet() ~= 0) then return false end
        if title then Q.reward("pokedex", title, caption, jingle) end
        return true
    end
    function player:heal()
        while not G.HealParty() do pause("heal") end
    end

    local function acquire(npc)
        assert(scene and scene.thread == coroutine.running(), "expected a quest scene")
        if G.Zone() ~= npc.zone then return nil, "unavailable" end
        while true do
            local a, why = field.control("quest:" .. npc.zone .. ":" .. npc.id, npc.id)
            if a then scene.actor = a return a end
            if why ~= "busy" then return nil, why == "stale" and "absent" or why end
            pause("NPC " .. npc.id)
        end
    end

    function player:position()
        local pos = G.GetPlayer().position
        if pos then return pos end
        return nil, "unavailable"
    end

    local function destination(x, z, from)
        if type(x) == "table" then
            local p, why = x:position()
            if not p then return nil, why end
            -- Stop on the near side of the final leg (Z first, then X).
            if from.x ~= p.x then return p.x + (from.x < p.x and -1 or 1), p.z end
            return p.x, p.z + (from.z < p.z and -1 or 1)
        end
        assert(math.type(x) == "integer" and math.type(z) == "integer"
            and x >= 0 and x <= 32767 and z >= 0 and z <= 32767, "invalid tile")
        return x, z
    end

    local function travel(self, x, z, spin)
        local pos, why = self:position()
        if not pos then return false, why end
        x, z = destination(x, z, pos)
        if not x then return false, z end
        local stalled = 0
        while pos.x ~= x or pos.z ~= z do
            local dir = pos.z ~= z and (pos.z > z and 0 or 1) or (pos.x > x and 2 or 3)
            pause("walk to " .. x .. "," .. z, dir, false, spin)
            local last = pos
            pos, why = self:position()
            if not pos then return false, why end
            stalled = pos.x == last.x and pos.z == last.z and stalled + 1 or 0
            if stalled >= 90 then G.HoldDirections() return false, "blocked" end
        end
        G.HoldDirections()
        while not field.playerIdle() do pause("finish step", nil, false, spin) end
        return true
    end

    function player:walkTo(x, z) return travel(self, x, z, false) end
    function player:spinTo(x, z) return travel(self, x, z, true) end

    local function npcRef(zone, id)
        local npc = {zone = zone, id = id}
        function npc:visibleWhen(predicate) self.visible = predicate end
        function npc:onTalk(callback, when) self.talk, self.when = callback, when end
        function npc:sightDistance(range, dir)
            if G.Zone() ~= zone or not G.FieldReady() then return nil, "unavailable" end
            return field.sight(id, range, dir)
        end
        function npc:say(text) Q.say(text) end
        function npc:position()
            if G.Zone() ~= zone or not G.FieldReady() then return nil, "unavailable" end
            return field.position(id)
        end
        function npc:face(dir)
            local a, why = acquire(self)
            if not a then return false, why end
            local ok, err = a:Face(dir)
            release()
            return ok, err
        end
        function npc:approachPlayer(range, dir)
            local a, err = acquire(self)
            if not a then return false, err end
            local ok, why = a:ApproachPlayer(range, dir)
            release()
            return ok, why
        end
        function npc:walkTo(x, z)
            local a, err = acquire(self)
            if not a then return false, err end
            local pos, why = a:Inspect()
            if not pos then release() return false, why end
            x, z = destination(x, z, pos)
            if not x then release() return false, z end
            local steps, M = {}, G.Move
            if z ~= pos.z then steps[1] = (z < pos.z and M.up or M.down)(math.abs(z - pos.z)) end
            if x ~= pos.x then steps[#steps+1] = (x < pos.x and M.left or M.right)(math.abs(x - pos.x)) end
            local ok = true
            if #steps > 0 then
                ok, err = a:Play(M.sequence(steps))
                if ok then
                    repeat
                        pause("NPC walk " .. id)
                        pos, err = a:Inspect()
                    until not pos or pos.state ~= "playing"
                    ok = pos ~= nil and pos.state ~= "blocked" and pos.x == x and pos.z == z
                    if not ok then err = err or "blocked" end
                end
            end
            release()
            return ok, err
        end
        function npc:battle(trainer, name, class)
            assert(G.Zone() == zone, "unavailable")
            while not G.StartTrainerDuel(trainer, name, class) do pause("start battle") end
            scene.trainer = trainer
            while not scene.outcome do pause("battle " .. trainer, nil, true) end
            local outcome = scene.outcome
            scene.trainer, scene.outcome = nil, nil
            ready("return from battle")
            return outcome
        end
        return npc
    end

    function Q.map(zone)
        assert(math.type(zone) == "integer" and zone >= 0 and zone < 65535, "invalid map")
        if maps[zone] then return maps[zone] end
        local map = {actors = {}, entries = {}, steps = {}}
        function map:npc(id)
            assert(math.type(id) == "integer" and id >= 0 and id <= 65535, "invalid NPC")
            self.actors[id] = self.actors[id] or npcRef(zone, id)
            return self.actors[id]
        end
        function map:onEnter(fn) table.insert(self.entries, fn) end
        function map:onIdle(fn)
            self.idle = self.idle or {}
            table.insert(self.idle, fn)
        end
        function map:onStep(fn) table.insert(self.steps, fn) end
        function map:onInteract(x, z, callback, when)
            assert(math.type(x) == "integer" and x >= 0 and x <= 32767, "invalid x")
            assert(math.type(z) == "integer" and z >= 0 and z <= 32767, "invalid z")
            assert(type(callback) == "function" and (when == nil or type(when) == "function"),
                   "expected interaction callback and optional guard")
            self.tiles = self.tiles or {}
            local key = x * 32768 + z
            assert(not self.tiles[key], "duplicate tile interaction")
            self.tiles[key] = {callback = callback, when = when}
        end
        maps[zone] = map
        return map
    end

    -- Definitions are immutable after registration. Save only lifecycle flags
    -- and event counters. Inventory objectives are evaluated against the bag.
    local ordered, quests, fields = {}, {}, {}
    local built = false
    local function get(id)
        assert(quests[id], "unknown quest " .. tostring(id))
        return quests[id]
    end
    local function phase(d)
        if d.read then return d.read() end
        return Q.data[d.id]
    end
    local function setPhase(d, value, result)
        if d.write then d.write(value, result) else Q.data[d.id] = value end
    end
    local references = {}
    function Q.completed(id)
        if built then get(id) else references[id] = true end
        return function() return phase(get(id)) == "REWARDED" end
    end
    function Q.notCompleted(id)
        local done = Q.completed(id)
        return function() return not done() end
    end
    local function key(d, o) return d.id .. "." .. o.id end
    local function count(d, o)
        if o.kind == "deliverItem" or o.kind == "obtainItem" then
            return bag:Count(o.item) or 0
        end
        local value = Q.data[key(d, o)]
        if o.kind == "catchSpecies" then
            local _, total = (value or ""):gsub(",", "")
            return total
        end
        return value or 0
    end
    function Q.status(id)
        local d = get(id)
        local current = phase(d)
        if current == "REWARDED" then return current end
        if current == "ACTIVE" then
            for _, o in ipairs(d.objectives) do
                if count(d, o) < (o.count or 1) then return "ACTIVE" end
            end
            return "COMPLETED"
        end
        for _, dep in ipairs(d.requires or {}) do
            if phase(get(dep)) ~= "REWARDED" then return "LOCKED" end
        end
        return "AVAILABLE"
    end

    -- Journal snapshots never expose mutable definitions, actors or callbacks.
    function Q.journal(id)
        local entries = {}
        for _, d in ipairs(id and {get(id)} or ordered) do
            local status = Q.status(d.id)
            if status ~= "LOCKED" then
                local t, npc, r = d.start, d.turnIn, d.reward
                local entry = {
                    id = d.id, title = d.title, description = d.description,
                    status = status, objectives = {}, startZone = t.zone or t.npc.zone,
                    startNpc = t.npc and t.npc.id, turnInZone = npc and npc.zone,
                    turnInNpc = npc and npc.id, reward = r and {
                        kind = r.kind, title = r.title, item = r.item, count = r.count or 1,
                        national = r.national,
                    },
                }
                for _, o in ipairs(d.objectives) do
                    local total = o.count or 1
                    local progress = 0
                    if status == "REWARDED" then progress = total
                    elseif status ~= "AVAILABLE" then progress = math.min(total, count(d, o)) end
                    table.insert(entry.objectives, {
                        id = o.id, kind = o.kind, text = o.text, current = progress, total = total,
                        zone = o.zone or (o.npc and o.npc.zone), npc = o.npc and o.npc.id,
                        item = o.item, species = o.species, trainer = o.trainer, badge = o.badge,
                    })
                end
                table.insert(entries, entry)
            end
        end
        return entries
    end

    local kinds = {talkTo="npc", visitMap="zone", obtainItem="item", deliverItem="item",
        defeatTrainer="trainer", battleTrainer="trainer", catchPokemon="species",
        catchSpecies=true, obtainBadge="badge", scene=true, chooseStarter=true}
    local function identifier(id)
        assert(type(id) == "string" and id:match("^[%w_-]+$"), "invalid quest or objective id")
    end
    local function positive(n) return math.type(n) == "integer" and n > 0 end
    local function actor(npc)
        assert(npc and Q.map(npc.zone):npc(npc.id) == npc, "invalid quest NPC")
    end
    function Q.define(d)
        assert(not built, "quest registry closed")
        identifier(d.id)
        assert(d.id ~= "_questLoaded", "reserved quest id")
        assert(not quests[d.id], "duplicate quest " .. d.id)
        if d.remindWhen then assert(type(d.remindWhen) == "function", "invalid reminder") end
        assert(type(d.title) == "string" and #d.title > 0 and #d.objectives > 0, d.id)
        assert((d.read == nil) == (d.write == nil), "provide both phase adapters")
        local t, r = d.start, d.reward
        assert(not (t.npc and (t.zone or t.step or t.from)) and not (t.from and t.step), "ambiguous trigger")
        if t.npc then actor(t.npc) else Q.map(t.zone) end
        if t.from then Q.map(t.from) end
        if d.turnIn then actor(d.turnIn) end
        if r then
            assert(d.turnIn and (r.kind == "pokedex" or
                (r.kind == "item" and positive(r.item) and positive(r.count or 1))), "invalid reward")
        end
        if t.give then assert(positive(t.give.item), "invalid start item") end
        if d.missing then
            local o = d.objectives[1]
            assert(t.give and #d.objectives == 1 and o.kind == "deliverItem"
                and o.item == t.give.item and (o.count or 1) == 1, "invalid item recovery")
        end
        if not d.read then fields[d.id] = "string" end
        local ids = {}
        local delivery = false
        for _, o in ipairs(d.objectives) do
            identifier(o.id)
            local k = key(d, o)
            assert(not ids[k] and type(o.text) == "string" and positive(o.count or 1), k)
            ids[k] = true
            local target = assert(kinds[o.kind], "unknown objective " .. tostring(o.kind))
            if target == "npc" then actor(o.npc)
            elseif target == "zone" then Q.map(o.zone)
            elseif target == "badge" then assert(math.type(o.badge) == "integer" and o.badge >= 0 and o.badge <= 7, k)
            elseif target ~= true then assert(positive(o[target]), k) end
            if o.kind == "deliverItem" then
                assert(d.turnIn and not delivery, "one delivery per turn-in")
                delivery = true
            elseif o.kind == "scene" or o.kind == "chooseStarter" then
                assert(t.scene and #d.objectives == 1 and not d.turnIn and not o.count, k)
            elseif o.kind ~= "obtainItem" then
                fields[k] = o.kind == "catchSpecies" and "string" or "number"
            end
        end
        quests[d.id], ordered[#ordered+1] = d, d
    end

    local function lines(dialogue)
        for _, text in ipairs(dialogue or {}) do Q.say(text) end
    end
    local function show(r)
        if r and r.title then Q.reward(r.item or "pokedex", r.title, r.caption, r.jingle) end
    end
    local function finish(d)
        if d.missing and Q.status(d.id) == "ACTIVE" then
            local item = d.start.give.item
            if not player:hasItem(item) and not player:receiveItem(item) then return lines(d.missing) end
        end
        if Q.status(d.id) ~= "COMPLETED" then return end
        if d.beforeTurnIn then d.beforeTurnIn() end
        lines(d.complete)
        if Q.status(d.id) ~= "COMPLETED" then return end
        local r = d.reward
        -- No yields between inventory checks, grant, consumption and commit.
        if r then
            if r.kind == "pokedex" then
                if not player:receivePokedex(r.national) then return lines(d.failure) end
            elseif not bag:Add(r.item, r.count or 1) then return lines(d.failure) end
        end
        for _, o in ipairs(d.objectives) do
            if o.kind == "deliverItem" and not bag:Remove(o.item, o.count or 1) then
                if r and r.kind == "item" then assert(bag:Remove(r.item, r.count or 1)) end
                return lines(d.failure)
            end
        end
        setPhase(d, "REWARDED")
        if d.onGranted then d.onGranted() end
        lines(d.granted)
        show(r)
        lines(d.after)
    end
    local function start(d)
        local t = d.start
        local result
        if t.scene then
            result = t.scene()
            if result == false then return end
        end
        local give = t.give
        if give and not player:hasItem(give.item) and not player:receiveItem(give.item) then
            return lines(t.full)
        end
        -- Explicit zero records an absent badge at activation. Missing data
        -- (including older saves) does not prove a new acquisition.
        for _, o in ipairs(d.objectives) do
            if o.kind == "obtainBadge" and G.BadgeHas(o.badge) == 0 then
                Q.data[key(d, o)] = 0
            end
        end
        local kind = d.objectives[1].kind
        setPhase(d, (kind == "scene" or kind == "chooseStarter") and "REWARDED" or "ACTIVE", result)
        lines(t.dialogue)
        show(give)
        lines(t.after)
        if t.onStarted then t.onStarted() end
    end
    local function record(d, o, species)
        local k, total = key(d, o), o.count or 1
        if count(d, o) >= total then return end
        if o.kind == "catchSpecies" then
            local seen = Q.data[k] or ""
            if ("," .. seen):find("," .. species .. ",", 1, true) then return end
            Q.data[k] = seen .. species .. ","
        else Q.data[k] = count(d, o) + 1 end
    end
    local function advance(match, species)
        for _, d in ipairs(ordered) do
            if phase(d) == "ACTIVE" then
                for _, o in ipairs(d.objectives) do
                    if match(o) then record(d, o, species) end
                end
                if not d.turnIn and Q.status(d.id) == "COMPLETED" then setPhase(d, "REWARDED") end
            end
        end
    end
    local function interaction(npc, candidates)
        local fallback
        for _, d in ipairs(candidates) do
            local status = Q.status(d.id)
            if d.turnIn == npc and (status == "COMPLETED" or (status == "ACTIVE" and d.missing)) then
                return function() finish(d) end
            end
            if status == "AVAILABLE" and d.start.npc == npc then
                fallback = fallback or function() start(d) end
            elseif status == "ACTIVE" then
                for _, o in ipairs(d.objectives) do
                    if o.kind == "talkTo" and o.npc == npc and count(d,o) < (o.count or 1) then
                        return function()
                            lines(o.dialogue)
                            advance(function(obj) return obj == o end)
                        end
                    end
                end
            end
            if d.turnIn == npc and status ~= "REWARDED" and d.incomplete
                and (status ~= "LOCKED" or (d.remindWhen and d.remindWhen())) then
                fallback = fallback or function() lines(d.incomplete) end
            end
        end
        return fallback
    end

    -- Send plain text only at menu entry. The UI never calls back into Lua.
    local function publish()
        if scene or not publishJournal then return end
        publishJournal(journalView(Q.journal()))
    end

    local pollObjectives
    function Q.register()
        assert(not built, "quest registry closed")
        local visiting, done, npcs = {}, {}, {}
        local function visit(d)
            if done[d] then return end
            assert(not visiting[d], "cyclic quest dependency " .. d.id)
            visiting[d] = true
            for _, id in ipairs(d.requires or {}) do visit(get(id)) end
            done[d] = true
        end
        for _, d in ipairs(ordered) do visit(d) end
        for id in pairs(references) do get(id) end
        built = true
        Mod.On("menu.open", publish)
        if not Q.data then Q.state{fields = fields} end
        for k, kind in pairs(fields) do
            assert(stateFields[k] == kind, "missing quest save field " .. k .. " (" .. kind .. ")")
        end
        local autoItems, visits, badges = {}, {}, {}
        -- Preserve declaration order and turn-in priority within each NPC.
        local function index(npc, d)
            if not npc then return end
            local list = npcs[npc] or {}
            if list[#list] ~= d then list[#list+1] = d end
            npcs[npc] = list
        end
        for _, d in ipairs(ordered) do
            local t = d.start
            index(d.turnIn, d)
            for _, o in ipairs(d.objectives) do
                if o.kind == "talkTo" then index(o.npc, d) end
                if o.kind == "visitMap" then visits[o.zone] = true end
                if o.kind == "obtainBadge" then badges[o] = d end
                if o.kind == "obtainItem" and not d.turnIn then autoItems[d] = true end
            end
            local function trigger()
                if Q.status(d.id) == "AVAILABLE" then
                    Q.run(d.id, function() start(d) end)
                end
            end
            if t.npc then index(t.npc, d)
            elseif t.step then
                Q.map(t.zone):onStep(function(e) if t.step(e) then trigger() end end)
            else
                Q.map(t.zone):onEnter(function(prev)
                    if not t.from or prev == t.from then trigger() end
                end)
            end
        end
        for npc, candidates in pairs(npcs) do
            local old, guard, selected = npc.talk, npc.when, nil
            npc:onTalk(function()
                selected()
            end, function()
                selected = interaction(npc, candidates)
                if not selected and old and (not guard or guard()) then selected = old end
                return selected ~= nil
            end)
        end
        Mod.On("catch.result", function(e)
            if e.caught == 1 then
                advance(function(o) return o.kind == "catchSpecies" or
                    (o.kind == "catchPokemon" and o.species == e.species) end, e.species)
            end
        end)
        Mod.On("badge.get", function(e)
            advance(function(o) return o.kind == "obtainBadge" and o.badge == e.badge end)
        end)
        Mod.On("battle.end", function(e)
            advance(function(o)
                return (o.kind == "battleTrainer" or (o.kind == "defeatTrainer" and e.outcome == G.OUTCOME_WIN))
                    and o.trainer == e.trainer_id[1]
            end)
        end)
        for zone in pairs(visits) do
            Q.map(zone):onEnter(function()
                advance(function(o) return o.kind == "visitMap" and o.zone == zone end)
            end)
        end
        -- item.add is a preflight event. Only the live inventory confirms a grant.
        if next(autoItems) or next(badges) then
            pollObjectives = function()
                -- The dispatcher skips a busy mod during its own BadgeSet.
                for o, d in pairs(badges) do
                    if Q.data[key(d, o)] == 0 and phase(d) == "ACTIVE" and G.BadgeHas(o.badge) == 1 then
                        record(d, o)
                        if not d.turnIn and Q.status(d.id) == "COMPLETED" then setPhase(d, "REWARDED") end
                    end
                end
                for d in pairs(autoItems) do
                    if phase(d) == "ACTIVE" and Q.status(d.id) == "COMPLETED" then
                        setPhase(d, "REWARDED")
                    end
                end
            end
        end
    end

    local function target(e)
        local map = maps[e.zone]
        return map and map.actors[e.object_id]
    end
    local function hidden(e)
        local npc = target(e)
        return npc and npc.visible and not npc.visible() or false
    end
    local function interact(e)
        if blocked() then return true end
        if e.object_id == nil then
            local map = maps[e.zone]
            if not map or not map.tiles or e.x < 0 or e.z < 0 then return false end
            local tile = map.tiles[e.x * 32768 + e.z]
            if not tile then return false end
            if scene then return true end
            if tile.when and not tile.when(e) then return false end
            return Q.run("tile:" .. e.zone .. ":" .. e.x .. ":" .. e.z, function() tile.callback(e) end)
        end
        local npc = target(e)
        if not npc or not npc.talk then return false end
        if scene then return true end
        if npc.when and not npc.when() then return false end
        return Q.run("talk:" .. e.zone .. ":" .. e.object_id, npc.talk)
    end

    -- The low-level step search also runs while standing still or turning.
    -- Track cells during scenes too, so releasing input cannot replay a step.
    local entered, reason, lastX, lastZ = nil, "load"
    Mod.On("player.step", function(e)
        if blocked() or e.zone ~= entered then return end
        local moved = lastX and (e.x ~= lastX or e.z ~= lastZ)
        lastX, lastZ = e.x, e.z
        local map = maps[e.zone]
        if moved and not scene and map then
            for _, fn in ipairs(map.steps) do fn(e) end
        end
    end)
    local listeners, pending = {}, true
    function Q.onReady(callback) listeners[#listeners + 1] = callback end
    local function reset(cause)
        Q.cancel()
        entered, reason = nil, cause
        if cause ~= "route" then pending = true end
    end
    Mod.On("game.new", function() reset("new") end)
    Mod.On("save.load", function() reset("load") end)
    local function enter(zone, prev)
        entered, lastX, lastZ = zone, nil, nil
        local map = maps[zone]
        if map then
            for _, fn in ipairs(map.entries) do fn(prev, reason) end
        end
    end
    Mod.On("route.change", function(e)
        if blocked() then return end
        reset("route")
        enter(e.zone, e.prev_zone)
    end)

    local function resume()
        if not scene then return end
        local current = scene
        local ok, err = coroutine.resume(current.thread)
        if current ~= scene then coroutine.close(current.thread) return end
        if not ok or coroutine.status(current.thread) == "dead" then Q.cancel() end
        if not ok then error(current.name .. ": " .. tostring(err)) end
    end

    local function update()
        if blocked() then
            if G.FieldReady() and not retryTicket then
                G.HoldDirections()
                if retryDelay > 0 then retryDelay = retryDelay - 1
                elseif G.Ask then
                    retryTicket = G.Ask(storageError .. " Progress paused. Restore the matching files, then retry. Try again?", 1)
                end
            end
            return
        end
        local zone = G.Zone()
        if G.FieldReady() then
            if pending then
                pending = false
                for _, fn in ipairs(listeners) do fn() end
            end
            if entered and zone ~= entered and not scene then reset("route") end
            if not entered then enter(zone) end
        end
        resume()
        if pollObjectives and G.FieldReady() then pollObjectives() end
        -- Restored records and live edits can bypass native creation.
        local map = maps[zone]
        if map and not scene and G.FieldReady() then
            if map.idle then
                for _, fn in ipairs(map.idle) do
                    if scene then break end
                    fn()
                end
            end
            for id, npc in pairs(map.actors) do
                if npc.visible and not npc.visible() and field.position(id) then G.DespawnNPC(id) end
            end
        end
    end
    register(hidden, interact, update)
    return Q
end
