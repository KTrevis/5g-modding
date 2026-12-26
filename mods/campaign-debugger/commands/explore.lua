-- Only eidosctl supplies the arguments.
---@diagnostic disable-next-line: undefined-global
local arguments = args
local scheduler = assert(Mod.Loaded["mods.scenario-kit.scene"], "select a campaign using Scenario Kit")
return assert(scheduler.explore, "enable campaign-debugger in a development session")(arguments)
