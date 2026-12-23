---@meta

---@class BattleKitCommand : EidosBattleCommand
---@field cost? integer Deduct when the turn callback omits stock.
---@field ball? integer Native Ball item if the turn omits a capture action.

---@class BattleKitMenu : EidosBattleProfile
---@field commands BattleKitCommand[] Four buttons in native order.
---@field status string[] Status text indexed from one.

---@class BattleKitAPI
---@field stay integer
---@field player integer
---@field opponent integer
---@field hidden integer Keep the opponent masked.
---@field reveal integer Remove the mask after the profile's frame delay.
---@field text fun(key:string, fallback:string):string
---@field profile fun(spec:EidosBattleProfile):EidosBattleProfile Validate a native presentation or a static menu.
---@field menu fun(spec:BattleKitMenu):EidosBattleMenu Build an independent counter and turn handler for each encounter.
