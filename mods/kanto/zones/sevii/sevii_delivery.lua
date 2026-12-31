local L = require("campaign.kanto_text")
local Q, I = require("mods.scenario-kit.quest"), require("data.items")
local actors, keys = require("characters.actors"), require("zones.sevii.sevii_items")
local s = Q.data
Q.onReady(keys.migrate)

-- Local distribution in the seven upstairs link rooms. All couriers share
-- one claim per ticket. Legacy event unlocks are handled by keys.migrate.
local served -- FireRed keeps the courier in place until the room is reloaded.
local function waiting()
    return s.seviiNetwork == 7 and not (s.mysticTicket and s.auroraTicket)
end
local function deliver()
    if not keys.migrate() then return Q.say(L("sevii_delivery.make_some_room_in_your_bag")) end
    if not waiting() then return Q.say(L("sevii_delivery.ive_delivered_all_your_mystery_gifts")) end
    local first = not s.mysticTicket
    local id = first and I.mysticTicket or I.auroraTicket
    local destination = first and L("sevii_delivery.navel_rock") or L("sevii_delivery.birth_island")
    if Q.ask(L("sevii_delivery.mystery_gift_delivery_would_you_like", destination)) ~= 1 then
        return Q.say(L("sevii_delivery.ill_keep_your_ticket_safe"))
    end
    if not keys.give(id) then return end
    if first then s.mysticTicket = true else s.auroraTicket = true end
    served = true
    keys.show(id)
    Q.say(L("sevii_delivery.show_your_ticket_at_vermilion_harbor", destination))
    if waiting() then return Q.say(L("sevii_delivery.theres_one_more_delivery_for_you")) end
end
for _,zone in ipairs({830,834,839,847,854,859,865}) do
    actors.onEnter(zone, function() served = nil end)
    actors.place {id="sevii-gift-"..zone,zone=zone,sprite=67,x=5,z=10,dir=1,talk=deliver,
        when=function() return waiting() or served end}
end
