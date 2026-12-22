---@meta

---Start a map change to the zone's default spawn while the field is idle.
---Raises an error for unavailable, reserved or rail zones and during events or battles.
---@param zone integer Zone ID (0..65534) in the loaded game.
---@return boolean started True when the transition starts, before arrival.
function tp(zone) end

---Queue one native warp on the idle field. Validate a walkable landing cell in the map editor.
---The loader rejects missing matrix cells and cells owned by another zone.
---The current quest scene can be cancelled by route.change. Save progress before leaving.
---@param zone integer Non-rail zone 0..65534 excluding 427.
---@param x integer Matrix tile column 0..32767.
---@param z integer Matrix tile row 0..32767.
---@param dir integer Arrival facing 0 up, 1 down, 2 left or 3 right.
---@param y? integer Height in grid units -32768..32767. Defaults to the zone spawn height.
---@return boolean started True before arrival.
---@return 'destination'|'unavailable'|nil reason
function Mod.Game.Warp(zone, x, z, dir, y) end

---Raw field target, before camera area constraints and display delay. Nil off the idle field.
---@return {x:integer,z:integer,owned:boolean,remaining:integer}? target Tile coordinates, this mod's ownership and updates left.
function Mod.Game.GetCameraTarget() end

---Pan to a cell center, retaining native height, projection and collision. Call FollowPlayer to release.
---Only one mod can own the target. A map change, load or mod unload also releases it.
---@param x integer Matrix tile column 0..32767.
---@param z integer Matrix tile row 0..32767.
---@param frames? integer 0..65535 camera updates, default 0 for the next update.
---@return boolean accepted False when busy, unsupported or another mod owns the camera.
function Mod.Game.FocusCamera(x, z, frames) end

---Move one loaded scenery model by its current pivot. Changes only the visual
---placement until the chunk reloads. Coordinates use 1/256-tile precision.
---@param x number Current matrix column, 0..32767.
---@param z number Current matrix row, 0..32767.
---@param toX number Destination column, 0..32767.
---@param toZ number Destination row, 0..32767.
---@return boolean moved False if busy, unavailable, missing or ambiguous.
function Mod.Game.MoveProp(x, z, toX, toZ) end

---Release this mod's focus. Normal player tracking resumes on the next camera update.
---@return boolean released False when another mod owns the camera.
function Mod.Game.FollowPlayer() end

---Read the player model's displayed facing on an idle grid map.
---@return integer? direction 0 up, 1 down, 2 left or 3 right. Nil if unavailable.
function Mod.Game.GetPlayerFacing() end

---Override movement collision in the current zone. Does not change graphics or create ground.
---A solid overlay wins across mods. Reapply after warp, save load or mod reload.
---@param x integer Matrix tile column 0..32767.
---@param z integer Matrix tile row 0..32767.
---@param mode 'open'|'solid'|'default' Clear only the native blocked bit, block, or remove this mod's override.
---@return boolean applied
---@return string? reason 'busy' or 'full' on failure. Shares 256 slots with SetTileBlocked.
function Mod.Game.SetTileCollision(x, z, mode) end

---Override directional input for the next game frame. Call only from a live
---callback. Renew while walking an NPC in a cutscene, never during a menu.
---@param direction? integer 0 up, 1 down, 2 left, 3 right. Omit to stop.
function Mod.Game.HoldDirections(direction) end

---All scene helpers below require a live callback.
---@return boolean ready True on the idle field with no queued messages.
function Mod.Game.FieldReady() end

---Show a party member in the native field-move animation on the idle field.
---Wait for FieldReady() before changing the map. Does not apply the move.
---@param slot integer One-based party index (1..6).
---@return boolean started False for a busy field, missing member or egg.
function Mod.Game.StartFieldMoveCutIn(slot) end

---@class TownMapRegion
---@field id string Unique asset basename. No ID is reserved for the cartridge map.
---@field native? boolean Use the cartridge map, landing cells and portraits. At most one region.
---@field name string Tracker tab label.
---@field zones integer[] Explicit area ownership, including interiors.
---@field dex? string Regional Pokédex identifier.
---@field visits? string Quest field containing the visited town mask.
---@field initialVisits? integer Default mask for a new game.
---@field badges? string Quest field containing the eight badge bits.
---@field badgeNames? string[] Ordered names for player:receiveBadge, starting at slot zero.
---@field towns? {zone:integer, x:integer?, z:integer?, bit:integer?}[] Up to 32. The cartridge map supplies its own landing cells.
---@field visited? integer Region-specific mask of visited towns.
---@field travel? boolean Allow interregional Fly if both endpoints opt in.

---Replace the map and dex lists together on the idle field, in L/R order.
---No dex keys restores cartridge rules. Republish after changing region definitions.
---@param regions TownMapRegion[]
---@param data? table Quest data for the visit and badge fields.
---@return boolean success
function Mod.Game.SetRegions(regions, data) end

