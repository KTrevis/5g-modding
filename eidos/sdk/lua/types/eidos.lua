---@meta

---Globals provided by the Eidos runtime. This file is for editors only.
---@class EidosManifest
---@field id? string
---@field name? string
---@field state? string
---@field version? string
---@field description? string
---@field author? string
---@field api? integer
---@field lua? string
---@field library? 'lua'
---@field dependencies? string[]
---@field luaImports? table<string,string>
---@field settings? table<string, any>|string
---@field [string] any

---@class EidosStorage
---@field SetBlocked fun(blocked: boolean) Suppress gameplay callbacks and fail saves for this mod until recovery. Save-load events still run.
---@field InStep fun(): boolean? True if this mod's storage matches the current game save, false on mismatch, nil if unknown.
---@field Load fun(): string? Returns the SDK save payload, or an empty string for a new save.
---@field Store fun(bytes: string): boolean Stores up to 64 KiB from a callback.

---@class EidosCommand
---@field opcode integer
---@field pc integer
---@field nargs integer Operand length in bytes.
---@field GetU8 fun(self: EidosCommand, offset: integer): integer
---@field GetU16 fun(self: EidosCommand, offset: integer): integer
---@field GetU32 fun(self: EidosCommand, offset: integer): integer
---@field SetU8 fun(self: EidosCommand, offset: integer, value: integer)
---@field SetU16 fun(self: EidosCommand, offset: integer, value: integer)
---@field SetU32 fun(self: EidosCommand, offset: integer, value: integer)

---@class EidosFieldEvent
---@field zone integer
---@field object_id? integer Absent for tile interactions.
---@field x integer
---@field z integer

---@alias EidosFieldHandler fun(event: EidosFieldEvent): boolean

---@class EidosBattleCommand
---@field label? string Override the native button name.
---@field message? string Display while this command plays.
---@field icon? integer Item projectile. Omit to skip animation.
---@field impact? integer Sound at impact.
---@field escape? integer 0 continue, 1 player leaves, 2 opponent leaves.

---@class EidosBattleResult
---@field caught? boolean Successful capture. Requires a nonzero Ball item.
---@field shakes? integer Shake count, 0..3.
---@field state? integer Message index, 0..3.
---@field stock? integer Remaining stock, 0..255.
---@field ball? integer Standard Ball item, 1..16. Zero skips the throw.
---@field escape? integer 0 continue, 1 player leaves, 2 opponent leaves.

---@alias EidosBattleMenu fun(stock:integer, resolve:fun(choice:integer, stock:integer):EidosBattleResult):EidosBattleProfile

---@class EidosBattleProfile
---@field commands? EidosBattleCommand[] Four buttons in native order.
---@field turn? fun(choice:integer):EidosBattleResult Decision callback for interactive menus.
---@field markSeen? boolean Register the enemy in the Pokédex when scripting the menu.
---@field status? string[] Idle messages for states 0..3.
---@field stock? string Optional counter label.
---@field stockCount? integer Initial counter, 0..255.
---@field release? integer Projectile release sound.
---@field intro? string[] Opening and reveal or release messages.
---@field frames? integer Delay before reveal or release.
---@field ball? integer Demonstration Ball item, 1..16.
---@field mask? integer 0 native, 1 persistent, 2 timed.
---@field maskColor? integer RGB555 silhouette color.
---@field originalBackdrop? boolean Use the native battle backdrop.
---@field demo? boolean Run an automatic demonstration using temporary parties.
---@field trainer? boolean Keep a trainer on the near side.
---@field instructor? integer Demonstration trainer skin slot, 1..255.
---@field releaseFrame? integer Throw animation frames before release.
---@field flightFrames? integer Projectile flight duration.
---@field throwFrames? integer Total animation duration including flight.

