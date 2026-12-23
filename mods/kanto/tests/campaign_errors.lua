local validate = require("eidos.tools.validate_campaign")
local geo = {zones={100,101}, startZone=100}
local function fresh()
    return validate({won="boolean", stage="number"}, geo)
end
local function rejects(reason, fn, ...)
    local ok, err = pcall(fn, ...)
    assert(not ok and err:find(reason, 1, true), tostring(err))
end
local function trainer(party, double)
    fresh().trainer {id="won", zone=100, class=4, party=party, double=double}
end
local mon = {10, 4, 19, 33}
trainer({mon, mon}, true)
rejects("team size", trainer, {mon}, true)
rejects("team size", trainer, {mon,mon,mon,mon,mon,mon,mon})
rejects("level", trainer, {{10, 101, 19, 33}})
rejects("species", trainer, {{650, 5, 19, 33}})
rejects("ability", trainer, {{10, 5, 0, 33}})
rejects("move 1", trainer, {{10, 5, 19, 0}})
rejects("move 2", trainer, {{10, 5, 19, 33, 560}})
rejects("unknown zone", fresh().actor, {id="guest", zone=102})
rejects("duplicate zone", validate, {}, {zones={100,100},startZone=100})
local audit = fresh()
local spec = {id="won", zone=100, class=4, party={mon}}
audit.trainer(spec)
rejects("duplicate trainer", audit.trainer, spec)
audit.actor(spec)
rejects("duplicate actor", audit.actor, spec)
rejects("save field missing", fresh().trainer, {id="missing", zone=100})
rejects("save field leader", fresh().trainer, {id="won", zone=100, leader="leader"})
rejects("must be boolean", fresh().trainer, {id="stage", zone=100})
audit.source("map.lua", [=[
    local state, player = Q.data, Q.player
    -- state.ignore = true
    local text = "Q.data.ignore"
    state.stage = 1
]=])
assert(audit.fields == 2)
rejects("save field typo", audit.source, "map.lua", "local p, s = Q.player, Q.data\ns.typo = true")
rejects("save field typo", audit.source, "map.lua", "Q.data.typo = true")
