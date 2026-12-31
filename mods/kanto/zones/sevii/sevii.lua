local L = require("campaign.kanto_text")
local Q, actors = require("mods.scenario-kit.quest"), require("characters.actors")
local items = require("data.items")
local state = Q.data


local function person(zone, id, sprite, x, z, talk, when, dir)
    actors.place {zone=zone, id="sevii-" .. id, sprite=sprite, x=x, z=z, dir=dir or 1, when=when,
        talk=type(talk) == "function" and talk or function() Q.say(talk) end}
end

local function house(zone, sprite, talk)
    person(zone, "house-" .. zone, sprite, 4, 8, talk)
end

local function guidance()
    if not state.seviiTrip then return Q.say(L("sevii.bill_is_arranging_a_trip_from")) end
    if state.seviiTrip == 1 then return Q.say(L("sevii.the_game_corner_is_on_two")) end
    if state.seviiNetwork == 7 then return Q.say(L("sevii.celio_linked_the_network_machine_to")) end
    Q.say(L("sevii.talk_to_celio_at_the_net"))
end

local ferry = require("systems.travel.ferry")(require("zones.sevii.sevii_network").access)
person(828, "purser", 12571, 12, 6, ferry)

local function gift(id, name, key, value)
    if not Q.player:receiveItem(id) then return Q.say(L("sevii.make_room_in_your_bag_ill")) end
    state[key] = value
    Q.reward(id, name, L("sevii.sevii_islands"), items.keyItemJingle)
end

person(811, "player", 11, 17, 51, L("sevii.the_game_corner_is_east_of"), nil, 3)
person(814, "pilot", 63, 63, 56, L("sevii.i_used_to_have_this_pier"))
require("zones.sevii.sevii_daycare")(person, house)
house(861, 44, L("sevii.nothing_ever_happens_here_they_say"))
house(863, 26, L("sevii.my_neighbor_insisted_on_measuring_me"))

local Shop = require("mods.shop-kit.shop")(Q)
for _, zone in ipairs({840, 848, 860, 866}) do
    house(zone, 77, Shop.counter {
        prompt=L("sevii.what_do_you_need_for_the"),
        offers={
            {item=2, label=L("sevii.ultra_ball"), price=1200}, {item=25, label=L("sevii.hyper_potion"), price=1200},
            {item=28, label=L("sevii.revive"), price=1500}, {item=77, label=L("sevii.max_repel"), price=700},
            {item=78, label=L("sevii.escape_rope"), price=550},
        },
        success=L("sevii.safe_travels"), funds=L("sevii.youre_a_little_short"), failed=L("sevii.check_the_space_in_your_bag"),
    })
end

for _, zone in ipairs({833, 838, 853}) do
    person(zone, "dispatch-" .. zone, 52, 3, 12, guidance, nil, 3)
end

require("zones.sevii.sevii_expeditions")(person, gift)