---@class EidosField
---@field Register fun(hidden: EidosFieldHandler, interact: EidosFieldHandler, update: fun()) Once at initialization. Return true to hide the object or consume interaction. Update runs after actor movement each frame.
---@field position fun(id: integer): {x: integer, y: integer, z: integer, dir: EidosDirection}?, string?
---@field OnActorUpdate fun(callback: fun()) Once per VM. Runs before zone callbacks on actor or zone updates.
---@field sight fun(id: integer, range: integer, dir?: EidosDirection): integer?, string? Distance in tiles within range 1..255.
---@field spin fun(dir: EidosDirection) Hold direction for the current tick.
---@field playerIdle fun(): boolean
---@field setMapRoamers fun(markers: {zone:integer,species:integer}[]): boolean Replace this campaign’s roaming icons on regional maps (up to 16).
---@field mapMarkers fun(key: string): {zone:integer,x:integer,y:integer}[] Read a regional map index in file order.
---@field setMapRegions fun(regions: EidosMapRegion[]): boolean Publish a complete snapshot. An empty list clears it.
---@field regionState fun(index: integer, visits?: integer): integer? Read a zero-based region's badge flags. Optionally replace its visit flags.
---@field waitTrade? fun() Optional callback while waiting for an exchange.
---@field selectParty fun(start: integer): integer Pass 1 to open the picker or 0 to poll.
---@field catalog fun(stock: string): integer Open a packed list of up to 40 entries.
---@field dexPage fun(species: integer, tick: integer): integer
---@field startBattle fun(species: integer, level: integer, profile?: EidosBattleProfile, music?: integer, traits?: EidosWildTraits): integer
---@field attachBattle fun(profile: EidosBattleProfile): integer Attach to the current native cast.
---@field battleTurn fun(choice?: integer, result?: EidosBattleResult): integer? Poll without arguments or reply to a pending command.

---@class EidosMod
---@field ReportAction? fun(action:integer)
---@field ReportContext? fun(zone:integer?, x:integer?, y:integer?, z:integer?, quest:string?, ready:boolean, trainer:string?, scene:string?, script:string|function|nil, flags:string?)
---@field Field EidosField
---@field Loaded table<string, any> Already required module exports in this VM. Rebuilt on reload. No file access.
---@field Storage EidosStorage
---@field name string
---@field namespace string
---@field Manifest EidosManifest
---@field Settings table<string, any> Defaults merged with profile settings.
---@field Session table<string, any> Flat scalar values survive hot reload.
Mod = {}

---During initialization, check a declared import and its minimum compatible version.
---@param id string
---@return boolean
function Mod.HasLibrary(id) end

---Read a location in the current coroutine without access to stack values.
---@param level integer 0 for the calling Lua line, up to 32 callers back.
---@return string? location Basename and line (file.lua:42), absent for native or missing frames.
function Mod.SourceLocation(level) end

---Read explicit rows from this mod’s manifest table. Defaults are omitted.
---@param name string 1..31 bytes.
---@return table<integer,integer>? rows A detached copy, or nil if missing or larger than 8192 rows.
function Mod.ReadTable(name) end

---Publish a native lookup table once during initialization. Last active mod wins per key.
---@param name string 1..31 bytes, up to 32 tables per mod.
---@param rows table<integer,integer> Up to 8192 signed 32-bit key/value pairs. Copied on export.
function Mod.ExportTable(name, rows) end

---Publish up to 256 KiB of immutable data. Pass nil to withdraw it.
---@param topic string
---@param data string|nil
function Mod.Publish(topic, data) end

---@class EidosPublication
---@field source string Publisher's state namespace
---@field data string

---Read a detached snapshot in mod load order.
---@param topic string
---@return EidosPublication[]
function Mod.Published(topic) end

---Pause automatic source reloads while a coroutine owns a scene.
---Manual reloads and unloading still take effect immediately.
---@param defer boolean Pass false when the scene ends or is cancelled.
function Mod.DeferReload(defer) end

---Reserve the field for one mod. Only the owner can release it.
---@param acquire boolean
---@return boolean
function Mod.SceneLock(acquire) end

---Register at load time. Return true to replace the original command.
---@param vm 'field'|'battle'
---@param opcode integer
---@param callback fun(command: EidosCommand): boolean|integer|nil
function Mod.OnScript(vm, opcode, callback) end

---Returns the localized string or the key if no translation exists.
---@param key string
---@return string
function Mod.GetString(key) end

---Register once during initialization. Runs before activation, without game writes.
---An error rejects the candidate and preserves the previous instance.
---@param callback fun(reason: 'load'|'reload')
function Mod.OnLoad(callback) end

---Register once during initialization. Runs before cleanup of an active instance.
---Session values have already been copied on reload. Game writes are disabled.
---@param callback fun(reason: 'reload'|'stop')
function Mod.OnUnload(callback) end

