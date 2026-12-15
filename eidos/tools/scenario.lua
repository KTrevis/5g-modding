-- Trusted local scenario driver. A mod never receives these capabilities.
local cli, file, session, namespace = ...
local function quote(s)
    return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end
local function call(command, ...)
    local parts = {quote(cli), "--lua-result", "--session", quote(session)}
    if namespace then
        parts[#parts+1] = "--mod"
        parts[#parts+1] = quote(namespace)
    end
    parts[#parts+1] = quote(command)
    for _, v in ipairs({...}) do parts[#parts+1] = quote(v) end
    local proc = assert(io.popen(table.concat(parts, " ")))
    local text = proc:read("a")
    local ok = proc:close()
    assert(ok, text)
    return assert(load("return " .. text, "result", "t", {}))()
end

Dev = {
    Call = call,
    Eval = function(chunk) return call("eval", chunk) end,
    Pause = function() return call("pause") end,
    Resume = function() return call("resume") end,
    Step = function(n) return call("step", n) end,
    Checkpoint = function(name) return call("checkpoint", "create", name) end,
    Restore = function(name) return call("checkpoint", "restore", name) end,
    GetLogs = function() return call("logs") end,
    GetEvents = function() return call("events") end,
}
dofile(file)
