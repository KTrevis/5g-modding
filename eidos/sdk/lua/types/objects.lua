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
---@return {x:integer,z:integer,fineX:number,fineZ:number,owned:boolean,remaining:integer}? target Tile coordinates (fineX and fineZ to 1/256 tile), this mod's ownership and updates left.
function Mod.Game.GetCameraTarget() end

---Pan to a cell center, retaining native height, projection and collision. Call FollowPlayer to release.
---Only one mod can own the target. A map change, load or mod unload also releases it.
---@param x integer Matrix tile column 0..32767.
---@param z integer Matrix tile row 0..32767.
---@param frames? integer 0..65535 camera updates, default 0 for the next update.
---@return boolean accepted False when busy, unsupported or another mod owns the camera.
function Mod.Game.FocusCamera(x, z, frames) end

---Move one loaded scenery model by its current pivot. Changes only the visual
---placement until the chunk reloads. A battle or a full-screen menu keeps it,
---Mod.Game.Warp does not. Coordinates use 1/256-tile precision.
---@param x number Current matrix column, 0..32767.
---@param z number Current matrix row, 0..32767.
---@param toX number Destination column, 0..32767.
---@param toZ number Destination row, 0..32767.
---@param elevation? number Local height in tiles at 1/256 precision, -127.996 to 127.996. Use to distinguish stacked models.
---@return boolean moved False if busy, unavailable, missing or ambiguous.
function Mod.Game.MoveProp(x, z, toX, toZ, elevation) end

---Release this mod's focus. Normal player tracking resumes on the next camera update.
---@return boolean released False when another mod owns the camera.
function Mod.Game.FollowPlayer() end

---Read the player model's displayed facing on an idle grid map.
---@return integer? direction 0 up, 1 down, 2 left or 3 right. Nil if unavailable.
function Mod.Game.GetPlayerFacing() end

---Sample a cell within six tiles per axis at player height on a quiet field.
---A zero mask excludes terrain, object, height and boundary blocks for this direction.
---This is a placement probe. Special travel and scripted rules can differ.
---@param x integer Grid X, 0..32767.
---@param z integer Grid Z, 0..32767.
---@param dir integer 0 north, 1 south, 2 west, 3 east.
---@return integer? mask 2 terrain, 4 object, 8 height, 16 boundary. Nil if unavailable.
function Mod.Game.TileCollision(x, z, dir) end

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

---Set the direction and visual offsets of a non-solid decoration in 1/256 tiles.
---@param token integer
---@param direction integer
---@param x integer
---@param height integer
---@param z integer
---@param animate? boolean
---@return integer status
function Mod.Game.PoseDecoration(token, direction, x, height, z, animate) end

---All scene helpers below require a live callback.
---@return boolean ready True on the idle field with no queued messages.
function Mod.Game.FieldReady() end

---Show a party member in the native field-move animation on the idle field.
---Wait for FieldReady() before changing the map. Does not apply the move.
---@param slot integer One-based party index (1..6).
---@return boolean started False for a busy field, missing member or egg.
function Mod.Game.StartFieldMoveCutIn(slot) end

---@class EidosMapPoint
---@field zone integer
---@field rank integer Display priority in ascending order. Zero hides this marker.
---@field focusedRank integer Priority while in this area.
---@field destination? integer One-based index into the region's towns.
---@field style integer Native symbol index (0..2).
---@field size integer Native hit area.
---@field radius integer Tracker hover radius in map pixels.

---@class EidosMapRegion
---@field points? EidosMapPoint[] Same order as mapMarkers.
---@field id string Asset basename.
---@field name string Map label.
---@field zones? integer[] Ascending list of zone IDs.
---@field towns? {zone:integer, x:integer?, z:integer?, visited:boolean?}[]
---@field native? boolean Use the cartridge map.
---@field badges? integer Eight badge bits. Omit for native storage.
---@field flyMask? integer Bit mask of reachable regions in list order.
---@field dex? string Catalog basename.

