---@meta

---@class EidosQuestState
---@field fields table<string, 'boolean'|'number'|'string'> Flat, optional session keys.
---@field migrate? fun(bytes:string):table<string,any> Read nonempty legacy data before switching to Q1. Excludes custom codecs.
---@field decode? fun(bytes:string):table<string,any> Empty bytes mean a new game.
---@field encode? fun(data:table<string,any>):string At most 65536 bytes.

---@class EidosQuestTile
---@field x integer
---@field z integer
---@field y? integer
---@field dir? integer

---@class EidosWalker
local Walker = {}
---@return EidosQuestTile? tile
---@return string? reason 'absent' or 'unavailable'
function Walker:position() end

---Scene only. Z then X, no pathfinding. Stop adjacent to an actor.
---@overload fun(self:EidosWalker, target:EidosWalker):boolean,string?
---@param x integer Grid cell 0..32767.
---@param z integer Grid cell 0..32767.
---@return boolean reached
---@return string? reason Includes 'blocked', 'absent', 'unavailable' and 'stale'.
function Walker:walkTo(x, z) end

---@class EidosQuestPlayer:EidosWalker
local Player = {}
---Quest scene only. Walk Z then X, rotating the player sprite once per 16 frames.
---Uses normal collisions and restores native facing when movement stops.
---@param x integer Grid column 0..32767.
---@param z integer Grid row 0..32767.
---@return boolean reached
---@return string? reason 'blocked' or 'unavailable'
function Player:spinTo(x, z) end
---@param id integer Item ID.
---@return boolean present
function Player:hasItem(id) end
---@param id integer Remove one item from the player's bag.
---@return boolean removed
function Player:handOverItem(id) end
---@param id integer Item ID.
---@param title? string Show a reward if supplied, 1..63 UTF-8 bytes.
---@param caption? string Up to 63 UTF-8 bytes.
---@param jingle? integer 1300..1330, or 0 for silence.
---@return boolean added
function Player:receiveItem(id, title, caption, jingle) end
---@param national? boolean Also enable the National Dex.
---@param title? string Show a reward if supplied, 1..63 UTF-8 bytes.
---@param caption? string Up to 63 UTF-8 bytes.
---@param jingle? integer 1300..1330, or 0 for silence.
---@return boolean granted
function Player:receivePokedex(national, title, caption, jingle) end
---Scene only. Wait for the party to be healed.
function Player:heal() end

---@class EidosQuestNPC:EidosWalker
---@field talk? function
---@field source? string
local NPC = {}
---@param predicate fun():boolean Non-yielding visibility check before spawn.
function NPC:visibleWhen(predicate) end
---@param callback fun() Scene started by A on this exact actor.
---@param when? fun():boolean Non-yielding guard. False permits native interaction.
function NPC:onTalk(callback, when) end

---Query native straight-line sight on the idle grid, including height and obstacles.
---Does not start a battle or check the trainer's defeated state.
---@param range integer Maximum distance in tiles, 1..255 inclusive.
---@param dir? integer 0 up, 1 down, 2 left, 3 right. Defaults to the NPC's facing.
---@return integer? distance Tiles to the player, including the player's cell.
---@return string? reason 'unseen', 'absent' or 'unavailable' on failure.
function NPC:sightDistance(range, dir) end

---In a quest scene, show the trainer alert, approach and turn the player.
---@param range integer Maximum distance in tiles (1..255).
---@param dir? integer 0 up, 1 down, 2 left, 3 right.
---@return boolean success
---@return string? reason
function NPC:approachPlayer(range, dir) end

---@param dir integer 0 up, 1 down, 2 left, 3 right.
---@return boolean success
---@return string? reason
function NPC:face(dir) end
---@param text string Scene dialogue, 1..512 UTF-8 bytes.
function NPC:say(text) end
---@param trainer integer Single trainer ID, starting at 1.
---@param name string 1..48 UTF-8 bytes.
---@param class? integer 1..104 or zero for the original.
---@param music? integer Override the battle music for this duel.
---@param rivals? { [integer]: integer[], names?: string[] } Temporary allies and optional VS names for a triple.
---@return integer outcome Compare with Mod.Game.OUTCOME_WIN.
function NPC:battle(trainer, name, class, music, rivals) end

