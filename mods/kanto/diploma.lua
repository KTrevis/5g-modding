local Q, G = Mod.Quest(), Mod.Game
local items, caught = require("items"), require("kanto_caught")

-- Parchment with a gold border and a wax seal, drawn at twice the grid size.
local function diploma()
    local palette = {
        ["."] = "\0\0\0\0", k = "\87\48\40\255", g = "\230\164\54\255",
        p = "\255\249\210\255", r = "\188\38\55\255", b = "\44\77\107\255",
    }
    local rows = {
        "kkkkkkkkkkkkkkkkkkkkkkkk", "kggggggggggggggggggggggk",
        "kgkppppppppppppppppppkgk", "kgppppppppppppppppppppgk",
        "kgppppbbbbbbbbbbbbppppgk", "kgppppppppppppppppppppgk",
        "kgppggggggggggggggggppgk", "kgppppppppppppppppppppgk",
        "kgpppbbbbbbbbbbbbbbpppgk", "kgppppppppppppppppppppgk",
        "kgppppbbbbbbbbbbbbppppgk", "kgpppppppppppppkkkppppgk",
        "kgppppppppppppkrrrkpppgk", "kgpppbbpbbpppkrgggrkppgk",
        "kgkppppppppppkrgggrkpkgk", "kgggggggggggggkrrrkggggk",
        "kkkkkkkkkkkkkkgkkkgkkkkk", ".............grr.rrg....",
        ".............gr...rg....",
    }
    local bytes = {}
    for _, row in ipairs(rows) do
        local line = row:gsub(".", function(c) return palette[c]:rep(2) end)
        bytes[#bytes + 1] = line .. line
    end
    return {width = 48, height = #rows * 2, rgba = table.concat(bytes)}
end

require("actors").place {zone = 593, id = "celadon-designer", x = 4, z = 12, dir = 1, sprite = 52,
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
            Q.reward(diploma(), title, name .. "  -  " .. count .. " species", items.keyItemJingle)
            -- The two-screen layout does not draw the reward card.
            Q.say(title .. "\nAwarded to " .. name .. " for collecting " .. count .. " species. Signed by the Celadon design team.")
        end
    end}
