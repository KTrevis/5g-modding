-- Eidos selects the cartridge language and falls back to strings.txt.
local get = Mod and Mod.GetString
if not get then get = require("mods.kanto.tests.support.strings") end

return function(key, ...)
    local text = get(key)
    if type(text) ~= "string" then return key end
    local count = select("#", ...)
    if count == 0 then return text end
    -- Replace in one pass. Names can contain literal % signs and braces.
    local values = {}
    for i = 1, count do values[tostring(i)] = tostring((select(i, ...))) end
    return (text:gsub("{([1-9])}", values))
end