---@class EidosQuestMap
---@field trackSource? fun():string?
---@field trackHandler? fun(kind:string, index:integer)
---@field trackTrainer? fun(id:string, x:integer?, z:integer?, dir:integer?, sight:integer, retired:function?, stationary:boolean?, npc?:EidosQuestNPC, lane?:integer)
---@field trackEvent? fun(kind:string, id:string, detail?:string)
---@field trackArea? fun(area:table)
local Map = {}
---@param id integer Object ID, 0..65535. Spawned actors support onTalk only.
---@return EidosQuestNPC
function Map:npc(id) end
---@param callback fun(previous:integer?, reason:'route'|'load'|'new') Schedule scenes with run.
function Map:onEnter(callback) end
---@param callback fun(event:EidosPlayerStep) Tile changes outside active scenes. Excludes turns and arrival.
function Map:onStep(callback) end

---Run once per ready field tick outside quest scenes. Do not yield here.
---@param callback fun()
function Map:onIdle(callback) end

---@class EidosTileInteraction
---@field zone integer Current zone.
---@field x integer Target column.
---@field y integer Height at the player's position in grid units.
---@field z integer Target row.
---@field dir integer Facing, 0 up, 1 down, 2 left, 3 right.

---Register once per cell. A on the grid checks NPCs first, then this handler,
---then native signs and tile effects if no mod accepted the interaction.
---@param x integer Target grid column 0..32767.
---@param z integer Target grid row 0..32767.
---@param callback fun(event:EidosTileInteraction) Runs as a scene.
---@param when? fun(event:EidosTileInteraction):boolean Non-yielding guard. False permits fallback.
function Map:onInteract(x, z, callback, when) end

---@class EidosQuest
---@field player EidosQuestPlayer
---@field data table<string,any> Available after state().
local Quest = {}
---@param spec EidosQuestState Declare once during initialization.
---@return table<string,any>
function Quest.state(spec) end

---Retry a suspended load after restoring the matching files.
---@return boolean ready
function Quest.retryStorage() end
---@param zone integer Map ID 0..65534.
---@return EidosQuestMap
function Quest.map(zone) end
---@param callback fun() Once on the first ready field after load, reload or new game.
function Quest.onReady(callback) end
---@param callback fun(data: table<string,any>) Before replacing state on new game or save load.
function Quest.onReset(callback) end
---@param callback fun(data: table<string,any>) Before encoding the current save.
function Quest.onBeforeSave(callback) end
---@param name string Diagnostic name.
---@param script fun() Runs on the ready field and can yield.
---@return boolean started False while another scene runs.
function Quest.run(name, script) end

---@alias ScenarioActor {Inspect: function, Play: function, Pause: function}

---Wait for a finite NPC sequence started in parallel with another action.
---Pauses the route on timeout. Returns the last inspection when available.
---@param actor ScenarioActor
---@param timeout? integer Frames, default 240
---@return boolean success
---@return string? reason
---@return table? info
function Quest.waitForWalk(actor, timeout) end

---Play a finite list of steps and wait inside the current scene.
---@param actor ScenarioActor
---@param steps table[]
---@param timeout? integer Frames, default 240
---@return boolean success
---@return string? reason
---@return table? info
function Quest.walk(actor, steps, timeout) end
---@return string? name
function Quest.active() end

--- True while `eidosctl explore on` refuses every battle. Always nil outside development sessions.
---@return boolean? exploring
function Quest.exploring() end
---Stop the current scene and release its movement lease.
function Quest.cancel() end
---@param text string Scene dialogue, 1..512 UTF-8 bytes.
function Quest.say(text) end
---@param text string Scene question, 1..512 UTF-8 bytes.
---@return integer answer 1 yes, 0 no.
function Quest.ask(text) end
---Wait for a native field menu. Same limits as Mod.Game.Choose. Raises on rejection.
---@param prompt string Menu question.
---@param options string[] 1..32 nonempty single-line labels.
---@param cursor? integer Initial one-based index. Defaults to 1.
---@return integer? index One-based selection, nil on cancellation or display failure.
function Quest.choose(prompt, options, cursor) end

