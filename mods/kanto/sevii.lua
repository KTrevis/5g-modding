local Q, actors = require("mods.scenario-kit.quest"), require("actors")
local items = require("items")
local state = Q.data


local function person(zone, id, sprite, x, z, talk, when)
    actors.place {zone=zone, id="sevii-" .. id, sprite=sprite, x=x, z=z, dir=1, when=when,
        talk=type(talk) == "function" and talk or function() Q.say(talk) end}
end

local function house(zone, sprite, talk)
    person(zone, "house-" .. zone, sprite, 4, 8, talk)
end

local function guidance()
    if not state.seviiTrip then return Q.say("Bill is arranging a trip from Cinnabar Island.") end
    if state.seviiTrip == 1 then return Q.say("The Game Corner is on Two Island. Berry Forest lies west of Three Island.") end
    if state.seviiNetwork == 7 then return Q.say("Celio linked the Network Machine to Hoenn!") end
    Q.say("Talk to Celio at the Net Center on One Island.")
end

person(828, "purser", 67, 12, 6, function()
    Q.say("From the left, the first gate is Cinnabar. The next seven take you to islands One through Seven, in order.")
    guidance()
end)

local function gift(id, name, key, value)
    if not Q.player:receiveItem(id) then return Q.say("Make room in your Bag. I'll hold on to your prize.") end
    state[key] = value
    Q.reward(id, name, "Sevii Islands", items.keyItemJingle)
end

person(811, "player", 11, 17, 51, "The Game Corner is east of the Pokémon Center. Look for the last door.")
person(814, "pilot", 63, 63, 56, "I used to have this pier to myself. Now I have to reel in my line every time a ferry docks!")
require("sevii_daycare")(person, house)
house(861, 44, "Nothing ever happens here, they say. Have they seen the valley or the pattern in the forest? Our island keeps its history outdoors.")
house(863, 26, "My neighbor insisted on measuring me before breakfast. Exactly 67 inches! I think she wanted to test her ruler.")

local Shop = require("mods.shop-kit.shop")(Q)
for _, zone in ipairs({840, 848, 860, 866}) do
    house(zone, 77, Shop.counter {
        prompt="What do you need for the crossing?",
        offers={
            {item=2, label="Ultra Ball", price=1200}, {item=25, label="Hyper Potion", price=1200},
            {item=28, label="Revive", price=1500}, {item=77, label="Max Repel", price=700},
            {item=78, label="Escape Rope", price=550},
        },
        success="Safe travels!", funds="You're a little short.", failed="Check the space in your Bag.",
    })
end

for _, zone in ipairs({833, 838, 853}) do
    person(zone, "dispatch-" .. zone, 52, 3, 12, guidance)
end

require("sevii_expeditions")(person, gift)
