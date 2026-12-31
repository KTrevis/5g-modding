local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local Patrol = require("mods.actors.patrol")
local placement = require("mods.actors.placement")
local claim = require("mods.trainer-kit.claim")
local function approach(map, id, actor, sight, dir)
    if map.trackEvent then map.trackEvent("sight", id) end
    local ok, why
    if actor.ApproachPlayer then ok, why = actor:ApproachPlayer(sight, dir)
    else ok, why = actor:approachPlayer(sight, dir) end
    if map.trackEvent then map.trackEvent("approach", id, ok and "arrived" or why or "interrupted") end
    return ok
end
-- Development only: eidosctl explore keeps every trainer from noticing.
local function exploring() return Q.exploring and Q.exploring() end
local vectors = {[0] = {0,-1}, {0,1}, {-1,0}, {1,0}}

-- One listener per campaign VM. Only the active duel can change its party.
local duel
Mod.On("battle.trainer_mon", function(e)
    if not duel or Q.active() ~= duel.scene or e.trainer_id ~= duel.row then return end
    local mon = duel.party[e.index + 1]
    if not mon then return end
    e.species, e.level, e.ability = mon[1], mon[2], mon[3]
    e.form, e.item = 0, mon.item or 0
    e.move1, e.move2, e.move3, e.move4 = mon[4], mon[5] or 0, mon[6] or 0, mon[7] or 0
end)

local function canDouble()
    local ready = 0
    for _, mon in ipairs(G.GetParty()) do
        if mon.isEgg == 0 and mon.hp > 0 then ready = ready + 1 end
    end
    return ready >= 2
end

-- The lane is a cheap filter. The actor checks height, terrain and obstacles
-- again when the scene starts and before each step.
local function watch(map, id, x, z, dir, sight, challenge, retired, stationary, sprite, onSight)
    if map.trackTrainer then map.trackTrainer(id, x, z, dir, sight, retired, stationary) end
    if sight == 0 then return end
    local dx, dz = table.unpack(vectors[dir])
    map:onStep(function(e)
        if Q.active() or exploring() or Q.data[id] or (retired and retired()) then return end
        local distance = (e.x - x) * dx + (e.z - z) * dz
        if distance < 1 or distance > sight or x + dx * distance ~= e.x or z + dz * distance ~= e.z then return end
        local actor = Patrol.GetNPC(id)
        if not actor or (not stationary and not actor:SightDistance(sight, dir)) then
            if map.trackEvent then map.trackEvent("unseen", id, actor and "sight check failed" or "absent") end
            return
        end
        Q.run(id, function()
            local restore = onSight and onSight(sprite)
            if stationary or approach(map, id, actor, sight, dir) then challenge(actor) end
            if restore then restore() end
        end)
    end)
end

-- Trainers that look around or walk only notice the player in their current
-- direction. Turning can reveal a player who stands still. A trainer drawn away
-- by a battle goes back to its post instead of standing in a passage.
local RUNNING = 1 -- player.step mode
local STEP_TICKS, RETRY_TICKS, PATIENCE = 14, 24, 3
local walks = {[0]="up", "down", "left", "right"}
local letters = {U=0, D=1, L=2, R=3}