---Only from encounter.wild during a native cast. A missed bite returns nil to the callback.
---@param profile EidosBattleProfile
---@param onReturn? fun(outcome:integer?) A zone change cancels this callback.
---@return boolean attached
function Quest.attachBattle(profile, onReturn) end

---Scene only. Wait for a scripted encounter and return to the field.
---@param species integer
---@param level integer
---@param profile? EidosBattleProfile Omit for a native wild encounter.
---@param music? integer Sequence ID, 1000..1299.
---@param traits? EidosWildTraits Drawn in advance, as by a search device.
---@return integer|true|nil outcome Native outcome, true for a completed demonstration, nil when rejected or cancelled.
function Quest.wildBattle(species, level, profile, music, traits) end

---Scene only. Choose a party member or a member of one PC box. Same byte limit as choose.
---@param prompt string
---@param label fun(mon:EidosPokemon, slot:integer):string? Return nil to reject a party member or hide a box slot.
---@param box? integer One-based PC box. Omit for the party.
---@return EidosPokemon? mon
---@return integer|'empty'|'unavailable'|'cancelled'|'stale' slotOrReason One-based slot on success.
function Quest.choosePokemon(prompt, label, box) end

---Scene only. Requires shop-kit. Native mart for up to 40 single-unit offers priced 1..99999. Other offers use the field menu.
---@param prompt string
---@param offers {item:integer, label:string, price:integer, count?:integer}[] Total price 0..9999999. Count defaults to 1.
---@return integer? index First offer with increased quantity, in stock order.
---@return 'cancelled'|'funds'|'payment'|'inventory'|'unavailable'|nil reason
function Quest.shop(prompt, offers) end
---Wait for the native entry screen. Raises on rejection. No save mutation.
---@param title string Nonempty UTF-8 title. The screen uses the first 63 units.
---@param limit? integer 1..10 game characters, default 10.
---@param kind? 0|1|2 Name (default), alphanumeric code or link.
---@return string? text UTF-8, nil on cancellation or empty input.
function Quest.textInput(title, limit, kind) end
---@return integer slot Starter case choice, 1..3.
function Quest.starter() end

---Scene only. Wait for the native shop to close and field control to return.
---@param mode? 'buy'|'sell' Default buy.
---@return boolean opened False on rejection.
function Quest.openShop(mode) end

---Scene only. Open native Pokémon storage and wait for field control. Reacquire party and box references afterwards.
---@return boolean opened False on rejection.
function Quest.openPC() end
---@param sprite integer|'pokedex'|{species:integer}|EidosRewardPixels
---@param title string 1..63 UTF-8 bytes.
---@param caption? string Up to 63 UTF-8 bytes.
---@param jingle? integer 1300..1330 or 0. Wait for animation and sound.
function Quest.reward(sprite, title, caption, jingle) end

---@alias EidosQuestPhase 'ACTIVE'|'REWARDED'
---@alias EidosQuestStatus 'LOCKED'|'AVAILABLE'|'ACTIVE'|'COMPLETED'|'REWARDED'
---@alias EidosObjectiveKind 'scene'|'chooseStarter'|'talkTo'|'visitMap'|'obtainItem'|'deliverItem'|'battleTrainer'|'defeatTrainer'|'catchPokemon'|'catchSpecies'|'obtainBadge'

---@class EidosQuestGift
---@field item integer One item, granted only if missing.
---@field title? string Enables the reward animation.
---@field caption? string
---@field jingle? integer 1300..1330 or 0.

---@class EidosQuestReward
---@field kind 'pokedex'|'item'
---@field item? integer Required for item rewards.
---@field count? integer Positive item quantity, default 1.
---@field national? boolean Enable the National Dex.
---@field title? string Enables the reward animation.
---@field caption? string
---@field jingle? integer 1300..1330 or 0.

---@class EidosQuestStart
---@field zone? integer Map entry unless step is specified. Exclusive with npc.
---@field from? integer Require this previous zone.
---@field step? fun(event:EidosPlayerStep):boolean Non-yielding tile filter.
---@field npc? EidosQuestNPC Start on A.
---@field scene? fun():any Return false to abort or a result for write.
---@field give? EidosQuestGift
---@field full? string[] Failed gift.
---@field dialogue? string[] Before gift animation.
---@field after? string[] After gift animation.
---@field onStarted? fun() Scene after committing progress.