---@param zone integer
---@return string?
function Mod.Game.GetRegionForZone(zone) end

---@return string?
function Mod.Game.GetRegion() end

---@param key string
---@param mask integer
---@return boolean
function Mod.Game.SetRegionVisits(key, mask) end

---@param data table
function Mod.Game.SyncRegionBadges(data) end

---Register regional Fly destinations for the current outdoor zone.
---Consume TakeFlyRequest only for the script picker or missing map data.
---@param enabled boolean
---@return boolean success
function Mod.Game.SetCustomFly(enabled) end

---Consume one pending Fly request after the party menu closes.
---@return integer? slot One-based party slot, or nil if no request is pending.
function Mod.Game.TakeFlyRequest() end

---Dim the field outside the player’s light radius until the zone changes.
---Call again on map entry after loading a save. Battles are unaffected.
---@param enabled boolean
---@return boolean? success True on success, nil when unavailable.
function Mod.Game.SetCaveDarkness(enabled) end

---Draw one animated current per mod on a single 32×32 Kenon water block.
---Call on zone entry. Does not move the player. Zero dimensions clear the effect.
---@param x integer First column (0..31).
---@param z integer First row (0..31).
---@param width integer Columns within this block (0..32).
---@param height integer Rows within this block (0..32).
---@param dir EidosDirection Direction of flow.
---@return boolean? accepted Nil outside the field or on invalid bounds.
function Mod.Game.SetWaterCurrent(x, z, width, height, dir) end

---Add or remove this mod's solid overlay in the current zone on an idle grid.
---Affects all heights. No graphics change. Removing it never opens native walls.
---Reapply after warp, save load or mod reload. Shared capacity is 256 entries.
---@param x integer Grid column 0..32767.
---@param z integer Grid row 0..32767.
---@param blocked boolean True closes the cell, false removes this mod's overlay.
---@return boolean applied
---@return string? reason 'busy' or 'full' on failure.
function Mod.Game.SetTileBlocked(x, z, blocked) end

---Queue the native ending with Hall of Fame, save screen, credits and restart.
---This leaves the field, changes native progression and may write the save.
---Commit your quest state first. game.cleared signals entry, not completion.
---@return boolean queued False if the field is busy, the party is empty or the event is unavailable.
function Mod.Game.StartGameClear() end

---Renew a full-screen indexed image for one frame. See lua-quests.md for the format.
---@param width integer
---@param height integer
---@param data string
---@return integer? buttons Held button mask, or nil if unavailable.
---@return integer x Click column or -1.
---@return integer y Click row or -1.
function Mod.Game.PixelScreen(width, height, data) end

---Play a sound effect on the idle field.
---@param seq integer Native effect ID 1350..2074 or an appended sequence on players 1..5.
---@return boolean requested False when unavailable or invalid.
function Mod.Game.PlaySound(seq) end

---Queue the native species cry on the game audio thread.
---@param species integer Positive configured species ID.
---@return boolean? queued Nil when rejected.
function Mod.Game.PlayCry(species) end

---One frame over the live single-screen world. Temporarily consumes game input.
---Coordinates use a centered 384x216 viewport scaled to the window height.
---@param data string Up to 512 packed rectangles, each "<i2i2I2I2>I3B" (x,y,w,h,RGB,alpha). Empty clears.
---@return boolean? accepted
function Mod.Game.FieldOverlay(data) end

---Read the field track including queued changes. Save it before changing music.
---@return integer? seq Nil outside the idle field.
function Mod.Game.FieldMusic() end

---@return boolean? busy True during a music transition, nil outside the idle field.
function Mod.Game.MusicBusy() end

---Change field music. Does not override a pending transition or a suspended track.
---@param seq integer Existing music sequence ID (1000..1299 or an appended sequence on player 0).
---@param fadeOut? integer Frames 0..65535, default 6.
---@param fadeIn? integer Frames 0..65535, default 6.
---@return boolean queued False if busy, invalid or unavailable.
function Mod.Game.ChangeMusic(seq, fadeOut, fadeIn) end

---Start the native shop. Poll FieldReady on a later frame for return to the field.
---@param mode? 'buy'|'sell' Default buy. Sell opens the bag.
---@return boolean started False when unavailable or busy.
function Mod.Game.OpenShop(mode) end

---@class EidosDaycare
---@field species integer
---@field personality integer
---@field level integer Current level including experience earned while boarded.
---@field gained integer Levels gained since deposit.
---@field price integer Current withdrawal fee.

---Inspect a single boarder on an idle field.
---@return EidosDaycare? boarder
---@return string? reason empty, occupied (breeding pair) or unavailable.
function Mod.Game.GetDaycare() end

