-- Elapsed simulation time, including fast-forward. One second = 60 game ticks.
local UI = Mod.UI
local session = Mod.Session
local showSeconds = not Mod.Settings or Mod.Settings.showSeconds ~= false
session.ticks = session.ticks or 0

local panel = UI.CreateFrame("Panel", nil, UI.Parent)
panel:SetStyle({
    width = showSeconds and 126 or 106,
    height = 28,
    padding = 6,
    flexDirection = "row",
    alignItems = "center",
})

local label = UI.CreateFrame("Text", nil, panel)
label:SetStyle({ flexGrow = 1, height = 16 })

local function twoDigits(value)
    if value < 10 then return "0" .. value end
    return "" .. value
end

local function refresh()
    local seconds = session.ticks // 60
    local time = twoDigits(seconds // 3600) .. ":" .. twoDigits(seconds // 60 % 60)
    if showSeconds then time = time .. ":" .. twoDigits(seconds % 60) end
    label:SetText("Session  " .. time)
end

refresh()
Mod.OnFrame(function()
    session.ticks = session.ticks + 1
    if session.ticks % 60 == 0 then refresh() end
end)
