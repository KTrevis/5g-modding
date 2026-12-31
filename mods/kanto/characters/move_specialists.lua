local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local specialists = {}
local hiddenMachines = {[15]=true, [19]=true, [57]=true, [70]=true, [127]=true, [291]=true}

local function selectMember(prompt)
    local mon, why = Q.choosePokemon(prompt, function(member)
        if member.isEgg == 0 then return member:Name() or L("move_specialists.pok_mon") end
    end)
    if why == "empty" then Q.say(L("move_specialists.come_back_with_a_pok_mon")) end
    return mon
end

local function selectMove(mon, deleting)
    -- Engines without PP Up access cannot safely reorder or replace moves.
    if mon.ppUp1 == nil then
        Q.say(L("move_specialists.i_cant_help_this_pok_mon"))
        return
    end
    local labels, names = {}, {}
    for i = 1, 4 do
        local move = mon["move" .. i]
        if move == 0 then break end
        names[i] = G.MoveName and G.MoveName(move) or L("move_specialists.move_1", i)
        labels[i] = L("move_specialists.1_2_pp", names[i], mon["pp" .. i])
    end
    if deleting and #labels < 2 then
        Q.say(L("move_specialists.a_pok_mon_must_keep_at"))
        return
    end
    local slot = Q.choose(L("move_specialists.which_move_should_it_forget"), labels)
    if not slot or not names[slot] or not mon:IsValid() then return end
    if not deleting and hiddenMachines[mon["move" .. slot]] then
        Q.say(L("move_specialists.i_cant_replace_an_hm_move"))
        return
    end
    if Q.ask(L("move_specialists.forget_1", names[slot])) ~= 1 or not mon:IsValid() then return end
    return slot, names[slot]
end

function specialists.forget()
    if Q.ask(L("move_specialists.im_the_move_deleter_i_can")) ~= 1 then return end
    local mon = selectMember(L("move_specialists.which_pok_mon_should_forget_a"))
    if not mon then return end
    local slot, name = selectMove(mon, true)
    if not slot then return end
    -- Match POKE_TOOL_DeleteMoveSlot. No yields during the slot updates.
    for i = slot, 3 do
        for _, key in ipairs({"move", "pp", "ppUp"}) do
            mon[key .. i] = mon[key .. (i + 1)]
        end
    end
    mon.move4, mon.pp4, mon.ppUp4 = 0, 0, 0
    Q.say(L("move_specialists.1_forgot_2", (mon:Name() or L("move_specialists.your_pok_mon")), name))
end

-- Commit any payment only after all choices and validity checks. No yields
-- between payment and updating the move, PP Ups and PP.
function specialists.teach(mon, move, name, pay)
    local slot
    for i = 1, 4 do
        local current = mon["move" .. i]
        if current == move then Q.say(L("move_specialists.it_already_knows_1", name)) return end
        if current == 0 and not slot then slot = i end
    end
    slot = slot or selectMove(mon, false)
    if not slot or not mon:IsValid() then return end
    local pp = G.GetMove(move).pp
    if pay and not pay() then return end
    mon["move" .. slot] = move
    if mon["ppUp" .. slot] ~= nil then mon["ppUp" .. slot] = 0 end
    mon["pp" .. slot] = pp
    return true
end

function specialists.tutor(key, move, name, hint, compatible)
    return function()
        if Q.data[key] then return Q.say(hint) end
        if Q.ask(L("move_specialists.i_can_teach_1_once_shall", name)) ~= 1 then return end
        local mon = selectMember(L("move_specialists.who_should_learn_1", name))
        if not mon then return end
        if not compatible(mon) then return Q.say(L("move_specialists.that_pok_mon_cant_learn_1", name)) end
        if not specialists.teach(mon, move, name) then return end
        Q.data[key] = true
        Q.say(L("move_specialists.1_learned_2", (mon:Name() or L("move_specialists.your_pok_mon")), name))
    end
end

function specialists.machine(move)
    return function(mon)
        local methods = G.SpeciesLearns(mon.species, mon.form, move, 0)
        return methods and methods >= 0 and methods & 2 ~= 0
    end
end

return specialists
