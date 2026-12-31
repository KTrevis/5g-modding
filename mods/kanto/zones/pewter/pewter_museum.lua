local L = require("campaign.kanto_text")
local Q = require("mods.scenario-kit.quest")
local World = require("mods.world-kit.world")
local Economy = require("mods.shop-kit.economy")
local actors, items = require("characters.actors"), require("data.items")
local state, lobby, upstairs = Q.data, Q.map(444), Q.map(445)

-- The partition at x=13 has two openings. The east entrance leads
-- directly to the research room, independently of admission.
local function closed() return not state.museumTicket end
local doors = World.line(13, 5, 2, true, closed)
actors.onEnter(444, function()
    -- A pre-ticket save may load inside the gallery or return from upstairs.
    -- Keep the exit usable even with an empty wallet.
    local p = Q.player:position()
    if p and p.x and p.x <= 13 then state.museumTicket = true end
    return doors()
end)
Q.map(443):onEnter(function() state.museumTicket = nil end)

local function admit()
    if not closed() then return Q.say(L("pewter_museum.take_plenty_of_time_to_look")) end
    if Q.ask(L("pewter_museum.its_50_for_a_childs_ticket")) == 1 then
        local paid, reason = Economy.transaction(Economy.money, 50, function()
            state.museumTicket = true
            if doors() then return true end
            state.museumTicket = nil
            doors()
            return false
        end)
        if paid then return Q.say(L("pewter_museum.thats_50_thank_you_enjoy_the")) end
        Q.say(reason == "funds" and L("pewter_museum.you_dont_have_enough_money") or L("pewter_museum.i_cant_open_the_doors_please"))
    end
    Q.say(L("pewter_museum.come_again"))
end
actors.place {id = "museum-tickets", zone = 444, x = 16, z = 6, sprite = 12576, dir = 2, talk = admit}
lobby:onStep(function(e)
    if closed() and e.x == 14 and (e.z == 5 or e.z == 6) then
        Q.run("museum-admission", function()
            admit()
            if closed() then Q.player:walkTo(15, e.z) end
        end)
    end
end)
for z = 5, 6 do lobby:onInteract(13, z, admit, closed) end
lobby:onInteract(17, 6, function()
    if Q.player:position().x < 17 then return admit() end
    if Q.ask(L("pewter_museum.you_cant_sneak_in_the_back")) == 1 then
        Q.say(L("pewter_museum.theres_a_lab_trying_to_bring"))
    else
        Q.say(L("pewter_museum.amber_is_fossilized_tree_sap"))
    end
end)

actors.place {id = "museum-amber", zone = 444, x = 22, z = 5, sprite = 12576, dir = 1,
    talk = function()
        if state.gotOldAmber then return Q.say(L("pewter_museum.shh_get_the_old_amber_checked")) end
        Q.say(L("pewter_museum.shh_i_think_this_amber_contains"))
        Q.say(L("pewter_museum.my_colleagues_wont_listen_will_you"))
        if not Q.player:receiveItem(items.oldAmber) then return Q.say(L("pewter_museum.you_dont_have_space_for_this")) end
        state.gotOldAmber = true
        Q.reward(items.oldAmber, L("pewter_museum.old_amber"), L("pewter_museum.added_to_the_bag"), items.keyItemJingle)
        Q.say(L("pewter_museum.you_received_the_old_amber"))
    end}
lobby:onInteract(24, 7, function() Q.say(L("pewter_museum.the_amber_is_clear_and_golden")) end,
    function() return not state.gotOldAmber end)
-- The models in Black's gallery reverse the original display order.
lobby:onInteract(7, 5, function() Q.say(L("pewter_museum.kabutops_once_lived_in_prehistoric_seas")) end)
lobby:onInteract(7, 9, function() Q.say(L("pewter_museum.aerodactyl_once_flew_through_prehistori")) end)

local function visitor(zone, id, sprite, x, z, dir, text)
    actors.place {zone = zone, id = id, sprite = sprite, x = x, z = z, dir = dir,
        talk = function() Q.say(text) end}
end
visitor(444, "museum-admirer", 44, 9, 5, 2, L("pewter_museum.that_is_one_magnificent_fossil"))
visitor(444, "museum-researcher", 12576, 27, 8, 2, L("pewter_museum.were_proud_of_our_two_fossils"))
-- FireRed's tutor shares the research room with the fossil scientists.
local specialists = require("characters.move_specialists")
actors.place {zone = 444, id = "museum-tutor", sprite = 12576, x = 26, z = 5, dir = 3,
    talk = specialists.tutor("taughtSeismicToss", 69, L("pewter_museum.seismic_toss"),
        L("pewter_museum.seismic_toss_deals_damage_equal_to"), specialists.machine(69))}

visitor(445, "museum-moon", 11, 5, 9, 0, L("pewter_museum.a_moon_stone_whats_so_special"))
visitor(445, "museum-landing", 69, 3, 5, 3, L("pewter_museum.july_20_1969_the_first_moon"))
visitor(445, "museum-space", 12576, 10, 5, 1, L("pewter_museum.we_have_a_space_exhibit_now"))
visitor(445, "museum-daughter", 9, 16, 9, 3, L("pewter_museum.i_want_a_pikachu_its_so"))
visitor(445, "museum-father", 64, 17, 9, 2, L("pewter_museum.yes_a_pikachu_soon_i_promise"))
upstairs:onInteract(6, 8, function() Q.say(L("pewter_museum.meteorite_from_mt_moon_could_this")) end)
upstairs:onInteract(15, 8, function() Q.say(L("pewter_museum.space_shuttle_columbia")) end)