---@class EidosObjective
---@field id string Stable within this quest.
---@field kind EidosObjectiveKind
---@field text string Journal label.
---@field count? integer Positive target, default 1.
---@field item? integer For obtainItem and deliverItem.
---@field npc? EidosQuestNPC Required for talkTo.
---@field zone? integer Required for visitMap.
---@field trainer? integer For trainer battles.
---@field species? integer Required for catchPokemon.
---@field badge? integer Required for obtainBadge (0..7). A badge absent at activation is also checked on the idle field.
---@field dialogue? string[] For talkTo.

---@class EidosQuestDefinition
---@field id string Stable save key, letters, digits, underscores and hyphens.
---@field title string
---@field description? string Journal summary.
---@field requires? string[] All listed quests must be rewarded.
---@field start EidosQuestStart
---@field objectives EidosObjective[] Nonempty. All objectives are required.
---@field turnIn? EidosQuestNPC Required for deliveries and rewards.
---@field remindWhen? fun():boolean Allow a reminder while locked.
---@field missing? string[] Opt into restoring a missing start gift at turn-in. Shown if the bag is full.
---@field incomplete? string[] Reminder at the turn-in NPC.
---@field beforeTurnIn? fun() Scene before handover.
---@field complete? string[] Before granting the reward.
---@field reward? EidosQuestReward
---@field failure? string[] Grant or consumption failed.
---@field onGranted? fun() Scene after commit, before granted dialogue.
---@field granted? string[] After commit, before animation.
---@field after? string[] After animation.
---@field read? fun():EidosQuestPhase? Legacy phase accessor, non-yielding.
---@field write? fun(phase:EidosQuestPhase,result:any) Legacy phase setter, non-yielding.

---@class EidosJournalObjective
---@field id string
---@field text string
---@field kind EidosObjectiveKind
---@field current integer
---@field total integer
---@field zone? integer
---@field npc? integer
---@field item? integer
---@field trainer? integer
---@field species? integer
---@field badge? integer

---@class EidosJournalEntry
---@field id string
---@field title string
---@field description? string
---@field status EidosQuestStatus
---@field objectives EidosJournalObjective[]
---@field startZone integer
---@field startNpc? integer
---@field turnInZone? integer
---@field turnInNpc? integer
---@field reward? EidosQuestReward

---@param definition EidosQuestDefinition Declare at load time before register().
function Quest.define(definition) end
---Validate dependencies, initialize persistence and bind triggers once at load time.
---Publishes unlocked quests on the quests topic at menu.open (256 KiB per mod).
---@param withSpeaker? fun(npc:EidosQuestNPC, talk:function) Wrap direct quest dialogue, leaving existing talk callbacks intact.
function Quest.register(withSpeaker) end
---@param id string
---@return EidosQuestStatus status
function Quest.status(id) end
---@param id string
---@return fun():boolean predicate True after the reward is committed.
function Quest.completed(id) end
---@param id string
---@return fun():boolean predicate True until the reward is committed.
function Quest.notCompleted(id) end
---@param id? string Only include this quest. Unknown IDs raise an error.
---@return EidosJournalEntry[] entries Detached snapshots in declaration order, excluding locked quests.
function Quest.journal(id) end

---Internal scheduler hooks. Public scene users only need ScenarioScene.
---@class ScenarioScheduler : ScenarioScene
---@field reportQuest? fun(): string?, string?
---@field inspector? CampaignInspector
---@field services ScenarioServices
---@field current fun():table?
---@field running fun():table
---@field blocked fun():boolean
---@field hold fun(dir?:integer, spin?:boolean)
---@field releaseActor fun(owner?:table)
---@field entered? integer
---@field hidden? fun(e:table):boolean
---@field interact? fun(e:table):boolean
---@field enter? fun(zone:integer, prev:integer?, reason:string)
---@field idle? fun(zone:integer)
---@field poll? fun()
