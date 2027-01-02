-- Drawing only. The sizes are canvas pixels: one pixel of the DS screen.
local G = Mod.Game
local levels = require("levels")
local view = {}
local tracker = Mod.HasLibrary("ui-kit") and require("mods.ui-kit.chain")

local WHITE, LIGHT, GREY, CYAN, YELLOW, RED = 0xffffff, 0xd5d5d5, 0x9c9c9c, 0x00d5c5, 0xffde31, 0xff7882
local FRAME, FRAME_EDGE, ROW, BODY, EDGE = 0x080e1a, 0x145468, 0x181818, 0x101010, 0x393939
local LIT, TAB, SHADE, CYAN_SHADE = 0x083c54, 0x008bac, 0x2c2c2c, 0x003238
local OUTLINE = 0x3e424a
local WIDTH, BAR, COLUMNS, CELL_W, CELL_H = 232, 18, 5, 43, 55

view.TAB, view.CELL, view.REWARDS = 100, 200, 90

local function rarity(share)
    if share >= 20 then return "Common" end
    if share >= 10 then return "Uncommon" end
    return "Rare"
end

local function levelRange(entry)
    if entry.minLevel == entry.maxLevel then return tostring(entry.minLevel) end
    return entry.minLevel .. "-" .. entry.maxLevel
end

-- The field bar and speed button occupy the first 48 canvas pixels.
local function fieldTop(size)
    return math.max(size.top + 4, 48)
end

