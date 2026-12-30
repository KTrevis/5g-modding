-- Only inspect an already initialized registry. Never create it on a live mod.
assert(Mod.Session._questLoaded ~= nil, "select a mod with registered quests")
---@type string[]
---@diagnostic disable-next-line: undefined-global
local args = args -- supplied by eidosctl
---@type ScenarioQuest
local Q = assert(Mod.Loaded["mods.scenario-kit.quest"] or Mod.Loaded["scenario_kit.quest"],
    "select a mod using Scenario Kit")
local action = args[1] or "list"
if action == "get" then
    assert(#args == 2, "quest get ID")
    local status = Q.status(args[2])
    if status == "LOCKED" then return {id=args[2], status=status} end
    return Q.journal(args[2])[1]
end
if action == "storage" then
    assert(#args == 1, "quest storage")
    ---@type boolean|string|nil
    local matched = Mod.Storage.InStep()
    if matched == nil then matched = "unknown" end
    return {loaded=Mod.Session._questLoaded, inStep=matched}
end
assert(action == "list" and #args <= 2, "quest list [PAGE] | get ID | storage")
local page = math.tointeger(args[2] or 1)
assert(page and page >= 1 and page <= 65535, "expected a positive page number")
local entries, rows = Q.journal(), {}
local first = (page - 1) * 25 + 1
for i = first, math.min(first + 24, #entries) do
    local entry = entries[i]
    rows[#rows+1] = {id=entry.id, status=entry.status, title=entry.title}
end
return {page=page, total=#entries, entries=rows, scene=Q.active()}
