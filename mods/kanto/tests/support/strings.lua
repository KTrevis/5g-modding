-- Standalone Lua fixtures have no Eidos services.
local catalog = {}
for line in io.lines("mods/kanto/strings.txt") do
    local key, value = line:match("^([%w_.-]+)%s*=%s*(.+)$")
    if key then
        assert(not catalog[key], key)
        catalog[key] = value:gsub("\\n", "\n")
    end
end
return function(key) return catalog[key] or key end
