-- Run from the repository root with lua mods/navdex/tests/layout.lua.
package.path = "mods/navdex/?.lua;" .. package.path
Mod = {
    HasLibrary = function() return false end,
    Game = {
        DexCaught = function() return 1 end,
        SeenSpeciesName = function() return "Species" end,
    },
}
local view = require("view")
local entries = {}
for i = 1, 17 do
    entries[i] = {species=i, form=0, share=5, minLevel=2, maxLevel=4}
end
local ui = {area={name="Route 1", tabs={{label="Grass", entries=entries}}}, tab=1}

local function check(width, height, top)
    local size = {width=width, height=height, top=top}
    local box = view.layout(size)
    local context = ("%dx%d top %d"):format(width, height, top)
    assert(box.x >= 0 and box.y >= math.max(24, top), context)
    assert(box.y + box.h <= height - 18, context)
    local selected, score, rewards
    local p = setmetatable({}, {__index=function() return function() end end})
    function p:box(x, y, w, h)
        assert(x >= box.x and x+w <= box.x+box.w and y >= box.y and y+h <= box.y+box.h, context)
    end
    function p:hit(id, x, y, w, h)
        self:box(x, y, w, h)
        if id == view.CELL + ui.cursor then selected = true end
        if id == view.REWARDS then rewards = true end
    end
    function p:text(x, y, label)
        if label == "17/17" then
            assert(y >= 48 or x <= width - 70, context)
            score = true
        end
    end
    for cursor = 1, #entries do
        ui.cursor = cursor
        selected, score, rewards = false, false, false
        view.panel(p, size, ui)
        assert(selected and score and rewards, context)
    end
    view.rewards(p, size, entries[1])
    return box
end

-- 720p, 1080p, 1440p and 2160p share this logical canvas.
local standard = check(640, 360, 0)
assert(not standard.wide and standard.w == 232 and standard.y >= 48)
for _, width in ipairs({360, 400, 480, 640}) do
    for height = 270, 420 do check(width, height, 0) end
end
assert(check(640, 400, 0).rows == 1)
assert(check(640, 420, 0).rows == 2)
check(480, 360, 52)
print("NavDex layout OK")
