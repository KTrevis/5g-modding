-- Only route encounters are repeatable. Story, Gym and indoor battles keep
-- their normal retirement rules. Old saves can pick up the device at any time.
local Q = require("mods.scenario-kit.quest")
local routes = {}
for _, zone in ipairs({451,454,468,469,495,509,514,515,521,524,527,530,533,536,539,542,725,740,741,747,810,812,814,815,816,870,888}) do
    routes[zone] = true
end
-- Outdoor island maps also contain story battles. Only the regular
-- trainers on their routes respond to the VS Seeker.
local function eligible(spec)
    return routes[spec.zone] and (spec.zone < 810 or spec.zone == 888 or spec.seviiRematch)
end
local function recharge()
    if Q.data.vsSeeker and (Q.data.seekerSteps or 0) > 0 then Q.data.seekerSteps = Q.data.seekerSteps - 1 end
end
local function offer()
    if not Q.data.vsSeeker then return false end
    if (Q.data.seekerSteps or 0) > 0 then
        Q.say("VS Seeker: " .. Q.data.seekerSteps .. " more steps on the routes to recharge.")
        return false
    end
    return Q.ask("Your VS Seeker lit up! Challenge this Trainer again?") == 1
end
-- Keep each trainer's species and moves. Build a separate team on demand
-- so the first battle stays unchanged, even after a loss or a new game.
local function teamForReturn(party)
    local bonus = Q.data.seviiComplete and 15 or Q.data.leagueChampion and 10 or 5
    local team = {}
    for i, original in ipairs(party) do
        local mon = {table.unpack(original)}
        mon[2] = math.min(100, mon[2] + bonus)
        team[i] = mon
    end
    return team
end
local function install(trainer)
    local place = trainer.place
    function trainer.place(spec)
        if eligible(spec) and not spec.leader and not spec.rematch then
            local victory = spec.onVictory
            local customTeam = spec.rematchParty
            spec.rematch = function()
                if not offer() then return false end
                spec.rematchParty = customTeam or teamForReturn(spec.party)
                return true
            end
            spec.onVictory = function(again)
                if again then
                    Q.data.seekerSteps = 100
                    Q.data.returnWins = (Q.data.returnWins or 0) + 1
                end
                if victory then victory(again) end
            end
        end
        return place(spec)
    end
    return trainer
end
local function register()
    for zone in pairs(routes) do Q.map(zone):onStep(recharge) end
    require("actors").place {zone=547,id="vs-coach",sprite=26,x=5,z=13,dir=1,talk=function()
        if not Q.data.vsSeeker then
            if Q.ask("I organize return matches. Would you like a VS Seeker?") ~= 1 then return end
            Q.data.vsSeeker, Q.data.seekerSteps = true, 0
            Q.say("You received the VS Seeker! It switches on when you talk to a Trainer you've beaten on a route.")
        end
        Q.say("After a win, walk 100 steps on the routes to recharge. Return matches won: " .. (Q.data.returnWins or 0) .. ".")
    end}
end
return {install=install, register=register}
