-- Red's full-health Safari encounters. Two random DV bytes determine Speed
-- and HP. Black keeps the actual wild Pokémon on capture.
local rules = {}

-- A failed throw still costs one ball. Neither bait nor rocks use stock.
function rules.cost(action)
    return action == 1 and 1 or 0
end

-- A successful capture takes precedence over either escape. Use the Safari
-- Ball item only for a throw. Bait and rocks never invoke native capture.
function rules.resolve(action, remaining, caught, flee)
    local ball = action == 1 and 5 or 0
    if caught then return ball, 0 end
    if action == 4 or remaining == 0 then return ball, 1 end
    return ball, flee and 2 or 0
end

function rules.new(base, level)
    local ad, ss = math.random(256)-1, math.random(256)-1
    local hpDV = (ad>>4&1)*8 + (ad&1)*4 + (ss>>4&1)*2 + (ss&1)
    local hp = (base.hp+hpDV)*2*level//100 + level + 10
    return {
        speed = (base.speed+(ss>>4))*2*level//100 + 5,
        base = base.catchRate, rate = base.catchRate,
        factor = math.min(255, (hp*255//12)//math.max(1,hp//4)),
        turns = 0, mood = "watching",
    }
end

function rules.throw(s, action)
    if action == 1 then
        local caught = math.random(151)-1 <= s.rate and math.random(256)-1 <= s.factor
        if caught then return true, 3 end
        local shake = (s.rate*100//150)*s.factor//255
        return false, shake < 10 and 0 or shake < 30 and 1 or shake < 70 and 2 or 3
    end
    local mood = action == 2 and "eating" or "angry"
    s.turns = math.min(255, (s.mood == mood and s.turns or 0) + math.random(5))
    s.mood = mood
    s.rate = action == 2 and s.rate//2 or math.min(255,s.rate*2)
end

function rules.flees(s)
    -- Red decrements before the escape roll. Only anger restores catch rate.
    if s.turns > 0 then
        s.turns = s.turns-1
        if s.turns == 0 then
            if s.mood == "angry" then s.rate = s.base end
            s.mood = "watching"
        end
    end
    local limit = s.speed*2
    if limit >= 256 then return true end
    if s.mood == "eating" then limit = limit//4 end
    if s.mood == "angry" then limit = math.min(255,limit*2) end
    return math.random(256) <= limit
end
return rules --[[@as SafariRules]]