---Turn the season cycle off in these zones: they play the spring season and show no season card.
---@param zones integer[]
---@return boolean success
function Mod.Game.DisableSeasons(zones) end

---Read the current Repel's remaining steps. The save stores them.
---@return integer? steps 0 without an active Repel, or nil without a loaded game.
function Mod.Game.RepelSteps() end

---Take one Repel from the Bag and start it without opening the Bag.
---Return false for another item, an empty stock or while a Repel is active.
---@param item 76|77|79 Super Repel, Max Repel or Repel.
---@return boolean success
function Mod.Game.UseRepel(item) end

---Add REMEMBER to the field menu's party list. It opens the native move
---relearner for free and returns to the list. The entry is hidden for Eggs,
---members with nothing to relearn and menus that already hold eight entries.
---Call it while the mod loads or from a callback. Any mod can enable it.
---@param enabled boolean
---@return boolean success
function Mod.Game.SetMoveReminder(enabled) end

---Register regional Fly destinations for the current outdoor zone.
---Consume TakeFlyRequest only for the script picker or missing map data.
---@param enabled boolean
---@return boolean success
function Mod.Game.SetCustomFly(enabled) end

---Consume one pending Fly request after the party menu closes.
---@return integer? slot One-based party slot, or nil if no request is pending.
function Mod.Game.TakeFlyRequest() end

---Apply a soft radial mask to the field until a zone change. Battles are unaffected.
---@param inner integer Full brightness radius in DS pixels.
---@param outer integer End of fade, up to 255. Zero clears the mask.
---@param edge integer RGB tint at the edge, 0x000000..0xFFFFFF.
---@param ramp string Empty to clear, otherwise 257 alpha bytes sampled uniformly in squared radius from inner to outer.
---@param offsetX? integer Horizontal offset from screen center in DS pixels, right positive, -256..255. Defaults to zero.
---@param offsetY? integer Vertical offset from screen center in DS pixels, down positive, -256..255. Defaults to zero.
---@return boolean? success
function Mod.Game.SetRadialLight(inner, outer, edge, ramp, offsetX, offsetY) end

---Set one part of the field's look: sun, lamps, mist and camera (docs/look.md).
---The mod `visual-effects` packs these bytes: load `mods.visual-effects.look` rather than calling this.
---OpenGL only. Battles on the real map take its light too. The player can turn looks off in the settings.
---@param part 0|1|2 0 the numbers of the look, 1 the lights standing in the map, 2 the rules for textures.
---@param data string Little-endian records of that part. Empty to clear it.
---@param frames? integer For part 0, fade over this many 1/60 s, 0..65535. Defaults to zero.
---@return boolean? success False if the records have the wrong size or hold no finite number.
function Mod.Game.SetLook(part, data, frames) end

---Whether the field is drawn with its look now: one is set, the player's settings
---allow it and the renderer has it.
---@return boolean shown
function Mod.Game.LookShown() end

---Draw one animated current per mod on a single 32×32 Kenon water block.
---Call on zone entry. Does not move the player. Zero dimensions clear the effect.
---@param x integer First column (0..31).
---@param z integer First row (0..31).
---@param width integer Columns within this block (0..32).
---@param height integer Rows within this block (0..32).
---@param dir EidosDirection Direction of flow.
---@param period integer 1..255 field ticks per texel.
---@param sheetWidth 8|16|32|64
---@param sheetHeight 8|16|32|64
---@return boolean? accepted Nil outside the field or on invalid bounds.
function Mod.Game.SetWaterCurrent(x, z, width, height, dir, period, sheetWidth, sheetHeight) end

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

---Renew the clock and progress counter for one field or battle frame.
---@param centiseconds integer
---@param completed integer
---@param total integer From 1 to 255.
---@return integer? accepted
function Mod.Game.FieldTimer(centiseconds, completed, total) end

