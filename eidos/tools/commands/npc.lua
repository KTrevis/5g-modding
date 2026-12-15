local game = Mod.Game
if not args[1] or args[1] == "list" then return game.ListNPCs() end
assert(args[1] == "get" and args[2], "npc list | get ID")
local actor = assert(game.GetNPC(args[2]), "unknown NPC in this mod")
return assert(actor:Inspect())
