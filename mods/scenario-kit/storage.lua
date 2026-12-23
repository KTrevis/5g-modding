-- Build a Q1 codec from independent feature declarations. Keep the session
-- flat so the runtime can transfer it across a Lua reload.
local codec = ... == "scenario_kit.storage" and require("scenario_kit.codec") or require("mods.scenario-kit.codec")
local extra, layout = "_qExtra", "_qLayout"

local function storage(spaces, legacy)
    local fields, groups, chunks = {}, {}, {}
    local function add(key, kind)
        assert(not fields[key] and key ~= extra and key ~= layout and key ~= "_questLoaded",
            "duplicate or reserved save field " .. key)
        assert(kind == "number" or kind == "string" or kind == "boolean", "invalid field type " .. key)
        fields[key] = kind
        chunks[#chunks+1] = string.pack("<s2s1", key, kind)
    end
    for name, spec in pairs(spaces) do
        assert(name:match("^[%w_-]+$"), "invalid save namespace")
        local prefix = spec.flat and "" or name .. "."
        local version = spec.version or 0
        assert(math.type(version) == "integer" and version >= 0, "invalid version " .. name)
        for key, kind in pairs(spec.fields) do
            assert(key:match("^[%w_-]+$"), "invalid save field " .. key)
            add(prefix .. key, kind)
        end
        for key, value in pairs(spec.defaults or {}) do
            assert(spec.fields[key] == type(value), "invalid default " .. key)
        end
        local stamp = name .. ".@version"
        add(stamp, "number")
        groups[#groups+1] = {spec=spec, prefix=prefix, stamp=stamp, version=version}
    end
    local schema = table.concat(chunks)

    local function decode(bytes)
        local data, unknown
        if legacy and bytes ~= "" and bytes:sub(1,2) ~= "Q1" then
            data = legacy(bytes)
        else
            data, unknown = codec.decode(fields, bytes)
        end
        for _, group in ipairs(groups) do
            local spec, prefix, stamp = group.spec, group.prefix, group.stamp
            local old = data[stamp] or 0
            assert(math.type(old) == "integer" and old >= 0 and old <= group.version,
                "unsupported save version " .. stamp)
            if group.version > 0 then
                if bytes ~= "" and old < group.version and spec.migrate then
                    local values = {}
                    for key in pairs(spec.fields) do values[key] = data[prefix .. key] end
                    spec.migrate(values, old)
                    for key in pairs(spec.fields) do data[prefix .. key] = values[key] end
                end
                data[stamp] = group.version
            end
            for key, value in pairs(spec.defaults or {}) do
                if data[prefix .. key] == nil then data[prefix .. key] = value end
            end
        end
        for key, kind in pairs(fields) do
            assert(data[key] == nil or type(data[key]) == kind, "invalid migrated field " .. key)
        end
        data[extra], data[layout] = unknown, schema
        return data
    end
    local function encode(data)
        return codec.encode(fields, data) .. (data[extra] or "")
    end
    -- A hot reload may enable or disable a domain before the next disk save.
    -- Rebuild from live values, not the older disk snapshot.
    local session = Mod.Session
    if session and session._questLoaded then
        local previous, at, saved = {}, 1, session[layout] or schema
        while at <= #saved do
            local key, kind
            key, kind, at = string.unpack("<s2s1", saved, at)
            previous[key] = kind
        end
        local restored = decode(codec.encode(previous, session) .. (session[extra] or ""))
        for key in pairs(previous) do session[key] = nil end
        for key in pairs(fields) do session[key] = restored[key] end
        session[extra], session[layout] = restored[extra], schema
    end
    local declared = {[extra]="string", [layout]="string"}
    for key, kind in pairs(fields) do declared[key] = kind end
    return {fields=declared, decode=decode, encode=encode}
end

return storage --[[@as ScenarioStorage]]