local function active(map, id, x, z, look, sight, challenge, retired, stationary, sprite, onSight)
    sight = math.min(sight, look.sight or sight)
    -- Without a fixed direction, the debugger reads the live one and checks obstacles.
    if map.trackTrainer then map.trackTrainer(id, nil, nil, nil, sight, retired, false) end
    local dirs, area, legs = look.dirs or {0,1,2,3}, nil, nil
    if look.area then
        area = {}
        local hx, hz
        for row, line in ipairs(look.area) do
            local column = line:find("H", 1, true)
            if column then hx, hz = column, row end
        end
        for row, line in ipairs(look.area) do
            for column = 1, #line do
                if line:sub(column, column) ~= "." then area[(x+column-hx)*32768 + z+row-hz] = true end
            end
        end
    elseif look.walk then
        legs = {}
        for name, count in look.walk:gmatch("(%u)(%d+)") do
            for _ = 1, tonumber(count) do legs[#legs+1] = letters[name] end
        end
    end
    -- `at` counts completed steps of the walk. A blocked trainer turns back.
    local wait, turn, seed, alarmed, at, way, stuck, goal, away, fresh = 0, 0, 0, false, 0, 1, 0, nil, nil, true
    -- Independent of game and battle RNG.
    local function random(n)
        seed = (seed * 1664525 + 1013904223) & 0xffffffff
        return (seed >> 16) % n
    end
    local function rest() wait = look.spin and 48 or 32 * (1 + random(4)) end
    local function busy(info) return info.moving or info.state == "playing" end
    local function notice(actor, info, p)
        if sight == 0 or exploring() or Q.data[id] or (retired and retired()) then return end
        local dx, dz = p.x - info.x, p.z - info.z
        local distance = math.abs(dx) + math.abs(dz)
        if distance < 1 or distance > sight or (dx ~= 0 and dz ~= 0) then return end
        local v = vectors[info.dir]
        if not v or v[1] * distance ~= dx or v[2] * distance ~= dz then return end
        if not actor:SightDistance(sight, info.dir) then
            if map.trackEvent then map.trackEvent("unseen", id, "sight check failed") end
            return
        end
        away = away or {x=info.x, z=info.z}
        wait = 64
        Q.run(id, function()
            local restore = onSight and onSight(sprite)
            if stationary or approach(map, id, actor, sight, info.dir) then challenge(actor) end
            if restore then restore() end
        end)
        return true
    end
    local function towards(info, p)
        local dx, dz = p.x - info.x, p.z - info.z
        local h, v = dx < 0 and 2 or 3, dz < 0 and 0 or 1
        if math.abs(dx) < math.abs(dz) then h, v = v, h end
        local function allowed(dir)
            for _, d in ipairs(dirs) do if d == dir then return true end end
        end
        return allowed(h) and h or dx ~= 0 and dz ~= 0 and allowed(v) and v or nil
    end
    local function walk(actor, info, dir)
        goal = {x=info.x + vectors[dir][1], z=info.z + vectors[dir][2]}
        wait = STEP_TICKS
        actor:Play(Patrol.Move.sequence({Patrol.Move[walks[dir]](1)}))
    end
    -- Settle the previous step. Returns false when it was blocked.
    local function arrived(info)
        if not goal then return true end
        local done = info.x == goal.x and info.z == goal.z
        goal = nil
        if done then
            stuck = 0
            if legs and not away then at = (at + way) % #legs end
            return true
        end
        wait, stuck = RETRY_TICKS, stuck + 1
        if stuck >= PATIENCE then stuck, way = 0, -way end
        return false
    end
    -- A trainer can respawn at its post or survive a change of map. Find where
    -- it stands on its route. From anywhere else it returns to the post.
    local function locate(info)
        at, way, goal, away, fresh = 0, 1, nil, nil, false
        local px, pz = x, z
        for i, dir in ipairs(legs or {}) do
            if px == info.x and pz == info.z then at = i - 1 return end
            px, pz = px + vectors[dir][1], pz + vectors[dir][2]
        end
        if (px ~= info.x or pz ~= info.z) and not (area and area[info.x*32768 + info.z]) then away = {x=x, z=z} end
    end
    map:onEnter(function()
        seed, turn, alarmed = x * 65537 + z * 257, 0, false
        stuck, fresh = 0, true
        rest()
    end)
    map:onStep(function(e)
        if Q.active() then return end
        alarmed = not area and not legs and e.mode == RUNNING
            and math.max(math.abs(e.x - x), math.abs(e.z - z)) <= sight
        local actor = Patrol.GetNPC(id)
        local info = actor and actor:Inspect()
        if info and not busy(info) then notice(actor, info, e) end
    end)
    map:onIdle(function()
        wait = wait - 1
        if wait > 0 and not alarmed then return end
        local actor, p = Patrol.GetNPC(id), Q.player:position()
        local info = actor and actor:Inspect()
        if not actor or not info then
            wait, fresh = 16, true
            return
        end
        if not p or busy(info) then return end
        if fresh then locate(info) end
        local stepped = goal
        local clear = arrived(info)
        if notice(actor, info, p) or not clear then return end
        if away then
            if info.x ~= away.x or info.z ~= away.z then
                local dx, dz = away.x - info.x, away.z - info.z
                return walk(actor, info, dx ~= 0 and (dx < 0 and 2 or 3) or dz < 0 and 0 or 1)
            end
            away = nil
        end
        if legs then
            local dir = way > 0 and legs[at+1] or legs[(at-1) % #legs + 1] ~ 1
            if dir ~= info.dir then
                actor:Face(dir)
                info.dir = dir
                if notice(actor, info, p) then return end
            end
            return walk(actor, info, dir)
        end
        if area and stepped then return rest() end
        local dir = alarmed and towards(info, p) or nil
        if not dir then
            turn = look.spin and turn % #dirs + 1 or 1 + random(#dirs)
            dir = dirs[turn]
        end
        alarmed = false
        rest()
        if not actor:Face(dir) then return end
        info.dir = dir
        if notice(actor, info, p) or not area then return end
        if area[(info.x + vectors[dir][1])*32768 + info.z + vectors[dir][2]] then walk(actor, info, dir) end
    end)
end

local function build(config)
    local Trainer, rows = {}, {}
    function Trainer.watch(map, id, x, z, dir, sight, challenge, retired, stationary, sprite)
        local look = config.looks and config.looks[id]
        if look then
            return active(map, id, x, z, look, sight, challenge, retired, stationary, sprite, config.onSight)
        end
        watch(map, id, x, z, dir, sight, challenge, retired, stationary, sprite, config.onSight)
    end
    local place, onTalk = config.place or placement.place, config.onTalk or placement.onTalk
    -- Cache native records by identity. Rematches can use a separate record.
    local function record(spec, name, class, party)
        if rows[spec.id] then return rows[spec.id] end
        local defaults = config.classes and config.classes[class] or config.defaults or {1, 8}
        local text = not spec.fieldText and (spec.defeat or spec.after)
        local row = G.DefineTrainer(name, spec.intro or class, party, text or config.defeat or "Well played!",
            spec.ai or defaults[1], spec.moneyRate or defaults[2], spec.double)
        rows[spec.id] = assert(row, "Cannot register trainer " .. spec.id)
        return row
    end

    function Trainer.fight(npc, name, class, party, spec)
        if G.PartyCount() == 0 then
            Q.say(config.empty or "You need a Pokémon to battle!")
            return false
        end
        local custom = spec and spec.id and not spec.native and G.DefineTrainer
        if spec and spec.double then
            assert(custom and #party >= 2, "A double battle requires a registered team of at least two")
            if not canDouble() then
                Q.say(config.needTwo or "You need two Pokémon able to battle!")
                return false
            end
        end
        assert(custom or config.resolve, "Provide a trainer id or a native row selector")
        local row = custom and record(spec, name, class, party) or config.resolve(name, class, party)
        duel = {scene = Q.active(), row = row, party = party}
        local result = npc:battle(row, name, class, spec and spec.music, spec and spec.rivals)
        duel = nil
        if result == G.OUTCOME_WIN then
            return true, custom and not spec.fieldText and (spec.defeat or spec.after) ~= nil
        end
        if result == G.OUTCOME_LOSS or result == G.OUTCOME_DRAW then
            if spec and spec.onDefeat then spec.onDefeat() return false end
            if G.Whiteout() ~= 0 then Q.player:heal() end
        end
        return false
    end

    function Trainer.place(spec)
        local map, id = Q.map(spec.zone), spec.id
        assert(type(id) == "string" and id ~= "", "Missing trainer id")
        if spec.reward then
            assert(type(spec.rewardFlag) == "string" and spec.rewardFlag ~= "" and spec.rewardFlag ~= id,
                "Declare a separate rewardFlag for " .. id)
        end
        local function deliver()
            local complete, granted = claim(Q.data, spec.rewardFlag, spec.reward)
            if granted and spec.onReward then spec.onReward() end
            if not complete and spec.onPending then spec.onPending() end
        end
        local function retired()
            return (spec.leader and Q.data[spec.leader]) or (spec.when and not spec.when())
        end
        local function challenge(actor, opening)
            local again = Q.data[id]
            if again and spec.reward and not Q.data[spec.rewardFlag] then return deliver() end
            if retired() or (again and not (spec.rematch and spec.rematch())) then
                return Q.say(spec.after)
            end
            local npc = spec.npc
            if not npc then
                local info = actor:Inspect()
                if not info then return end
                npc = map:npc(info.object)
            end
            Q.say(opening or spec.before)
            local team, profile = spec.party, spec
            if again and spec.rematchParty then
                team = spec.rematchParty
                profile = {}
                for key, value in pairs(spec) do profile[key] = value end
                profile.id = id .. ":rematch:" .. #team
            end
            local won, spoke = Trainer.fight(npc, spec.name, spec.class, team, profile)
            if not won then return end
            Q.data[id] = true
            if not spoke then Q.say(spec.defeat or spec.after) end
            if spec.onVictory then spec.onVictory(not not again) end
            if not again and spec.reward then deliver() end
        end
        if spec.npc then
            local npc = spec.npc
            if map.trackTrainer then map.trackTrainer(id, nil, nil, spec.dir, spec.sight or 0, retired, false, npc, spec.lane) end
            onTalk(npc, challenge, spec.when)
            if (spec.sight or 0) > 0 then
                map:onStep(function(e)
                    if Q.active() or exploring() or Q.data[id] or retired() then return end
                    if spec.lane and (spec.dir <= 1 and e.x or e.z) ~= spec.lane then return end
                    local seen, why = npc:sightDistance(spec.sight, spec.dir)
                    if not seen then
                        if map.trackEvent then map.trackEvent("unseen", id, why or "sight check failed") end
                        return
                    end
                    Q.run(spec.scene or id, function()
                        local restore = config.onSight and config.onSight(spec.sprite, spec.class)
                        if approach(map, id, npc, spec.sight, spec.dir) then challenge() end
                        if restore then restore() end
                    end)
                end)
            end
            return
        end
        local refresh = place {zone = spec.zone, id = id, sprite = spec.sprite,
            x = spec.x, z = spec.z, dir = spec.dir, talk = challenge, when = spec.when}
        Trainer.watch(map, id, spec.x, spec.z, spec.dir, spec.sight or 0, challenge, retired, spec.stationary, spec.sprite)
        -- A second speaker can share the same battle record, flags and rewards.
        return refresh, challenge
    end
    return Trainer
end

return build --[[@as BuildTrainerKit]]
