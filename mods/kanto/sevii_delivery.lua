local Q, I = require("mods.scenario-kit.quest"), require("items")
local actors, keys = require("actors"), require("sevii_items")
local s = Q.data
Q.onReady(keys.migrate)

-- Local distribution in the seven upstairs link rooms. All couriers share
-- one claim per ticket. Legacy event unlocks are handled by keys.migrate.
local served -- FireRed keeps the courier in place until the room is reloaded.
local function waiting()
    return s.seviiNetwork == 7 and not (s.mysticTicket and s.auroraTicket)
end
local function deliver()
    if not keys.migrate() then return Q.say("Make some room in your Bag for your delivery.") end
    if not waiting() then return Q.say("I've delivered all your Mystery Gifts.") end
    local first = not s.mysticTicket
    local id = first and I.mysticTicket or I.auroraTicket
    local destination = first and "Navel Rock" or "Birth Island"
    if Q.ask("Mystery Gift delivery! Would you like your ferry ticket to "..destination.."?") ~= 1 then
        return Q.say("I'll keep your ticket safe.")
    end
    if not keys.give(id) then return end
    if first then s.mysticTicket = true else s.auroraTicket = true end
    served = true
    keys.show(id)
    Q.say("Show your ticket at Vermilion Harbor. Enjoy your trip to "..destination.."!")
    if waiting() then return Q.say("There's one more delivery for you. Speak to me again.") end
end
for _,zone in ipairs({830,834,839,847,854,859,865}) do
    actors.onEnter(zone, function() served = nil end)
    actors.place {id="sevii-gift-"..zone,zone=zone,sprite=67,x=5,z=10,dir=1,talk=deliver,
        when=function() return waiting() or served end}
end
