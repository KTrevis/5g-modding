-- Only eidosctl supplies the pause and clock functions.
---@diagnostic disable-next-line: undefined-global
local arguments = args
local scheduler = assert(Mod.Loaded["mods.scenario-kit.scene"], "select a campaign using Scenario Kit")
local inspector = assert(scheduler.inspector, "enable campaign-debugger in a development session")
return inspector.command(arguments, ...)
