local L = require("campaign.kanto_text")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local items, caught = require("data.items"), require("systems.services.kanto_caught")

local art, certificate = require("diploma_art"), require("zones.celadon.certificate")

-- Reduced certificate for the reward window.
local function diploma()
    local pixels = {["!"] = "\0\0\0\0"}
    for code, rgb in pairs(art.colors) do pixels[code] = string.pack(">I3B", rgb, 255) end
    local rgba = table.concat(certificate.unpackRows(art.icon)):gsub(".", pixels)
    return {width = 64, height = 48, rgba = rgba}
end

require("characters.actors").place {zone = 593, id = "celadon-designer", x = 4, z = 12, dir = 0, sprite = 52,
    talk = function()
        local count = caught()
        if not count then
            Q.say(L("diploma.i_cant_read_your_pok_dex"))
        elseif count < 150 then
            Q.say(L("diploma.im_the_game_designer_i_left"))
            Q.say(L("diploma.youve_caught_1_different_kanto_species", count))
        else
            local name = G.GetPlayer().name
            if not name or name == "" then name = L("diploma.trainer") end
            Q.say(L("diploma.you_caught_1_different_kanto_species", count))
            Q.say(L("diploma.congratulations_1_heres_your_diploma", name))
            if not Q.player:hasItem(items.shinyCharm) and
                not Q.player:receiveItem(items.shinyCharm, L("msg.54.679"), L("intro.key_items"), items.keyItemJingle) then
                Q.say(L("diploma.charm_full"))
            end
            local title = L("diploma.kanto_pok_dex_diploma")
            if art.colors then
                Q.reward(diploma(), title, L("diploma.1_2_species", name, count), items.keyItemJingle)
                if G.PixelScreen and certificate.show({title = title, name = name, lines = {L("diploma.for_completing_the_kanto_pok_dex"),
                    L("diploma.1_species_caught", count)}, signature = L("diploma.celadon_design_team")}, Q.data.oakBeaten) then return end
            end
            Q.say(L("diploma.1_nawarded_to_2_for_collecting", title, name, count))
        end
    end}
