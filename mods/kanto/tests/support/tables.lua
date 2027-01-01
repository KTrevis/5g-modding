Mod.OnScript = Mod.OnScript or function(vm, op, fn) assert(vm=="field" and op and type(fn)=="function") end
Mod.OnFieldItem = Mod.OnFieldItem or function(fn) assert(type(fn)=="function") end
Mod.OnRoamer = Mod.OnRoamer or function(fn) assert(type(fn)=="function") end
-- Use the campaign's real data files in standalone Lua tests.
local snapshot = {}
local manifest = assert(io.open("mods/kanto/eidos_mod.json"))
local paths = {}
for name, path in manifest:read("a"):gmatch('"([%w_]+) ([%w_]+%.txt)"') do paths[name] = path end
manifest:close()
function Mod.ReadTable(name)
    if not paths[name] then return nil end
    local data = {}
    for line in io.lines("mods/kanto/" .. paths[name]) do
        local key, value = line:match("^%s*(-?%d+)%s*=%s*(-?%d+)")
        if key then data[tonumber(key)] = tonumber(value) end
    end
    return data
end
function Mod.ExportTable(name, rows)
    assert(not snapshot[name] and type(rows) == "table")
    if name == "door_travel" then assert(rows[0] and rows[640] == 0) end
    snapshot[name] = rows
end
return snapshot