---Open a themed board for one frame. A tap returns the B button mask.
---@param title string
---@param subtitle string
---@param rows {label:string,value:string,item:integer,status:string,bonusItem?:integer,bonus?:string,claimed?:boolean,bonusClaimed?:boolean}[] One to four entries. With headings, supply bonusItem and bonus per row. Claimed flags default to false.
---@param headings? string[] Four column names for label, value, item with status, and bonusItem with bonus. Each heading and bonus has at most 23 UTF-8 bytes.
---@return integer? buttons Held button mask, or nil if unavailable.
function Mod.Game.RecordBoard(title, subtitle, rows, headings) end

---Renew a full-screen indexed image for one frame. See lua-quests.md for the format.
---@param width integer
---@param height integer
---@param data string
---@return integer? buttons Held button mask, or nil if unavailable.
---@return integer x Click column or -1.
---@return integer y Click row or -1.
function Mod.Game.PixelScreen(width, height, data) end

---Play a sound effect on the idle field.
---@param seq integer|string Qualified SDAT name or native effect ID 1350..2074 or an appended sequence on players 1..5.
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
---@param passive? boolean Leave game controls active for ambient effects.
function Mod.Game.FieldOverlay(data, passive) end

---@alias EidosPanelKey 'A'|'B'|'X'|'Y'|'L'|'R'|'LR'|'Select'|'Start'|'Up'|'Down'|'Left'|'Right'

---@class (exact) EidosPanelText
---@field align? 'left'|'center'|'right'
---@field width? integer Longest width in pixels. Longer text ends with an ellipsis.
---@field shadow? integer RGB, default 0x424242.

---@class (exact) EidosPanelCap
---@field width? integer Click area, default the key and its label.
---@field height? integer
---@field color? integer RGB fill of the cap.
---@field edge? integer RGB edge of the cap.

---@class (exact) EidosPanelPicture
---@field archive string Numbered archive, for example 'a/1/8/0'.
---@field member integer Character member, or a model or texture file when columns is omitted.
---@field palette? integer Palette member for characters. The first row of 16 colors is used.
---@field columns? integer Width in 8-pixel tiles, 1..32. Supply it with rows for 4-bit characters.
---@field rows? integer Height in tiles.
---@field scale? integer 1..4, default 1.
---@field silhouette? integer RGB fill that hides the picture and keeps its outline.

---@class EidosPanelInput
---@field buttons integer Held button mask, including keys clicked with the pointer.
---@field hit? integer Last region clicked.
---@field width integer Usable canvas width. Positions are DS-sized pixels.
---@field height integer Usable canvas height, at least 270.
---@field top integer Pixels covered by the system at the top.
---@field wheel integer Above 0 when scrolled up, below 0 when scrolled down.

---One frame of a window drawn over the live map, with the game's font, icons and theme.
---Add elements from back to front, then call show. Colors are RGB integers.
---@class EidosFieldPanel
---@field fill fun(self: EidosFieldPanel, x: number, y: number, w: number, h: number, color: integer, alpha?: integer)
---@field box fun(self: EidosFieldPanel, x: number, y: number, w: number, h: number, color: integer, edge: integer, corner?: integer, alpha?: integer) Bevelled panel.
---@field text fun(self: EidosFieldPanel, x: number, y: number, text: string, color: integer, spec?: EidosPanelText) At most 255 bytes, in the standard font.
---@field pokemon fun(self: EidosFieldPanel, x: number, y: number, species: integer, form?: integer, silhouette?: integer) 32x32 icon. A silhouette color hides an unknown species.
---@field types fun(self: EidosFieldPanel, x: number, y: number, species: integer, form?: integer)
---@field key fun(self: EidosFieldPanel, x: number, y: number, key: EidosPanelKey, label?: string, spec?: EidosPanelCap) Name of the bound key or pad button. A click presses it.
---@field hit fun(self: EidosFieldPanel, id: integer, x: number, y: number, w: number, h: number) Click region 1..65535.
---@field ball fun(self: EidosFieldPanel, x: number, y: number)
---@field line fun(self: EidosFieldPanel, x: number, y: number, x2: number, y2: number, color: integer, alpha?: integer)
---@field shade fun(self: EidosFieldPanel, x: number, y: number, w: number, h: number, top: integer, bottom: integer, light?: integer) Vertical color ramp. A light of 1..255 adds leaning bands of white.
---@field item fun(self: EidosFieldPanel, x: number, y: number, item: integer, silhouette?: integer) 32x32 Bag icon.
---@field badge fun(self: EidosFieldPanel, x: number, y: number, slot: integer, silhouette?: integer) Badge 0..7 of the active region, 24x24.
---@field picture fun(self: EidosFieldPanel, x: number, y: number, spec: EidosPanelPicture) Picture from the game's data, replaced members included. Nothing is drawn if it is missing.
---@field blur fun(self: EidosFieldPanel) Blur and dim the world behind this window.
---@field show fun(self: EidosFieldPanel, take?: boolean|EidosPanelKey[]): EidosPanelInput? Draw once. Every key is kept from the game by default, none with true, or only those listed.

