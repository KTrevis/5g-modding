local L = require("campaign.kanto_text")
-- Drawing of the VS Seeker. Sizes are canvas pixels, with the standard font.
local items = require("data.items")
local view = {}

local WHITE, INK, MUTED, GOLD = 0xf8f8f8, 0x202020, 0xa8a8a8, 0xffac00
local BAR, LINE, GLASS, EDGE, SURFACE = 0x141414, 0x464646, 0x242424, 0x626262, 0xf0f2f8
local INK_SHADOW, HIDDEN, HIDDEN_HUE = 0xc4c4c4, 0x18181c, 0x62626c
local HEAD, FOOT, GAP, CARD, HIGH, FACE = 25, 24, 8, 146, 98, 64

local function shade(color, part)
    local out = 0
    for shift = 0, 16, 8 do out = out | (color >> shift & 255) * part // 100 << shift end
    return out
end

local function face(p, x, y, leader, scale, hidden)
    p:picture(x, y, {archive = "a/1/8/0", member = leader.face, palette = leader.face + 22,
        columns = 16, rows = 8, scale = scale, silhouette = hidden})
end

-- `keys` lists {button, label}. They can also be clicked.
local function frame(p, size, title, keys, beaten)
    local w, foot = size.width + 64, size.height - FOOT
    p:blur()
    if title then
        p:fill(0, 0, w, HEAD, BAR)
        p:fill(0, HEAD, w, 1, GOLD)
        p:item(6, -1, items.vsSeeker)
        p:text(42, 5, title, WHITE)
        p:text(size.width - 12, 5, L("vs_view.beaten_1_8", beaten), WHITE, {align = "right"})
    end
    p:fill(0, foot, w, FOOT + 64, BAR)
    p:fill(0, foot, w, 1, LINE)
    local x = 10
    for _, key in ipairs(keys) do
        p:key(x, foot + 4, key[1], key[2])
        x = x + 40 + 6*#key[2]
    end
end

-- What the panel under the cards says about one leader.
local function details(p, x, y, w, h, card)
    p:box(x, y, w, h, GLASS, GOLD, 6, 235)
    local middle = y + h//2 - 8
    if card.locked then
        p:badge(x + 14, middle - 4, card.slot, 0x0c0c0c)
        return p:text(x + 46, middle, L("vs_view.earn_this_badge_first"), MUTED)
    end
    p:badge(x + 14, middle - 4, card.slot)
    local leader = card.leader
    if card.early then return p:text(x + 46, middle, L("vs_view.giovanni_beat_the_others_first_dont"), MUTED) end
    local wide = w >= 560
    p:text(x + 46, middle - 9, card.active and L("vs_view.1_is_waiting", leader.name) or leader.place, card.active and GOLD or WHITE)
    if card.active then p:text(x + 46, middle + 10, leader.place, WHITE)
    elseif card.resting then p:text(x + 46, middle + 10, L("vs_view.resting"), MUTED)
    else p:text(x + 46, middle + 10, L("vs_view.lv_1", leader.level), GOLD) end
    local gap = math.min(34, (wide and 210 or w - 170)//#leader.party)
    for i, mon in ipairs(leader.party) do p:pokemon(x + 160 + (i-1)*gap, middle - 9, mon[1]) end
    if not wide then return end
    if card.resting then
        p:text(x + 390, middle, L("vs_view.face_another_leader_first"), MUTED, {width = w - 400})
    elseif not card.beaten then
        p:text(x + 390, middle, L("vs_view.reward"), MUTED)
        p:item(x + 436, middle - 5, leader.item)
        p:text(x + 474, middle, leader.prize, WHITE, {width = w - 484})
    else
        p:text(x + 390, middle, L("vs_view.beaten"), MUTED)
    end
end

function view.grid(p, size, cards, cursor, beaten)
    local card = cards[cursor]
    local keys = {{"B", L("vs_view.close")}}
    if card.active or card.open and not card.resting then
        table.insert(keys, 1, {"A", card.active and L("vs_view.cancel") or not card.beaten and L("vs_view.challenge") or L("vs_view.rematch")})
    end
    frame(p, size, L("vs_view.vs_seeker"), keys, beaten)
    local cw = math.min(CARD, (size.width - 16 - 3*GAP)//4)
    local left = (size.width - 4*cw - 3*GAP)//2
    local room = size.height - HEAD - FOOT
    local h = math.min(74, room - 2*HIGH - GAP - 30)
    local top = HEAD + (room - 2*HIGH - GAP - 10 - h)//2
    for i, c in ipairs(cards) do
        local x, y = left + (i-1)%4*(cw + GAP), top + (i-1)//4*(HIGH + GAP)
        local on = i == cursor
        if on then p:box(x - 3, y - 3, cw + 6, HIGH + 6, SURFACE, SURFACE, 6)
        else p:box(x, y, cw, HIGH, GLASS, EDGE, 6, 235) end
        local hue = c.locked and HIDDEN_HUE or c.leader.hue
        p:shade(x + 4, y + 4, cw - 8, FACE, shade(hue, 75), shade(hue, 30), 22)
        if cw >= 136 then face(p, x + (cw - 128)//2, y + 4, c.leader, 1, c.locked and HIDDEN)
        else p:badge(x + cw//2 - 12, y + 24, c.slot, c.locked and HIDDEN) end
        local ink, shadow = on and INK or WHITE, on and INK_SHADOW or 0x424242
        if c.locked then
            p:text(x + cw//2, y + 75, "???", on and INK or MUTED, {align = "center", shadow = shadow})
        else
            p:text(x + 9, y + 75, c.leader.name, ink, {shadow = shadow})
            -- A Leader's own Badge is the check mark. Until then its hollow shows.
            p:badge(x + cw - 33, y + 71, c.slot, not c.beaten and (on and 0xc4c8d2 or 0x0c0c0c) or nil)
        end
        -- The bubble of a character who noticed the player.
        if c.active then p:picture(x + cw - 40, y + 6, {archive = "a/0/7/5", member = 50, scale = 2}) end
        p:hit(i, x, y, cw, HIGH)
    end
    details(p, left, top + 2*HIGH + GAP + 10, 4*cw + 3*GAP, h, card)
end

function view.victory(p, size, leader, slot, beaten)
    frame(p, size, nil, {{"A", L("vs_view.continue")}})
    local y, w = size.height//2 - 68, size.width + 64
    p:shade(0, y, w, 128, shade(leader.hue, 85), shade(leader.hue, 35), 16)
    p:fill(0, y - 3, w, 3, WHITE)
    p:fill(0, y + 128, w, 3, WHITE)
    local wide = size.width >= 600
    face(p, wide and 40 or 0, y, leader, wide and 2 or 1)
    local x = wide and 336 or 140
    p:text(x + 4, y + 12, L("vs_view.1_defeated", leader.name), WHITE)
    p:badge(x + 236, y + 8, slot)
    p:box(x, y + 42, 264, 42, GLASS, GOLD, 6)
    p:item(x + 10, y + 50, leader.item)
    p:text(x + 50, y + 55, leader.prize, WHITE)
    p:text(x + 4, y + 98, L("vs_view.leaders_beaten_1_8", beaten), WHITE)
end

return view
