-- The field menu draws this view on the UI thread, without entering a mod VM.
-- Native 22 × 24 notebook. Dots are transparent, # is the outline.
local notebook = table.concat {
    "...##################.",
    "..#lppppppppppppppppl#",
    "..#bllllllllllllllllb#",
    "..#sllllllllllllllllb#",
    ".###slllllllllllllllb#",
    "#pppp#llssssssssssllb#",
    ".###slllswwwwwwwwsllb#",
    "..#sllllswwwwwwwwsllb#",
    "..#sllllsppppppppsllb#",
    "..#sllllssssssssssllb#",
    ".###slllllllllllllllb#",
    "#pppp#llllllllllllllb#",
    ".###sbbbbbbbbbbbbbbbs#",
    "..#sbbbbpppppppppbbbs#",
    "..#sbbbbbbbbbbbbbbbbs#",
    "..#sbbbbppppppbbbbbbs#",
    ".###sbbbbbbbbbbbbbbbs#",
    "#pppp#bbbbbbbbbbbbbbs#",
    ".###sbbbbbbbbbbbbbbbs#",
    "..#ssssssssssssssssss#",
    "..#pppppppppppbbbppps#",
    "..#swwwwwwwwwwbbbwwps#",
    "...###########bsb####.",
    "..............s.s.....",
}

local states = {
    AVAILABLE = {"Available", "94EE18"},
    ACTIVE = {"In progress", "00D5C5"},
    COMPLETED = {"Ready to turn in", "FFDE31"},
    REWARDED = {"Completed", "9C9C9C"},
}

-- Header, then five fields per list row. Detail blocks use a style byte
-- followed by text. Protect separators even in mod-supplied translations.
return function(entries)
    if #entries == 0 then return "" end
    local view = {
        "JOURNAL", "Quest Journal", notebook,
        "Current", "Completed",
        "No current quests.", "No completed quests.",
    }
    local function clean(text) return (text:gsub("[%z\31]", " ")) end
    for _, entry in ipairs(entries) do
        local state = states[entry.status]
        local detail = {}
        local function block(style, text)
            if text and text ~= "" then detail[#detail + 1] = style .. clean(text) end
        end
        block("T", entry.title)
        block("D", entry.description)
        block("H", "OBJECTIVES")
        for _, task in ipairs(entry.objectives) do
            block("O", ("%d/%d  %s"):format(task.current, task.total, task.text))
        end
        local r = entry.reward
        if r then
            block("I", tostring(r.item or 0))
            block("R", "REWARD")
            local name = r.title or (r.kind == "pokedex" and "Pokédex" or "Item #" .. r.item)
            block("O", (r.count > 1 and r.count .. " x " or "") .. name)
        end
        view[#view + 1] = entry.status == "REWARDED" and "archive" or "current"
        view[#view + 1] = state[1]
        view[#view + 1] = state[2]
        view[#view + 1] = clean(entry.title)
        view[#view + 1] = table.concat(detail, "\31")
    end
    return table.concat(view, "\0") .. "\0"
end
