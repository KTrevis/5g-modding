---@type string[]
---@diagnostic disable-next-line: undefined-global
local args = args -- supplied by eidosctl
---@type ActorPatrol
local game = assert(Mod.Loaded["mods.actors.patrol"] or Mod.Loaded["scenario_kit.patrol"],
    "select a mod using Actors")
if not args[1] or args[1] == "list" then return game.ListNPCs() end
assert(args[1] == "get" and args[2], "npc list | get ID")
local actor = assert(game.GetNPC(args[2]), "unknown NPC in this mod")
return assert(actor:Inspect())
