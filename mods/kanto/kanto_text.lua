-- Eidos selects the cartridge language and falls back to strings.txt.
local get = Mod and Mod.GetString
if not get then get = require("mods.kanto.tests.support.strings") end

return function(key, ...)
    local text = get(key)
    if select("#", ...) == 0 then return text end
    local values = {...}
    return (text:gsub("{([1-9])}", function(index)
        return tostring(values[tonumber(index)])
    end))
end
