local build
Mod = {OnPauseBuild = function(fn) build = fn end}
local pause = require("mods.ui-kit.pause")
local visible, tabs = false, {
    {label="One", rows={{title="Title", detail={{text="Line\0A\31B"}}}}},
    {label="Two", rows={}, empty="None"},
}
local spec = {label="Tools", icon="x"..string.rep(".", 527), palette={x="AABBCC"},
              build=function() if visible then return tabs end end}
pause.register(spec)
assert(build() == "")
visible = true
local snapshot = build()
local fields = {}
for value in snapshot:gmatch("([^%z]*)%z") do fields[#fields+1] = value end
assert(fields[1] == "Tools" and fields[3] == "AABBCC"..string.rep(".", 527*6))
assert(fields[5] == "One" and fields[6] == "Two" and fields[8] == "None")
assert(fields[12] == "Title" and fields[13] == "OLine A B")
assert(not pcall(pause.register, spec))
tabs[1].rows[1].color = "not-a-color"
assert(not pcall(build))