---Replaces the current frame callback.
---@param callback fun(tick: integer)
function Mod.OnFrame(callback) end

---@class (exact) EidosStyle
---@field width? number
---@field height? number
---@field padding? number
---@field gap? number
---@field flexGrow? number
---@field flexDirection? 'column'|'row'
---@field alignItems? 'flex-start'|'center'|'flex-end'|'stretch'
---@field flexWrap? 'nowrap'|'wrap'

---@class EidosImage

---@class EidosAssets
Mod.Assets = {}

---Decode a mod-relative PNG, up to 256x256 pixels and 512 KiB. Raises on failure.
---Available with the UI extension. Keep and reuse the image across frames.
---@param path string Relative path using / and ending in .png
---@return EidosImage
function Mod.Assets.loadImage(path) end

---@class EidosFrame
---@field SetStyle fun(self: EidosFrame, style: EidosStyle)
---@field SetPosition fun(self: EidosFrame, x: integer, y: integer) Absolute position in parent pixels, -8192 to 8192 per axis.
---@field SetVisible fun(self: EidosFrame, visible: boolean) Hidden frames take no layout space.

---@class EidosText: EidosFrame
---@field SetText fun(self: EidosText, text: string)

---@class EidosTexture: EidosFrame
---@field SetTexture fun(self: EidosTexture, path: EidosImage|'game://ui/icons/bag'|'game://ui/icons/back')

---@class EidosUI
---@field Parent EidosFrame
Mod.UI = {}

---Create a persistent texture at its original size. Call once per widget.
---@param image EidosImage
---@param x integer Pixels from the safe area's left edge, -8192 to 8192.
---@param y integer Pixels from the safe area's top edge, -8192 to 8192.
---@return EidosTexture
function Mod.UI.drawImage(image, x, y) end

---@overload fun(kind: 'Text', name: nil, parent: EidosFrame): EidosText
---@overload fun(kind: 'Texture', name: nil, parent: EidosFrame): EidosTexture
---@param kind 'Frame'|'Panel'
---@param name nil
---@param parent EidosFrame
---@return EidosFrame
function Mod.UI.CreateFrame(kind, name, parent) end

---@class EidosEggParent
---@field species integer Read only. Species ID.
---@field otId integer Read only. Full 32-bit original trainer ID.
---@field language integer Read only. Game language ID.
---@field item integer Read only. Held item ID, or 0 if empty.

---Day Care only, before the first shiny check. The first shiny ends the roll.
---@class EidosEggShinyRoll
---@field parents EidosEggParent[] Read only. Exactly two parents in breeding order.
---@field playerId integer Read only. Full 32-bit trainer ID of the player receiving the egg.
---@field extraRolls integer Writable, 0..255 additional attempts. Starts at 5 for different languages, otherwise 0.

---@class EidosFishingSlot
---@field rod integer Item used for this cast.
---@field zone integer
---@field roll integer Native random roll, 0..99.
---@field weights integer Campaign's integer for this rod and zone.
---@field slot integer Set to 0..4. Leave at 255 for the native distribution.

---Choose the slot before wild generation, only for this mod's rod weight rows.
---@param callback fun(cast:EidosFishingSlot)
function Mod.OnFishingSlot(callback) end

---@class EidosFieldItem
---@field item integer Selected key item ID.

---Called on Use in the field Bag. Return true to close the Bag without
---consuming the item. Start dialogue only once the field becomes idle.
---@param callback fun(event:EidosFieldItem):boolean?
function Mod.OnFieldItem(callback) end

---@class EidosRoamer
---@field species integer Read only.
---@field finished integer 0 on single wild generation, 1 at the end of a roaming battle.
---@field roaming integer Set to 1 at generation to use the native roaming AI.
---@field personality integer Unsigned 32-bit identity.
---@field ivs integer Six packed 5-bit IVs, HP first.
---@field nature integer Nature ID, 0..24.
---@field hp integer Current hit points, clamped to maximum on restoration.
---@field status integer Native party status condition.

---Subscribe during initialization. At generation, identify the encounter and
---restore its state. End-of-battle values are snapshots, changes are ignored.
---@param callback fun(event:EidosRoamer)
function Mod.OnRoamer(callback) end
