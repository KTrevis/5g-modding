local hooks = {}
Mod = {On=function(name, fn) hooks[name] = fn end}
local S = {}
local explore = require("mods.campaign-debugger.exploration")(S)
local function refused() return hooks["encounter.wild"]({}), hooks["trainer.spotted"]({}) end
assert(explore({}).exploring == false and not refused())
assert(explore({"on"}).exploring and S.exploring)
local wild, sight = refused()
assert(wild == true and sight == true)
assert(not pcall(explore, {"maybe"}) and not pcall(explore, {"on", "off"}) and S.exploring)
assert(explore({"off"}).exploring == false and not refused())
S.skipWild = true
wild, sight = refused()
assert(wild and not sight and not S.exploring)