---@return EidosFieldPanel
function Mod.Game.FieldPanel() end

---Hour of the clock that lights the field, in the player's local time.
---@return integer? hour 0..23. Nil if unavailable.
function Mod.Game.ClockHour() end

---Local Gregorian day number. January 1, 1 CE is day 1.
---@return integer? day Nil if unavailable.
function Mod.Game.ClockDay() end

---Day of the week on the same clock, in the player's local time.
---@return integer? weekday 0 (Sunday) to 6 (Saturday). Nil if unavailable.
function Mod.Game.ClockWeekday() end

---Read the field track including queued changes. Save it before changing music.
---@return integer? seq Nil outside the idle field.
function Mod.Game.FieldMusic() end

---@return boolean? busy True during a music transition, nil outside the idle field.
function Mod.Game.MusicBusy() end

---Change field music. Does not override a pending transition or a suspended track.
---@param seq integer|string Qualified SDAT name or existing music sequence ID (1000..1299 or an appended sequence on player 0).
---@param fadeOut? integer Frames 0..65535, default 6.
---@param fadeIn? integer Frames 0..65535, default 6.
---@return boolean queued False if busy, invalid or unavailable.
function Mod.Game.ChangeMusic(seq, fadeOut, fadeIn) end

---Start the native shop. Poll FieldReady on a later frame for return to the field.
---@param mode? 'buy'|'sell' Default buy. Sell opens the bag.
---@return boolean started False when unavailable or busy.
function Mod.Game.OpenShop(mode) end

---@class EidosDaycare
---@field name string Boarder's nickname.
---@field compatibility integer Native compatibility score for the pair, zero for a single boarder.
---@field species integer
---@field personality integer
---@field level integer Current level including experience earned while boarded.
---@field gained integer Levels gained since deposit.
---@field price integer Current withdrawal fee.

---Add an Egg to a free party slot without registering a catch.
---@param species integer
---@return boolean
function Mod.Game.GiveEgg(species) end

---@return boolean
function Mod.Game.DaycareEggReady() end

---@return boolean received
function Mod.Game.ReceiveDaycareEgg() end

---Permanently decline the pending Egg. Requires explicit confirmation by the player.
---@return boolean declined
function Mod.Game.DeclineDaycareEgg() end

---Inspect one boarder on an idle field.
---@param boarder? integer One-based index, default 1.
---@param pair? boolean Also accept a breeding pair.
---@return EidosDaycare? boarder
---@return string? reason empty, occupied (breeding pair) or unavailable.
function Mod.Game.GetDaycare(pair, boarder) end

---Board one party member. Keep a battle-ready member in the party.
---@param slot integer One-based party slot.
---@param personality integer Identity read from the selected party member.
---@return boolean deposited
---@return string? reason occupied, stale, last, egg or unavailable.
---@param pair? boolean Allow a second boarder.
function Mod.Game.DepositDaycare(slot, personality, pair) end