function view.layout(size)
    local top, bottom = fieldTop(size), size.height - BAR - 3
    local room = bottom - top
    local rows = room >= 336 and 2 or 1
    local h = 336 - (2 - rows)*CELL_H
    local w, columns = WIDTH, COLUMNS
    local wide = room < h
    if wide then
        -- Keep the detail card intact and fit the grid in the remaining width.
        columns = math.max(1, math.min(COLUMNS, (size.width - WIDTH - 18)//CELL_W))
        w, h, rows = WIDTH + 6 + columns*CELL_W, 222, 2
        top = math.max(size.top + 2, 24, math.min(top, bottom - h))
    end
    return {wide=wide, x=size.width - w - 6, y=top, w=w, h=h,
        columns=columns, rows=rows, inset=top < 48 and 70 or 0}
end

local function window(p, box, title)
    p:box(box.x, box.y, box.w, box.h, FRAME, FRAME_EDGE, 8, 244)
    p:fill(box.x + 5, box.y + 4, box.w - 10, 21, ROW)
    p:fill(box.x + 5, box.y + 25, box.w - 10, 1, CYAN)
    p:fill(box.x + 9, box.y + 8, 3, 13, CYAN)
    p:text(box.x + 18, box.y + 6, "NAVDEX", WHITE)
    p:text(box.x + 66, box.y + 6, "/ " .. title, GREY, {width=box.w - box.inset - 66 - 52, shadow=EDGE})
end

local function footer(p, size)
    p:fill(0, size.height - BAR, size.width + 64, BAR + 64, ROW)
    p:fill(0, size.height - BAR, size.width + 64, 1, EDGE)
    return size.height - BAR + 1
end

local function status(entry)
    if G.DexCaught(entry.species) == 1 then return "caught" end
    if G.SeenSpeciesName(entry.species) then return "seen" end
    return "unseen"
end
view.status = status

-- Keep the sprite clear of the divider in every portrait header.
local function portrait(p, x, y, entry, silhouette)
    p:fill(x + 36, y + 6, 1, 27, SHADE)
    p:pokemon(x, y, entry.species, entry.form, silhouette and OUTLINE or nil)
end

local function detail(p, x, y, entry)
    p:box(x, y, 214, 160, ROW, EDGE, 6)
    local known = status(entry)
    portrait(p, x + 8, y + 4, entry, known ~= "caught")
    if known ~= "caught" then
        p:text(x + 52, y + 6, known == "seen" and "Seen" or "Unseen", GREY)
        p:text(x + 107, y + 70, "Obtain this Pokémon", GREY, {align="center"})
        p:text(x + 107, y + 87, "to search for it", GREY, {align="center"})
        return
    end
    p:text(x + 52, y + 5, G.SeenSpeciesName(entry.species), WHITE, {width=108})
    p:types(x + 52, y + 25, entry.species, entry.form)
    p:text(x + 206, y + 5, "Caught", CYAN, {align="right"})
    local level = levels.get(entry.species)
    local reward = levels.next(level)
    local rows = {
        {"Level", levelRange(entry), WHITE},
        {"Rate", entry.share .. "%  " .. rarity(entry.share), entry.share < 10 and YELLOW or WHITE},
        {"Search level", reward and level .. "/" .. reward.level or tostring(level), WHITE},
    }
    for i, row in ipairs(rows) do
        local top = y + 47 + (i-1)*18
        p:text(x + 7, top, row[1], GREY, {shadow=SHADE})
        p:text(x + 206, top, row[2], row[3], {align="right"})
        if i < 3 then p:fill(x + 6, top + 16, 202, 1, SHADE) end
    end
    p:fill(x + 6, y + 102, 202, 7, 0)
    p:fill(x + 7, y + 103, 200, 5, SHADE)
    local start = reward and reward.level - 10 or 0
    p:fill(x + 7, y + 103, reward and 200*(level - start)//10 or 200, 5, CYAN)
    p:text(x + 7, y + 111, reward and "Level " .. reward.level .. ": " .. levels.short[reward.level]
        or "All rewards unlocked", CYAN, {shadow=CYAN_SHADE})
    p:box(x + 6, y + 130, 202, 25, 0x282c34, 0x606874, 5)
    p:key(x + 11, y + 134, "X", "Level rewards", {width=192, color=TAB, edge=CYAN})
    p:text(x + 200, y + 134, ">", WHITE, {align="right"})
    p:hit(view.REWARDS, x + 6, y + 130, 202, 25)
end

-- ui: area, tab, cursor (1-based), message
function view.panel(p, size, ui)
    local box = view.layout(size)
    local tab = ui.area.tabs[ui.tab]
    window(p, box, ui.area.name)
    local caught, total, counted = 0, 0, {}
    for _, kind in ipairs(ui.area.tabs) do
        for _, entry in ipairs(kind.entries) do
            if not counted[entry.species] then
                counted[entry.species] = true
                total = total + 1
                if status(entry) == "caught" then caught = caught + 1 end
            end
        end
    end
    local x, y = box.x + 9, box.y
    if total > 0 then
        local score = caught .. "/" .. total
        p:text(box.x + box.w - box.inset - 9, y + 6, score, WHITE, {align="right"})
        p:ball(box.x + box.w - box.inset - 22 - 7*#score, y + 9)
    end
    if not tab then
        p:text(box.x + box.w//2, y + box.h//2 - 14, "No wild Pokémon here", GREY, {align="center"})
        p:key(6, footer(p, size), "B", "Close")
        return
    end
    -- Keep long method lists within the grid, with the selected tab visible.
    local count = #ui.area.tabs
    local first = math.max(1, math.min(ui.tab - 1, count - 2))
    local padding = count > 3 and 10 or 18
    for i = first, math.min(first + 2, count) do
        local kind = ui.area.tabs[i]
        local on = i == ui.tab
        local w = math.min(68, padding + 6*#kind.label)
        p:box(x, y + 29, w, 20, on and TAB or ROW, on and CYAN or EDGE, 4)
        p:text(x + w//2, y + 31, kind.label, on and WHITE or GREY, {align="center", width=w-4})
        p:hit(view.TAB + i, x, y + 29, w, 20)
        x = x + w + 4
    end
    if #tab.entries == 0 then
        p:text(box.x + box.w//2, y + (box.h + 50)//2 - 8, "No wild Pokémon here", GREY, {align="center"})
        local bar = footer(p, size)
        p:key(6, bar, "B", "Close")
        if count > 1 then p:key(70, bar, "LR", "Method") end
        return
    end
    local rows = (#tab.entries - 1)//box.columns + 1
    local selected = (ui.cursor - 1)//box.columns
    local scroll = math.max(0, selected - box.rows + 1, math.min(ui.scroll or 0, selected, rows - box.rows))
    ui.scroll = scroll
    for row = 0, box.rows - 1 do
        for column = 1, box.columns do
            local i = (scroll + row)*box.columns + column
            local entry = tab.entries[i]
            if entry then
                local cx, cy = box.x + 9 + (column-1)*CELL_W, y + 53 + row*CELL_H
                local on, known = i == ui.cursor, status(entry)
                p:box(cx, cy, 41, 52, on and LIT or BODY, on and CYAN or EDGE, 5)
                p:pokemon(cx + 5, cy + (known ~= "caught" and 10 or 3), entry.species, entry.form,
                    known ~= "caught" and OUTLINE or nil)
                if known == "caught" then
                    p:text(cx + 21, cy + 34, entry.share .. "%", on and WHITE or GREY, {align="center"})
                end
                if known == "caught" then p:ball(cx + 30, cy + 4) end
                p:hit(view.CELL + i, cx, cy, 41, 52)
            end
        end
    end
    if rows > box.rows then
        local track = box.rows*CELL_H - 3
        local rail = box.x + 9 + box.columns*CELL_W
        p:fill(rail, y + 53, 2, track, SHADE)
        local thumb = math.max(6, track*box.rows//rows)
        p:fill(rail, y + 53 + (track - thumb)*scroll//(rows - box.rows), 2, thumb, CYAN)
    end
    if box.wide then detail(p, box.x + box.w - 223, y + 53, tab.entries[ui.cursor])
    else detail(p, box.x + 9, y + 57 + box.rows*CELL_H, tab.entries[ui.cursor]) end
    local entry, bar, at = tab.entries[ui.cursor], footer(p, size), 6
    if entry and status(entry) == "caught" then p:key(at, bar, "A", "Search") at = at + 76 end
    p:key(at, bar, "B", "Close")
    if #ui.area.tabs > 1 then p:key(at + 64, bar, "LR", "Method") end
    if ui.message then
        p:text(size.width - 10, bar + 1, ui.message, YELLOW, {align="right"})
    end
end

function view.rewards(p, size, entry)
    local box = view.layout(size)
    local level = levels.get(entry.species)
    local reward = levels.next(level)
    local x, y = box.x + 9, box.y
    window(p, box, "Level rewards")
    local left, top, step = x, y + 94, (box.h - 94)//5
    local name = G.SeenSpeciesName(entry.species) or ""
    if box.wide then
        left, top, step = box.x + box.w - 223, y + 30, 38
        local width = left - x - 4
        portrait(p, x, y + 30, entry)
        p:text(x, y + 70, name, WHITE, {width=width})
        p:text(x, y + 90, "Search level", GREY)
        p:text(x, y + 107, tostring(level), CYAN)
        p:text(x, y + 135, "+1 level", CYAN)
        p:text(x, y + 151, "for each", CYAN)
        p:text(x, y + 167, "successful", CYAN)
        p:text(x, y + 183, "search", CYAN)
    else
        portrait(p, x + 3, y + 30, entry)
        p:text(x + 47, y + 31, name, WHITE)
        p:text(x + 47, y + 50, "Search level", GREY, {shadow=SHADE})
        p:text(x + 213, y + 50, tostring(level), CYAN, {align="right", shadow=CYAN_SHADE})
        p:text(x + 107, y + 73, "+1 level for each successful search", CYAN,
            {align="center", shadow=CYAN_SHADE})
    end
    for i, row in ipairs(levels.rewards) do
        local ry = top + (i-1)*step
        local got, soon = level >= row.level, reward == row
        local lit = got or soon
        p:box(left, ry, 214, step - 3, got and LIT or BODY, soon and CYAN or got and 0x145a6e or EDGE, 5)
        local inset = (step - 3 - 34)//2
        p:text(left + 22, ry + step//2 - 10, tostring(row.level), lit and CYAN or GREY, {align="center"})
        p:fill(left + 42, ry + 6, 1, step - 15, EDGE)
        p:text(left + 50, ry + inset, row.name, lit and WHITE or GREY)
        p:text(left + 50, ry + inset + 16, row.detail, got and LIGHT or GREY, {shadow=SHADE})
        if got then
            for n = 0, 1 do
                p:line(left + 193, ry + 12 + n, left + 196, ry + 15 + n, CYAN)
                p:line(left + 196, ry + 15 + n, left + 203, ry + 8 + n, CYAN)
            end
        end
        if soon then p:text(left + 207, ry + inset, row.level - level .. " to go", CYAN, {align="right"}) end
    end
    p:key(6, footer(p, size), "B", "Back")
end

local STAR = {"....#....", "....#....", "...###...", "#########", ".#######.", "..#####..", "..#####..", ".##...##.", ".#.....#."}
local function star(p, x, y, on)
    for row, line in ipairs(STAR) do
        local from, to = line:find("#+")
        while from do
            p:fill(x + from - 1, y + row - 1, to - from + 1, 1, on and YELLOW or 0x4a4a4a)
            from, to = line:find("#+", to + 1)
        end
    end
end

-- hunt: the rolled Pokémon, or a result with a title and a line of text.
function view.banner(p, size, hunt, fled)
    local chain = not fled and hunt.chain
    local w, h = chain and 202 or 212, chain and 79 or 70
    local x, y = size.width - w - 8, fieldTop(size)
    p:box(x, y, w, h, 0x0c1018, FRAME_EDGE, 7, 240)
    p:fill(x + 7, y + 2, w - 10, 1, fled and RED or chain and chain.count >= 40 and YELLOW or CYAN)
    portrait(p, x + 6, y + 4, hunt, fled)
    p:text(x + 50, y + 5, G.SeenSpeciesName(hunt.species) or "", WHITE, {width=100})
    p:fill(x + 6, y + 46, w - 14, 1, SHADE)
    if fled then
        p:text(x + 50, y + 24, "It got away!", RED)
        p:key(x + 8, y + 49, "Y", "Search again")
        return
    end
    p:text(x + w - 8, y + 5, "Lv." .. hunt.level, WHITE, {align="right"})
    local shown = hunt.search >= 10
    p:text(x + 50, y + 24, shown and (hunt.ability or "") or "Ability at level 10", shown and LIGHT or GREY,
        {width=hunt.search >= 20 and 110 or w - 58})
    if hunt.search >= 20 then
        for i = 1, 3 do star(p, x + w - 42 + (i-1)*11, y + 27, i <= hunt.stars) end
    end
    if tracker and chain then
        tracker.row(p, x + 11, y + 49, 179, chain.count, chain.odds)
        return
    end
    p:text(x + 8, y + 49, "Search level " .. hunt.search, CYAN, {shadow=CYAN_SHADE})
    p:text(x + w - 8, y + 49, "Don't run!", LIGHT, {align="right"})
end

-- An arrow over the shaking tile. Out of view, it waits at the edge of the
-- window and points the way.
function view.spot(p, size, x, y, tick)
    local left, right, top, bottom = 14, size.width - 14, math.max(size.top, 20) + 14, size.height - 14
    local cx, cy = x*size.width//1, y*size.height//1 - 34
    local dx = cx < left and -1 or cx > right and 1 or 0
    local dy = dx == 0 and (cy + 30 < top and -1 or cy + 24 > bottom and 1) or 0
    cx, cy = math.max(left, math.min(right, cx)), math.max(top, math.min(bottom, cy))
    local swing = tick//8 % 4
    swing = swing == 3 and 1 or swing
    if dx == 0 and dy == 0 then dy = 1 end
    cx, cy = cx + dx*swing, cy + dy*swing
    for ring = 1, 0, -1 do
        local color = ring == 1 and FRAME or CYAN
        for i = -ring, 6 + ring do
            local half = 6 + ring - math.max(i, 0)
            if dx == 0 then p:fill(cx - half, cy + dy*(i - 3), 2*half + 1, 1, color)
            else p:fill(cx + dx*(i - 3), cy - half, 1, 2*half + 1, color) end
        end
    end
end

local function book(p, x, y)
    -- Open pages, a turquoise cover and a gold bookmark.
    p:fill(x, y + 2, 15, 10, 0x299e9b)
    p:fill(x + 6, y + 11, 3, 2, 0x47e6d3)
    for _, left in ipairs({x + 1, x + 8}) do
        p:fill(left, y + 1, 6, 9, 0xe7f4ff)
        p:fill(left + 1, y, 4, 1, WHITE)
        p:fill(left + 1, y + 4, 4, 1, 0x8ca4bc)
        p:fill(left + 1, y + 6, 3, 1, 0x8ca4bc)
    end
    p:fill(x + 7, y + 2, 1, 9, 0x86b9c9)
    p:fill(x + 10, y, 2, 5, YELLOW)
end

function view.result(p, size, hunt, level, reward, chain, broken)
    local w, body = 147, chain and 58 or 42
    local x, y = size.width - w - 8, fieldTop(size)
    local accent = broken and RED or chain and chain.count >= 40 and YELLOW or 0x47e6d3
    p:box(x, y, w, body + (reward and 21 or 0), 0x222327, 0x57575a, 7, 245)
    p:fill(x + 8, y + 2, 136, 1, accent)
    p:fill(x + 39, y + 9, 1, body - 18, 0x48484c)
    p:pokemon(x + 5, y + body // 2 - 20, hunt.species, hunt.form)
    local top = y + (chain and 6 or 13)
    book(p, x + 47, top + 2)
    p:text(x + 67, top, "Lv." .. level, WHITE)
    p:text(x + 136, top, "+1", 0x47e6d3, {align="right"})
    if broken and chain then
        p:text(x + 47, y + 29, "Chain broken", RED)
    elseif tracker and chain then
        tracker.row(p, x + 47, y + 26, 89, chain.count, chain.odds, true)
    end
    if reward then
        p:fill(x + 9, y + body - 3, w - 18, 1, 0x48484c)
        p:text(x + w // 2, y + body, reward.unlocked, YELLOW, {align="center"})
    end
end

function view.note(p, size, text)
    p:box(size.width - 220, fieldTop(size), 212, 28, 0x0c1018, FRAME_EDGE, 7, 240)
    p:text(size.width - 114, fieldTop(size) + 6, text, LIGHT, {align="center"})
end

return view
