local L = require("campaign.kanto_text")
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
            bonusItem=50, bonus=L("sevii_clock.under_1_00", limits[i]), bonusClaimed=state["towerCandy"..i],
        }
    end
    return show(L("sevii_clock.trainer_tower"),L("sevii_clock.one_time_rewards"),rows,
        {L("sevii_clock.course"),L("sevii_clock.best_time"),L("sevii_clock.first_clear"),L("sevii_clock.rare_candy")})
end

local function rewards(mode,name,prize,state,minutes)
    local title=state["towerCandy"..mode] and L("sevii_clock.all_rewards_claimed") or
        (state["towerAward"..mode] and L("sevii_clock.1_reward_left") or L("sevii_clock.one_time_rewards"))
    return show(name,title,{
        {item=prize[1],label=L("sevii_clock.clear"),value=L("sevii_clock.any_time"),
         status=state["towerAward"..mode] and L("sevii_clock.claimed") or prize[2]},
        {item=50,label=L("sevii_clock.under"),value=minutes..":00.00",
         status=state["towerCandy"..mode] and L("sevii_clock.claimed") or L("sevii_clock.rare_candy")},
    })
end

return {format=clock, board=board, rewards=rewards}