---Pay the quoted price and return the boarder to the party.
---@param personality integer From GetDaycare.
---@param price integer From GetDaycare.
---@return integer? slot One-based party slot on success.
---@return string? reason empty, occupied, stale, full, funds or unavailable.
---@param pair? boolean Allow a second boarder.
---@param boarder? integer One-based index of the quoted boarder, default 1.
function Mod.Game.WithdrawDaycare(personality, price, pair, boarder) end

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
---@param traits? EidosWildTraits Drawn in advance. Anything left out keeps the game's own roll.
function Mod.Game.StartWildBattle(species, level, music, traits) end

---@class (exact) EidosWildTraits
---@field form? integer Form 0..255. 31 picks any of the species' forms, as in an encounter table.
---@field ability? 1|2|3 First, second or hidden ability. Falls back to the first if the species has no such ability.
---@field ivs? integer[] Six values 0..31 in HP, Atk, Def, Sp. Atk, Sp. Def, Speed order.
---@field shiny? boolean True forces a shiny. False or nil keeps the game's own roll.

---@alias EidosWildMethod 'grass'|'darkGrass'|'surf'|'fishing'|'floor'

---@class EidosWildSlot
---@field species integer
---@field form integer Form 0..30. 31 means a random form.
---@field minLevel integer
---@field maxLevel integer
---@field share integer Percentage of the encounters of this kind.

---@class EidosWildKind
---@field rate integer Encounter rate of the zone for this kind, above 0.
---@field slots EidosWildSlot[] In table order. A species may fill several slots.

---@class EidosWildEncounters
---@field grass? EidosWildKind Grass and cave floors.
---@field darkGrass? EidosWildKind
---@field shakingGrass? EidosWildKind Rustling grass and dust clouds.
---@field surf? EidosWildKind
---@field ripple? EidosWildKind
---@field fishing? EidosWildKind
---@field fishingRipple? EidosWildKind

---Read the wild table in use on the idle field, with the season and every mod applied.
---@param rod? integer Item ID of a rod with its own tables. Omit for the zone's table.
---@return EidosWildEncounters? encounters Nil on a busy field or in a zone without a table.
function Mod.Game.WildEncounters(rod) end

---Start the game's rustling effect on a random tile the player can walk or surf to.
---Only one spot exists at a time. It never touches the game's own rustling grass.
---@param method EidosWildMethod Fishing picks a water tile next to the reachable shore, floor any dry tile.
---@param nearest? integer Fewest steps to the tile, 1..12, default 3.
---@param farthest? integer Most steps to the tile, 1..12, default 8.
---@param roll? integer Selects the tile. Omit for a random one.
---@return integer? x Nil if no tile fits, the field is busy or another mod owns the spot.
---@return integer? z
---@return integer? sound The game's own rustle for Mod.Game.PlaySound, 0 when unknown.
function Mod.Game.StartWildSpot(method, nearest, farthest, roll) end

---@return boolean active False once the map has closed or the spot was stopped.
---@return number? x The tile's place in the window: 0 at the left, 1 at the right, beyond when out of view.
---@return number? y 0 at the top, 1 at the bottom.
function Mod.Game.WildSpotActive() end

---Remove this mod's spot, if any.
function Mod.Game.StopWildSpot() end

---Tell grass from bare ground around the player, as the grass table serves both.
---@return "grass"|"floor"|nil ground Nil if no encounter tile is within 12 steps.
function Mod.Game.WildGround() end

---@param species integer
---@param form integer
---@param slot 1|2|3 First, second or hidden ability.
---@return string? name Localized name, nil if the species has no such ability.
function Mod.Game.SpeciesAbility(species, form, slot) end

---Localized name of a zone, as shown on arrival.
---@param zone integer
---@return string? name
function Mod.Game.PlaceName(zone) end

---@class EidosTrainerTraining
---@field ivs integer[] Six values 0..31 in HP, Atk, Def, Sp. Atk, Sp. Def, Speed order.
---@field evs integer[] Six values 0..255 in the same order.
---@field nature? integer Nature ID 0..24, default 0.
---@field friendship? integer 0..255, default 0.
---@field shiny? boolean Default false.

