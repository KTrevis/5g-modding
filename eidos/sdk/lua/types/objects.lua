---@meta

---Start a map change to the zone's default spawn while the field is idle.
---Raises an error for unavailable, reserved or rail zones and during events or battles.
---@param zone integer Zone ID (0..65534) in the loaded game.
---@return boolean started True when the transition starts, before arrival.
function tp(zone) end

---@class EidosPlayer
---@field name string?
---@field position {x:integer, y:integer, z:integer}?
---@field money integer
---@field zone integer
---@field badges integer

---@class EidosInventory
---@field Count fun(self:EidosInventory, id:integer):integer?
---@field Add fun(self:EidosInventory, id:integer, count?:integer):boolean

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