---Board one party member. Keep a battle-ready member in the party.
---@param slot integer One-based party slot.
---@param personality integer Identity read from the selected party member.
---@return boolean deposited
---@return string? reason occupied, stale, last, egg or unavailable.
function Mod.Game.DepositDaycare(slot, personality) end

---Pay the quoted price and return the boarder to the party.
---@param personality integer From GetDaycare.
---@param price integer From GetDaycare.
---@return integer? slot One-based party slot on success.
---@return string? reason empty, occupied, stale, full, funds or unavailable.
function Mod.Game.WithdrawDaycare(personality, price) end

---Open native Pokémon storage (Move Pokémon) on an idle field with a nonempty party.
---Check FieldReady on a later frame before using references again. Other mods may veto pc.open.
---@return boolean started False when unavailable, busy or refused.
function Mod.Game.OpenPC() end

---Open the native three-ball scene without the gift letter. Use starter.choices to set the species.
---@return boolean started False while busy or another selection is pending.
function Mod.Game.OpenStarterCase() end

---Consume this mod's result once the field has reopened. Poll from OnFrame.
---@return integer? slot 1 left, 2 center, 3 right, or nil while unavailable.
function Mod.Game.TakeStarterChoice() end

---Queue one native wild encounter from a live callback on the idle field.
---Read battle.end when wild == 1 for the outcome. A defeat triggers normal whiteout.
---@param species integer Positive species ID up to the configured species limit (default 649).
---@param level integer Opponent level, 1..100.
---@return boolean queued False if above the species limit, busy, unavailable or no party member can battle.
---@param music? integer Native BGM sequence (1000..1299) for this encounter only.
function Mod.Game.StartWildBattle(species, level, music) end

---Add an in-memory single-battle record. Cache its ID for this session only.
---Set the exact ability ID in battle.trainer_mon. The native party format uses ability slots.
---@param name string Display name, 1..48 bytes, rendered up to 15 characters.
---@param class integer Trainer class 1..104.
---@param party integer[][] 1..6 rows of species, level, reserved ability ID, move1, move2?, move3?, move4?
---@param defeat string In-battle loss line, 1..256 bytes, rendered up to 127 characters.
---@param ai integer Combination of basic AI flags 0..7.
---@param rate integer Base prize coefficient 0..255.
---@return integer? id Temporary trainer ID, or nil if unavailable.
---@return string? reason
function Mod.Game.DefineTrainer(name, class, party, defeat, ai, rate) end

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

---@alias EidosDexRegion string Built-in catalog ID or basename of a .dex file.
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
---@param sprite integer|'pokedex'|{species:integer}|{badge:integer}|EidosRewardPixels Item ID, Pokédex, Pokémon icon or custom sprite.
---@param title string 1..63 UTF-8 bytes, without NUL.
---@param subtitle? string Up to 63 UTF-8 bytes, without NUL.
---@param jingle? integer Game music effect ID 1300..1330, default 1302 (item). Zero plays silently.
---@return boolean started False when busy or the ID is outside game limits.
function Mod.Game.ShowReward(sprite, title, subtitle, jingle) end

---@class EidosPlayer
---@field name string? Current saved trainer name, or nil before naming or loading a game.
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

---Give a player-owned Pokémon on an idle field and register it in the Pokédex.
---A full party redirects the gift to the first free PC slot. Record success before retrying.
---@param species integer Species ID (1 through the current species limit).
---@param level integer Initial level (1..100).
---@return 'party'|'box'|nil destination Nil on failure, including full storage.
function Mod.Game.GivePokemon(species, level) end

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

---Localized Bag label.
---@param id integer
---@return string?
function Mod.Game.ItemName(id) end
---@param text string
---@return boolean
function Mod.Game.ShowMessage(text) end
---@param text string
---@param tag? integer
---@return integer? ticket Listen for confirm.done.
function Mod.Game.Ask(text, tag) end

---Open the native entry screen on the next quiet field. Does not rename anything.
---@param title string Nonempty UTF-8, max 512 bytes. The screen uses the first 63 units.
---@param limit? integer 1..10 game characters, default 10.
---@param kind? 0|1|2 0 name (default), 1 ASCII letters and digits, 2 link.
---@return integer? ticket Match text_input.done by ticket. Nil on rejection.
function Mod.Game.TextInput(title, limit, kind) end

---Ask on a ready field. Prompt and labels together use at most 513 UTF-8 bytes including one NUL per string.
---@param prompt string Nonempty, max 128 game characters.
---@param options string[] 1..32 nonempty single-line labels. Each must fit in the field menu.
---@param cursor? integer Initial one-based index. Defaults to 1.
---@return integer? ticket Poll TakeChoice before asking another question. Nil on rejection.
function Mod.Game.Choose(prompt, options, cursor) end

---@param ticket integer Ticket returned by Choose in this mod.
---@return integer? index One-based, 0 if cancelled or unavailable. Nil while pending, unknown or consumed.
function Mod.Game.TakeChoice(ticket) end
