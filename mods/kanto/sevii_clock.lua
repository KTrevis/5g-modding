-- Elapsed time and records are stored in centiseconds, including battles.
local G = Mod.Game
local function clock(t)
    return string.format("%02d:%02d.%02d", t//6000, t//100%60, t%100)
end

local function show(title,subtitle,rows,headings)
    if not G.RecordBoard then return false end
    -- Ignore the initial A press and wait for the closing button to be
    -- released before the desk becomes interactive again.
    local previous,closing = 3,false
    while true do
        local held = G.RecordBoard(title,subtitle,rows,headings)
        if not held then return false end
        if held & ~previous & 3 ~= 0 then closing=true end
        if closing and held & 3 == 0 then return true end
        previous=held
        coroutine.yield()
    end
end

local function board(formats,best,prizes,state,limits)
    local rows = {}
    for i,name in ipairs(formats) do
        local time = best(i)
        rows[i] = {
            label=name, value=time and clock(time) or "--:--.--", item=prizes[i][1],
            status=prizes[i][2], claimed=state["towerAward"..i],
            bonusItem=50, bonus="Under "..limits[i]..":00", bonusClaimed=state["towerCandy"..i],
        }
    end
    return show("Trainer Tower","One-time rewards",rows,
        {"Course","Best time","First clear","Rare Candy"})
end

local function rewards(mode,name,prize,state,minutes)
    local title=state["towerCandy"..mode] and "All rewards claimed" or
        (state["towerAward"..mode] and "1 reward left" or "One-time rewards")
    return show(name,title,{
        {item=prize[1],label="Clear",value="Any time",
         status=state["towerAward"..mode] and "Claimed" or prize[2]},
        {item=50,label="Under",value=minutes..":00.00",
         status=state["towerCandy"..mode] and "Claimed" or "Rare Candy"},
    })
end

return {format=clock, board=board, rewards=rewards}
