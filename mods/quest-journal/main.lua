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

local codec = require("mods.scenario-kit.entries")

local function pages()
    local entries = {}
    for _, packet in ipairs(Mod.Published("quests")) do
        for _, entry in ipairs(codec.decode(packet.data)) do
            entries[#entries+1] = entry
        end
    end
    if #entries == 0 then return end
    local tabs = {
        {label="Current", empty="No current quests.", rows={}},
        {label="Completed", empty="No completed quests.", rows={}},
    }
    for _, entry in ipairs(entries) do
        local state = states[entry.status]
        local detail = {
            {style="title", text=entry.title},
            {style="muted", text=entry.description},
            {style="heading", text="OBJECTIVES"},
        }
        for _, task in ipairs(entry.objectives) do
            detail[#detail+1] = {text=("%d/%d  %s"):format(task.current, task.total, task.text)}
        end
        local r = entry.reward
        if r then
            detail[#detail+1] = {icon=r.item or "pokedex"}
            detail[#detail+1] = {style="accent", text="REWARD"}
            local name = r.title or (r.kind == "pokedex" and "Pokédex" or "Item #" .. r.item)
            detail[#detail+1] = {text=(r.count > 1 and r.count .. " x " or "") .. name}
        end
        local rows = tabs[entry.status == "REWARDED" and 2 or 1].rows
        rows[#rows+1] = {title=entry.title, subtitle=state[1], color=state[2], detail=detail}
    end
    return tabs
end

require("mods.ui-kit.pause").register{
    label="JOURNAL", title="Quest Journal", shortcut="Y", icon=notebook, build=pages,
}
