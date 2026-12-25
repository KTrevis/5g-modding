-- Elapsed time and records are stored in centiseconds, including battles.
local G = Mod.Game
local function clock(t)
    return string.format("%02d:%02d.%02d", t//6000, t//100%60, t%100)
end

local function board(formats,best,prizes,state)
    if not G.RecordBoard then return false end
    local rows = {}
    for i,name in ipairs(formats) do
        local time = best(i)
        rows[i] = {
            label=name, value=time and clock(time) or "--:--.--", item=prizes[i][1],
            status=state["towerAward"..i] and "Received" or prizes[i][2],
        }
    end
    -- Ignore the initial A press and wait for the closing button to be
    -- released before the desk becomes interactive again.
    local previous,closing = 3,false
    while true do
        local held = G.RecordBoard("Trainer Tower", "Personal bests  /  8 floors", rows)
        if not held then return false end
        if held & ~previous & 3 ~= 0 then closing=true end
        if closing and held & 3 == 0 then return true end
        previous=held
        coroutine.yield()
    end
end
return {format=clock, board=board}