---@class EidosTrainerMember: integer[]
---@field training? EidosTrainerTraining Optional overrides applied before battle.trainer_mon.

---Add an in-memory trainer record. Cache its ID for this session only.
---Set the exact ability ID in battle.trainer_mon. The native party format uses ability slots.
---@param name string Display name, 1..48 bytes, rendered up to 15 characters.
---@param class integer Trainer class 1..104, or one the mod adds (docs/game-tables.md, trainer_classes.txt).
---@param party EidosTrainerMember[]|integer[][] 1..6 rows of species, level, reserved ability ID, move1, move2?, move3?, move4?
---@param defeat string In-battle loss line, 1..256 bytes, rendered up to 127 characters.
---@param ai integer Combination of basic AI flags 0..7.
---@param rate integer Base prize coefficient 0..255.
---@param double? boolean Use a double battle with a single opposing trainer and at least two Pokémon.
---@return integer? id Temporary trainer ID, or nil if unavailable.
---@return string? reason
function Mod.Game.DefineTrainer(name, class, party, defeat, ai, rate, double) end

---Append a session-only copy of a single or double trainer. Cache the returned ID.
---Keeps the source's AI, items, prize, party format and intro. Supply new speech.
---@param name string 1..48 bytes, rendered up to 15 characters.
---@param source integer Existing trainer ID.
---@param slots integer[] 1..6 one-based source party slots. Repeats are allowed.
---@param lines table<integer,string> Required defeat (1), optional battle lines (17, 19, 20). Each 1..256 bytes, rendered up to 127 characters.
---@param class? integer Override the intro class. Zero or nil keeps the source class.
---@param seed? integer Trainer ID for personality generation. Defaults to source.
---@return integer? id Temporary trainer ID, or nil if unavailable.
---@return string? reason
function Mod.Game.CopyTrainer(name, source, slots, lines, class, seed) end

---Queue a single or double trainer battle on the idle field. Listen for battle.end.
---Losing returns to the field without a blackout. Heal fainted parties there.
---@param id integer Existing single or double battle trainer row, starting at 1.
---@param name string Display name, 1..48 bytes, rendered up to 15 characters.
---@param class? integer Trainer class 1..104, or one the mod adds (docs/game-tables.md, trainer_classes.txt). Zero or nil retains the original.
---@param music? integer Battle sequence ID (native BGM or appended player 0). Defaults to the trainer theme.
---@param rivals? { [integer]: integer[], names?: string[] } Two allies as {species, level, move1, move2, move3, move4}. Optional VS names in Red, Blue order, then three foes from left to right.
---@return boolean queued False if busy, no party, or an invalid trainer row.
function Mod.Game.StartTrainerDuel(id, name, class, music, rivals) end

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

---Read the localized name only for a species already seen in the Pokédex.
---@param species integer
---@return string? name
function Mod.Game.SeenSpeciesName(species) end

---Register a sighting of the standard form from a picture, without granting a Pokémon.
---@param species integer
---@return boolean seen True if the entry was already seen or has been recorded.
function Mod.Game.DexSighting(species) end

---@class EidosPlayer
---@field sex integer? Saved player appearance (0 or 1), if available.
---@field name string? Current saved trainer name, or nil before naming or loading a game.
---@field position {x:integer, y:integer, z:integer}?
---@field money integer
---@field zone integer
---@field badges integer

---@class EidosInventory
---@field IsHeld fun(self:EidosInventory, id:integer):boolean? True if a party, PC or Day Care Pokémon holds this item ID. Returns nil outside the quiet field or if unavailable. Scans all boxes, so avoid polling each frame.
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

---Read the move name from the active game text bank during a live callback.
---@param id integer Positive move ID within the loaded game’s move table.
---@return string? name Nil if the move or text is unavailable.
function Mod.Game.MoveName(id) end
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
