local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local items, caught = require("items"), require("kanto_caught")

local art, certificate = require("diploma_art"), require("certificate")

-- Reduced certificate for the reward window.
local function diploma()
    local pixels = {["!"] = "\0\0\0\0"}
    for code, rgb in pairs(art.colors) do pixels[code] = string.pack(">I3B", rgb, 255) end
    local rgba = table.concat(certificate.unpackRows(art.icon)):gsub(".", pixels)
    return {width = 64, height = 48, rgba = rgba}
end

require("actors").place {zone = 593, id = "celadon-designer", x = 4, z = 12, dir = 0, sprite = 52,
    talk = function()
        local count = caught()
        if not count then
            Q.say("I can't read your Pokédex. Let me try again in a minute.")
        elseif count < 150 then
            Q.say("I'm the game designer. I left room on this diploma for one more name. Yours!")
            Q.say("You've caught " .. count .. " different Kanto species. Come show me your Pokédex when you reach 150.")
        else
            local name = G.GetPlayer().name
            if not name or name == "" then name = "Trainer" end
            Q.say("You caught " .. count .. " different Kanto species! When I designed this game, I wondered who'd make it this far.")
            Q.say("Congratulations, " .. name .. "! Here's your diploma.")
            local title = "Kanto Pokédex Diploma"
            if art.colors then
                Q.reward(diploma(), title, name .. "  -  " .. count .. " species", items.keyItemJingle)
                if G.PixelScreen and certificate.show({title = title, name = name, lines = {"For completing the Kanto Pokédex",
                    count .. " species caught"}, signature = "Celadon Design Team"}, Q.data.oakBeaten) then return end
            end
            Q.say(title .. "\nAwarded to " .. name .. " for collecting " .. count .. " species. Signed by the Celadon design team.")
        end
    end}
