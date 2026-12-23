-- Named, length-prefixed scalars tolerate adding and dropping fields.
-- Existing mods can supply their own codec without changing namespaces.
local function encode(fields, data)
    local chunks = {"Q1"}
    for key, kind in pairs(fields) do
        local value = data[key]
        if value ~= nil then
            assert(type(value) == kind, "invalid quest field " .. key)
            chunks[#chunks+1] = string.pack("<s2s2", key, tostring(value))
        end
    end
    return table.concat(chunks)
end

local function decode(fields, bytes)
    local values, at, unknown = {}, 3, {}
    if bytes == "" then return values end
    assert(bytes:sub(1, 2) == "Q1", "unknown quest save format")
    while at <= #bytes do
        local start = at
        local key, value
        key, value, at = string.unpack("<s2s2", bytes, at)
        local kind = fields[key]
        if kind == "boolean" then
            assert(value == "true" or value == "false", "invalid boolean " .. key)
            values[key] = value == "true"
        elseif kind == "number" then values[key] = assert(tonumber(value))
        elseif kind == "string" then values[key] = value
        else unknown[#unknown+1] = bytes:sub(start, at-1) end
    end
    return values, table.concat(unknown)
end

local codec = {encode = encode, decode = decode}

return codec --[[@as ScenarioCodec]]
