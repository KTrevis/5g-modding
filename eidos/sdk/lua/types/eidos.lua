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
---@field dependencies? string[]
---@field settings? table<string, any>|string
---@field [string] any

---@class EidosStorage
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

---@class EidosMod
---@field Storage EidosStorage
---@field name string
---@field namespace string
---@field Manifest EidosManifest
---@field Settings table<string, any> Defaults merged with profile settings.
---@field Session table<string, any> Flat scalar values survive hot reload.
Mod = {}

---Pause automatic source reloads while a coroutine owns a scene.
---Manual reloads and unloading still take effect immediately.
---@param defer boolean Pass false when the scene ends or is cancelled.
function Mod.DeferReload(defer) end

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

---@class EidosFrame
---@field SetStyle fun(self: EidosFrame, style: EidosStyle)

---@class EidosText: EidosFrame
---@field SetText fun(self: EidosText, text: string)

---@class EidosTexture: EidosFrame
---@field SetTexture fun(self: EidosTexture, path: 'game://ui/icons/bag'|'game://ui/icons/back')

---@class EidosUI
---@field Parent EidosFrame
Mod.UI = {}

---@overload fun(kind: 'Text', name: nil, parent: EidosFrame): EidosText
---@overload fun(kind: 'Texture', name: nil, parent: EidosFrame): EidosTexture
---@param kind 'Frame'|'Panel'
---@param name nil
---@param parent EidosFrame
---@return EidosFrame
function Mod.UI.CreateFrame(kind, name, parent) end
