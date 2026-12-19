---@meta

---Start a map change to the zone's default spawn while the field is idle.
---Raises an error for unavailable, reserved or rail zones and during events or battles.
---@param zone integer Zone ID (0..65534) in the loaded game.
---@return boolean started True when the transition starts, before arrival.
function tp(zone) end

---Override directional input for the next game frame. Call only from a live
---callback. Renew while walking an NPC in a cutscene, never during a menu.
---@param direction? integer 0 up, 1 down, 2 left, 3 right. Omit to stop.
function Mod.Game.HoldDirections(direction) end

---All scene helpers below require a live callback.
---@return boolean ready True on the idle field with no queued messages.
function Mod.Game.FieldReady() end

---Open the native three-ball scene without the gift letter. Use starter.choices to set the species.
---@return boolean started False while busy or another selection is pending.
function Mod.Game.OpenStarterCase() end

---Consume this mod's result once the field has reopened. Poll from OnFrame.
---@return integer? slot 1 left, 2 center, 3 right, or nil while unavailable.
function Mod.Game.TakeStarterChoice() end

---Queue a single trainer battle on the idle field. Listen for battle.end.
---Losing returns to the field without a blackout. Heal fainted parties there.
---@param id integer Existing single-battle trainer row, starting at 1.
---@param name string Display name, 1..48 bytes, rendered up to 15 characters.
---@param class? integer Trainer class 1..104. Zero or nil retains the original.
---@return boolean queued False if busy, no party, or an invalid trainer row.
function Mod.Game.StartTrainerDuel(id, name, class) end

---@return boolean healed True if the party could be restored on the idle field.
function Mod.Game.HealParty() end

---Unlock the Pokédex and register current party members on the idle field.
---@return boolean granted
function Mod.Game.GivePokedex() end

---@alias EidosDexRegion 'kanto'|'unova'
---Replace the available regional catalogs from a field callback. Reapply on load.
---This does not grant the device. Unknown or repeated keys leave the previous list intact.
---@param regions EidosDexRegion[] Nonempty, first region selected. Select cycles through the list.
---@return boolean applied
function Mod.Game.SetPokedexRegions(regions) end

---@class EidosRewardPixels
---@field width integer Width in pixels, 1..96.
---@field height integer Height in pixels, 1..96.
---@field rgba string Row-major RGBA8 bytes, four bytes per pixel.

---Play the one-screen reward animation on an idle field from a live callback.
---Presentation only. FieldReady() waits for both the animation (180 ticks) and the jingle.
---@param sprite integer|'pokedex'|{species:integer}|EidosRewardPixels Item ID, Pokédex, Pokémon icon or custom sprite.
---@param title string 1..63 UTF-8 bytes, without NUL.
---@param subtitle? string Up to 63 UTF-8 bytes, without NUL.
---@param jingle? integer Game music effect ID 1300..1330, default 1302 (item). Zero plays silently.
---@return boolean started False when busy or the ID is outside game limits.
function Mod.Game.ShowReward(sprite, title, subtitle, jingle) end

---@class EidosPlayer
---@field name string?
---@field position {x:integer, y:integer, z:integer}?
---@field money integer
---@field zone integer
---@field badges integer

---@class EidosInventory
---@field Count fun(self:EidosInventory, id:integer):integer?
---@field Add fun(self:EidosInventory, id:integer, count?:integer):boolean
---@field Remove fun(self:EidosInventory, id:integer, count?:integer):boolean Remove count (default 1) from a live callback. False if unavailable or insufficient.

---@class EidosSpecies
---@field id integer
---@field hp integer
---@field atk integer
---@field def integer
---@field speed integer
---@field spatk integer
---@field spdef integer
---@field type1 integer
---@field type2 integer
---@field catchRate integer
---@field baseExp integer
---@field genderRatio integer
---@field growth integer
---@field eggGroup1 integer
---@field eggGroup2 integer
---@field ability1 integer
---@field ability2 integer
---@field hiddenAbility integer
---@field height integer
---@field weight integer

---@class EidosMove
---@field id integer
---@field type integer
---@field category integer
---@field power integer
---@field accuracy integer
---@field pp integer
---@field priority integer

---@return EidosPlayer
function Mod.Game.GetPlayer() end
---@return EidosInventory
function Mod.Game.GetInventory() end
---Append a new Pokemon outside battle from a live callback. Does not update the Pokedex.
---@param species integer Species ID (1 through the current species limit).
---@param level integer Initial level (1..100).
---@return boolean added False if unavailable, invalid or full.
function Mod.Game.AddPartyMember(species, level) end

---@return EidosPokemon[]
function Mod.Game.GetParty() end
---@param slot integer One-based
---@return EidosPokemon?
function Mod.Game.GetPartyMember(slot) end
---@param box integer One-based
---@param slot integer One-based
---@return EidosPokemon?
function Mod.Game.GetBoxMember(box, slot) end
---@param box integer One-based
---@return table<integer,EidosPokemon>? slots Sparse, use pairs.
function Mod.Game.GetBox(box) end
---@param side 'player'|'opponent'
---@param slot integer One-based
---@return EidosPokemon?
function Mod.Game.GetBattler(side, slot) end
---@param id integer
---@return EidosSpecies?
function Mod.Game.GetSpecies(id) end
---@param id integer
---@return EidosMove?
function Mod.Game.GetMove(id) end
---@param id integer
---@return {id:integer,pocket:integer}?
function Mod.Game.GetItem(id) end
---@param text string
---@return boolean
function Mod.Game.ShowMessage(text) end
---@param text string
---@param tag? integer
---@return integer? ticket Listen for confirm.done.
function Mod.Game.Ask(text, tag) end
