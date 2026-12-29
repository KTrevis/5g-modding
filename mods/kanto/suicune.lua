-- Follow the north wind from Vermilion to Cerulean Cape.
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local actors, patrol = require("actors"), require("mods.actors.patrol")
local lighting, kit = require("field_lighting"), require("mods.cutscene-kit.cutscene")
local s = Q.data
local HARBOR, COAST, CAPE, CHALLENGE, CAUGHT = 0, 1, 2, 3, 4

-- Keep the other two beasts in their original slots, including their HP and status.
local function oldSlot()
    return ({"roamer2", "roamer", "roamer3"})[s.starterChoice1g or 1] or "roamer2"
end

-- Roamers store Speed fourth. Scripted battles take it last.
local function legacyTraits()
    local identity = s[oldSlot().."Identity"]
    if not identity or #identity ~= 15 then return end
    local packed = string.unpack("<I4", identity, 5)
    local function iv(shift) return (packed >> shift) & 31 end
    return {ivs={iv(0), iv(5), iv(10), iv(20), iv(25), iv(15)}}
end

local function caught()
    local key = oldSlot()
    s.suicuneStage = CAUGHT
    s[key.."Done"], s[key.."Route"], s[key.."Identity"] = true, nil, nil
end

Q.onReady(function()
    local key = oldSlot()
    local dex = G.DexCaught and G.DexCaught(245)
    if s.suicuneStage == CAUGHT or dex == 1 or (s[key.."Done"] and dex ~= 0) then
        caught()
    else
        s[key.."Route"] = nil
    end
end)

local function stage()
    if s.seviiNetwork == 7 then return s.suicuneStage or HARBOR end
end

local function decoration(spec, id, sprite)
    return patrol.SpawnNPC {zone=spec.zone, id=id, sprite=sprite, x=spec.x, z=spec.z, decoration=true}
end

-- The leap clears the pier or fence. Each following stride touches the water.
local function escape(spec, camera, runner)
    local sign = spec.step == HARBOR and -1 or 1
    local dir = sign == 1 and 3 or 2
    if camera then camera.pan(spec.x + sign*4, spec.z, 42) end
    local spray = decoration(spec, "suicune-spray", 0x3702)
    if spray then spray:Pose(0, 0, -4096, 0) end
    kit.animate(42, function(t)
        local u = t/42
        runner:Pose(dir, sign*math.floor(1024*u), math.floor(4*u*(1-u)*430 - 42*u), 0, true)
    end)
    for step=0,2 do
        local x = sign*(1024 + step*640)
        local frames = step == 2 and 28 or 18
        kit.animate(frames, function(t)
            local u = t/18
            if spray and t <= 18 then spray:Pose(math.floor((t-1)/5), x, -42, 0) end
            if spray and t == 19 then spray:Despawn() spray=nil end
            runner:Pose(dir, x + sign*math.floor(640*u), math.floor(4*u*math.max(0,1-u)*80)-42, 0, true)
        end)
    end
    if spray then spray:Despawn() end
    runner:Despawn()
end

local function reveal(mon, flee)
    local p, player = flee or mon:Inspect(), Q.player:position()
    local hidden = not mon
    local pan = hidden and 48 or 24
    lighting.shot(p.x, p.z, pan, function(camera, light)
        if hidden then
            kit.wait(pan)
            mon = decoration(flee, flee.id, 4374)
            if not mon then return end
            -- Rise through the grass before calling out.
            kit.animate(20, function(t)
                mon:Pose(1, 0, -math.floor(320*(1-t/20)^2), 0)
            end)
        else
            mon:Face(1)
        end
        kit.animate(78, function(t)
            if t == (hidden and 1 or 28) then G.PlayCry(245) end
            local pulse = math.min(t / 28, (78 - t) / 50)
            light(0x356fa5, math.floor(106 - 82 * pulse), math.floor(142 * pulse))
        end)
        if flee then
            escape(flee, camera, mon)
        end
        if camera then camera.pan(player.x, player.z, 22) kit.wait(22) end
    end)
    return mon ~= nil
end

local function sighting(spec)
    local function present() return stage() == spec.step end
    local function onPier()
        return patrol.GetNPC(spec.id) or decoration(spec, spec.id, 4374)
    end
    local function watch()
        if not present() then return Q.say(spec.hint) end
        local mon
        if spec.step == HARBOR then
            mon = onPier()
            if not mon then return end
        end
        Q.say(spec.before)
        if not reveal(mon, spec) then return end
        Q.say(spec.after)
        Q.say(spec.hint)
        s.suicuneStage = spec.step + 1
    end
    if spec.step == HARBOR then
        Q.map(spec.zone):onIdle(function()
            if not present() or not onPier() then return end
            local p = Q.player:position()
            if p and math.abs(p.x - spec.ex) <= 2 and math.abs(p.z - spec.ez) <= 1 then
                Q.run("suicune-pier", function()
                    local eusine = patrol.GetNPC(spec.id.."-eusine")
                    if eusine then eusine:Face(p.x > spec.ex and 3 or 2) end
                    watch()
                    if eusine then eusine:Face(0) end
                end)
            end
        end)
    end
    actors.place {zone=spec.zone, id=spec.id.."-eusine", x=spec.ex, z=spec.ez, dir=0, sprite=0x3124,
        when=function() return present() or stage() == spec.step + 1 end, talk=watch}
end

sighting {
    step=HARBOR, zone=650, id="suicune-port", x=138, z=290, ex=140, ez=289,
    before="Eusine: Shh! See that mane? I've followed Suicune all the way from Johto. This is the closest I've ever been!",
    after="Eusine: Did you see it turn? It looked straight at you!",
    hint="Eusine: A sailor saw it running over the waves off Route 14. Meet me on the grassy bank by the sea!",
}
sighting {
    step=COAST, zone=530, id="suicune-coast", x=213, z=358, ex=212, ez=363,
    before="Eusine: Shh... Look at the tall grass by the fence. Something moved!",
    after="Eusine: It's heading out to sea! Up north, I know a quiet cape where the sea comes right up to a little cottage.",
    hint="Eusine: Cross Nugget Bridge and follow Route 25 east. I'll meet you past Bill's cottage!",
}

local function atCape()
    return stage() == CAPE or stage() == CHALLENGE
end

local function welcome()
    if stage() == CHALLENGE then return Q.say("Eusine: Go on. Suicune is waiting for you.") end
    local mon = patrol.GetNPC("cape-suicune")
    if not mon then return end
    Q.say("Eusine: For ten years I've chased that north wind. Now, for once, it's perfectly still.")
    reveal(mon)
    Q.say("Eusine: I think I finally understand. It came here to meet you. Go on!")
    s.suicuneStage = CHALLENGE
end

actors.place {zone=469, id="cape-eusine", x=238, z=31, dir=3, sprite=0x3124,
    when=function() return atCape() or stage() == CAUGHT end,
    talk=function()
        if stage() == CAUGHT then
            return Q.say("Eusine: Say hello to Suicune for me. I still smile every time the north wind blows.")
        end
        welcome()
    end}

actors.place {zone=469, id="cape-suicune", x=241, z=29, dir=1, sprite=4374,
    when=atCape, talk=function(mon)
        if stage() == CAPE then welcome() end
        if stage() ~= CHALLENGE or Q.ask("Suicune stands its ground. Challenge Suicune?") ~= 1 then return end
        G.PlayCry(245)
        if Q.wildBattle(245, 65, nil, 1143, legacyTraits()) == G.OUTCOME_CAUGHT then
            caught()
            mon:Despawn()
        end
    end}
