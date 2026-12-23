# Correspondence between Lua and the native API v7

The measures after extension concern [engine overhaul `100310677`](README.md#engine-revision). The documentation can be consulted independently of the deployment of these extensions.

[Executive summary](README.md) · [Loading and Backup](runtime.md) · [Maps](maps.md)

This statement covers the two public tables of API v7, events and functions listed in the interface test SDK. Not all of the internal functions of the engine are part of these tables.

## Functions identified at loading

The [control](verify.py) instills the SDK, without calling operations that require active terrain. The overall function `tp` is also present. The methods provided by returned objects, such as Pokémon and controlled actors, are consulted in the [LuaLS types](../../eidos/sdk/lua/types).

| Item | Number | Functions |
| --- | ---: | --- |
| `Mod.Game` | 93 | `AddPartyMember`, `AreaOf`, `Ask`, `BadgeCount`, `BadgeHas`, `BadgeSet`, `BattleStyle`, `BattleTrainer`, `BattleWeather`, `BattleWild`, `BoxCount`, `ChangeMusic`, `Choose`, `ControlNPC`, `DepositDaycare`, `DespawnNPC`, `DexCaught`, `EventPlayer`, `FieldMusic`, `FieldReady`, `Flag`, `FlagSet`, `FocusCamera`, `FollowPlayer`, `GetBattler`, `GetBox`, `GetBoxMember`, `GetCameraTarget`, `GetDaycare`, `GetInventory`, `GetItem`, `GetMove`, `GetNPC`, `GetParty`, `GetPartyMember`, `GetPlayer`, `GetPlayerFacing`, `GetSpecies`, `GivePokedex`, `GivePokemon`, `HealParty`, `HoldDirections`, `ItemAdd`, `ItemCount`, `ItemValue`, `ListNPCs`, `MonFromBox`, `Money`, `MoneySet`, `MoveValue`, `MusicBusy`, `NationalDex`, `NationalDexSet`, `OnZoneEnter`, `OpenPC`, `OpenShop`, `OpenStarterCase`, `PartyCount`, `PlaySeconds`, `PlaySound`, `RandNext`, `RandSeed`, `RestoreNPC`, `RunScript`, `SetPokedexRegions`, `SetTileBlocked`, `SetTileCollision`, `ShowMessage`, `ShowReward`, `SpawnNPC`, `SpeciesBase`, `SpeciesLearns`, `SpeciesShiny`, `SpeciesValue`, `StartGameClear`, `StartTrainerDuel`, `StartWildBattle`, `TakeChoice`, `TakeStarterChoice`, `TextInput`, `TextLanguage`, `TicksMs`, `TimeUtc`, `TimerMs`, `TimerStart`, `TimerStop`, `TypeEffect`, `Warp`, `Whiteout`, `WithdrawDaycare`, `WorkGet`, `WorkSet`, `Zone` |
| `Q.map(zone)` | 4 | `npc`, `onEnter`, `onInteract`, `onStep` |
| `Mod` | 8 | `DeferReload`, `GetString`, `On`, `OnFrame`, `OnLoad`, `OnScript`, `OnUnload`, `Quest` |
| `Mod.Game.Move` | 8 | `down`, `left`, `loop`, `right`, `run`, `sequence`, `up`, `wait` |
| `map:npc(id)` | 8 | `battle`, `face`, `onTalk`, `position`, `say`, `sightDistance`, `visibleWhen`, `walkTo` |
| `Q.player` | 7 | `handOverItem`, `hasItem`, `heal`, `position`, `receiveItem`, `receivePokedex`, `walkTo` |
| `require("mods.scenario-kit.quest")` | 23 | `active`, `ask`, `cancel`, `choose`, `choosePokemon`, `completed`, `define`, `journal`, `map`, `notCompleted`, `onReady`, `openPC`, `openShop`, `register`, `reward`, `run`, `say`, `shop`, `starter`, `state`, `status`, `textInput`, `wildBattle` |
| `Mod.Storage` | 3 | `InStep`, `Load`, `Store` |
| `Mod.UI` | 1 | `CreateFrame` |

## Reading Tables

- **Direct** — call from Mod.Game in [Bridge generated](../../eidos/sdk/lua/services.inc).
- **Adapted** — call via [Lua objects](../../eidos/sdk/lua/objects.lua), [accesses C](../../eidos/sdk/lua/access.h) or [the shipper](../../eidos/sdk/mod_loader.c). Types and restrictions may differ.
- **Neighbor** — related primitive which does not give access to the complete native contract.
- **Without connection** — no direct call or adaptation identified in the inspected tables. This does not automatically justify an extension for Kanto.

Ungenerated methods are to be examined separately. For example, the removal of an object from the Bag passes through `LUA_ITEM_REMOVE`. [generator](../../eidos/tools/apigen.py) explicitly selects compatible services. The presence of a C symbol does not guarantee its availability in a given context.

## State

[49 entries](../../eidos/sdk/api/v7/state.json) · 32 direct calls, 15 adapted and 2 unlinked.

| Native interface | Access | Lua port of entry |
| --- | --- | --- |
| `party_count` | Direct | `PartyCount` |
| `party_ref` | Adapted | `GetPartyMember · reference` |
| `party_get` | Adapted | `GetPartyMember · read` |
| `party_set` | Adapted | `GetPartyMember · filtered write` |
| `box_count` | Direct | `BoxCount` |
| `box_ref` | Adapted | `GetBoxMember · reference` |
| `box_get` | Adapted | `GetBoxMember · read` |
| `box_set` | Adapted | `GetBoxMember · filtered write` |
| `battle_ref` | Adapted | `GetBattler · reference` |
| `battle_get` | Adapted | `GetBattler · read` |
| `battle_set` | Adapted | `GetBattler · filtered write` |
| `species_value` | Direct | `SpeciesValue` |
| `species_shiny` | Direct | `SpeciesShiny` |
| `dex_caught` | Direct | `DexCaught` |
| `badge_count` | Direct | `BadgeCount` |
| `badge_has` | Direct | `BadgeHas` |
| `money` | Direct | `Money` |
| `money_set` | Direct | `MoneySet` |
| `flag` | Direct | `Flag` |
| `flag_set` | Direct | `FlagSet` |
| `zone` | Direct | `Zone` |
| `player_pos` | Adapted | `GetPlayer().position` |
| `battle_style` | Direct | `BattleStyle` |
| `mon_to_box` | Adapted | `mon:ToBox()` |
| `mon_take_item` | Adapted | `mon:TakeItem()` |
| `mon_release` | Adapted | `mon:Release()` |
| `item_count` | Direct | `ItemCount` |
| `item_add` | Direct | `ItemAdd` |
| `area_of` | Direct | `AreaOf` |
| `battle_wild` | Direct | `BattleWild` |
| `play_seconds` | Direct | `PlaySeconds` |
| `item_value` | Direct | `ItemValue` |
| `move_value` | Direct | `MoveValue` |
| `mon_to_box_n` | Adapted | `mon:ToBox(box)` |
| `mon_from_box` | Direct | `MonFromBox` |
| `mon_recalc` | Adapted | `mon:Recalculate()` |
| `species_base` | Direct | `SpeciesBase` |
| `battle_trainer` | Direct | `BattleTrainer` |
| `type_effect` | Direct | `TypeEffect` |
| `battle_weather` | Direct | `BattleWeather` |
| `species_learns` | Direct | `SpeciesLearns` |
| `whiteout` | Direct | `Whiteout` |
| `work_get` | Direct | `WorkGet` |
| `work_set` | Direct | `WorkSet` |
| `badge_set` | Direct | `BadgeSet` |
| `game_code` | No liaison | — |
| `national_dex` | Direct | `NationalDex` |
| `national_dex_set` | Direct | `NationalDexSet` |
| `mystery_card_add` | No liaison | — |

## Services

[83 entries](../../eidos/sdk/api/v7/services.json) · 10 direct calls, 7 adapted, 11 adjacent functions and 55 without connection.

| Native interface | Access | Lua port of entry |
| --- | --- | --- |
| `message` · `bw_mod_message_show` | Adapted | `ShowMessage` |
| `confirm` · `bw_mod_message_confirm` | Neighbour | `Ask, asynchrone` |
| `session_host` · `bw_mod_net_session_host` | No liaison | — |
| `session_join` · `bw_mod_net_session_join` | No liaison | — |
| `session_leave` · `bw_mod_net_session_leave` | No liaison | — |
| `session_send` · `bw_mod_net_session_send` | No liaison | — |
| `on_session` · `bw_mod_net_on_session` | No liaison | — |
| `avatar_create` · `bw_mod_avatar_create` | Neighbour | `SpawnNPC` |
| `avatar_move` · `bw_mod_avatar_move` | Neighbour | `actor:Play` |
| `avatar_delete` · `bw_mod_avatar_delete` | Neighbour | `actor:Stop, see lifecycle` |
| `mon_export` · `bw_mod_mon_export` | No liaison | — |
| `mon_import` · `bw_mod_mon_import` | No liaison | — |
| `panel_set` · `bw_mod_panel_set` | Neighbour | `Mod.UI, selon compilation` |
| `panel_clear` · `bw_mod_panel_clear` | Neighbour | `Mod.UI, selon compilation` |
| `timer_start` · `bw_mod_timer_start` | Direct | `TimerStart` |
| `timer_stop` · `bw_mod_timer_stop` | Direct | `TimerStop` |
| `timer_ms` · `bw_mod_timer_ms` | Direct | `TimerMs` |
| `split` · `bw_mod_timer_split` | No liaison | — |
| `run_restart` · `bw_mod_restart` | No liaison | — |
| `rand_seed` · `bw_mod_rand_seed` | Direct | `RandSeed` |
| `rand_next` · `bw_mod_rand_next` | Direct | `RandNext` |
| `on_command` · `bw_mod_net_on_command` | No liaison | — |
| `publish` · `bw_mod_net_publish` | No liaison | — |
| `input_press` · `bw_mod_input_press` | Neighbour | `HoldDirections, croix seulement` |
| `on_frame` · `bw_mod_frame_on_frame` | Neighbour | `Mod.OnFrame` |
| `save_send` · `bw_mod_handoff_send` | No liaison | — |
| `on_save_received` · `bw_mod_handoff_on_save` | No liaison | — |
| `setting_get` · `bw_mod_menu_setting_get` | Neighbour | `Mod.Settings` |
| `state_load` · `bw_mod_savedata_load` | Adapted | `Mod.Storage.Load` |
| `state_store` · `bw_mod_savedata_store` | Adapted | `Mod.Storage.Store` |
| `state_clear` · `bw_mod_savedata_clear` | No liaison | — |
| `state_info` · `bw_mod_savedata_info` | No liaison | — |
| `state_dir` · `bw_mod_savedata_dir` | No liaison | — |
| `state_in_step` · `bw_mod_savedata_in_step` | Adapted | `Mod.Storage.InStep()` |
| `table_get` · `bw_mod_table_get_calling` | No liaison | — |
| `event_player` · `bw_mod_event_player` | Direct | `EventPlayer` |
| `shared_get` · `bw_mp_shared_get_calling` | No liaison | — |
| `shared_set` · `bw_mp_shared_set_calling` | No liaison | — |
| `shared_add` · `bw_mp_shared_add_calling` | No liaison | — |
| `shared_cas` · `bw_mp_shared_cas_calling` | No liaison | — |
| `vfs_member_set` · `bw_mod_vfs_member_set` | No liaison | — |
| `vfs_member_clear` · `bw_mod_vfs_member_clear` | No liaison | — |
| `vfs_member_get` · `bw_mod_vfs_member_get` | No liaison | — |
| `text_get` · `bw_mod_text_get` | No liaison | — |
| `text_set` · `bw_mod_text_set` | No liaison | — |
| `text_language` · `bw_mod_text_language` | Direct | `TextLanguage` |
| `script_run` · `bw_mod_v6_script_run` | Direct | `RunScript` |
| `type_chart_set` · `bw_mod_v6_type_chart_set` | No liaison | — |
| `type_chart_get` · `bw_mod_v6_type_chart_get` | No liaison | — |
| `text_input` · `bw_mod_v6_text_input` | Adapted | `TextInput` and `Q.textInput` |
| `mod_file_write` · `bw_mod_file_write` | No liaison | — |
| `mod_file_read` · `bw_mod_file_read` | No liaison | — |
| `mod_file_list` · `bw_mod_file_list` | No liaison | — |
| `mod_file_delete` · `bw_mod_file_delete` | No liaison | — |
| `world_create` · `bw_mod_world_create` | No liaison | — |
| `world_owner` · `bw_mod_world_owner` | No liaison | — |
| `world_join` · `bw_mod_world_join` | No liaison | — |
| `world_checks` · `bw_mod_world_checks` | No liaison | — |
| `world_leave` · `bw_mod_world_leave` | No liaison | — |
| `world_read` · `bw_mod_world_read` | No liaison | — |
| `ap_link` · `bw_mod_ap_link` | No liaison | — |
| `ap_send` · `bw_mod_ap_send` | No liaison | — |
| `ap_read` · `bw_mod_ap_read` | No liaison | — |
| `peer_position` · `bw_mod_world_peer_position` | No liaison | — |
| `townmap_marker_set` · `bw_mod_townmap_marker_set` | No liaison | — |
| `townmap_marker_clear` · `bw_mod_townmap_marker_clear` | No liaison | — |
| `mode_get` · `bw_mod_menu_mode_get` | No liaison | — |
| `setting_text` · `bw_mod_menu_setting_text` | No liaison | — |
| `player_name` · `bw_mod_v6_player_name` | Adapted | `GetPlayer().name` |
| `mode_code` · `bw_mod_menu_mode_code` | No liaison | — |
| `tracker_set` · `bw_mod_tracker_set` | No liaison | — |
| `web_request` · `bw_mod_web_request` | No liaison | — |
| `web_read` · `bw_mod_web_read` | No liaison | — |
| `time_utc` · `bw_mod_v7_time_utc` | Direct | `TimeUtc` |
| `ticks_ms` · `bw_mod_v7_ticks_ms` | Direct | `TicksMs` |
| `game_hash` · `bw_mod_v7_game_hash` | No liaison | — |
| `popup` · `bw_mod_popup` | Neighbour | `ShowReward, custom display` |
| `setting_show` · `bw_mod_menu_setting_show` | No liaison | — |
| `setting_set_text` · `bw_mod_menu_setting_set_text` | No liaison | — |
| `hardcore_allowed` · `bw_mod_v7_hardcore_allowed` | No liaison | — |
| `string_get` · `bw_mod_strings_service_get` | Neighbour | `Mod.GetString` |
| `string_language` · `bw_mod_strings_service_language` | No liaison | — |
| `confirm_ask` · `bw_mod_message_confirm_ask` | Adapted | `Ask` |

## Events

The [83 names v7](../../eidos/sdk/api/v7/events.json) are accepted by `Mod.On` and declared in [game.lua](../../eidos/sdk/lua/types/game.lua). The contract allows a refusal for 29 events and exposes at least one editable field for 32. These sets overlap. The precise behavior depends on the native site. A refusal does not always mean a cancellation of the entire scene.

A subscription does not prove the issue or the success of the action. For example, `egg.species` is declared without connection in the catalogue. The case of `badge.get` has been reproduced [in play](runtime.md#reentry-and-badges). The rights below come from the contract generated.

### Battle

| Event | Refusal | Editable fields |
| --- | --- | --- |
| `battle.start` | No | `format`, `level_adjust` |
| `battle.action` | yes | — |
| `battle.item` | yes | — |
| `battle.switch` | No | — |
| `battle.escape` | yes | — |
| `battle.move` | No | — |
| `battle.damage` | No | `amount` |
| `battle.faint` | No | — |
| `catch.attempt` | yes | `rate` |
| `catch.result` | No | — |
| `battle.end` | No | — |
| `whiteout` | No | — |
| `battle.trainer_mon` | yes | `level`, `species`, `item`, `move1`, `move2`, `move3`, `move4`, `ability`, `form` |
| `battle.exp` | yes | `scale`, `share` |
| `battle.ai` | No | `switch_to`, `move`, `target_pos`, `item` |
| `battle.ai_replace` | No | `order` |
| `battle.ability` | No | — |
| `battle.stat` | No | — |
| `battle.held_item` | No | — |
| `battle.status` | No | — |
| `battle.turn` | No | — |

### Encounters

| Event | Refusal | Editable fields |
| --- | --- | --- |
| `encounter.wild` | yes | `species`, `level`, `shiny`, `reroll`, `level2`, `species2` |
| `encounter.static` | No | `species`, `level` |
| `encounter.trainer` | No | — |

### items, money and hearing

| Event | Refusal | Editable fields |
| --- | --- | --- |
| `item.add` | No | `count` |
| `item.use` | yes | — |
| `shop.buy` | yes | `price` |
| `money.change` | No | `delta` |
| `heal` | yes | `mask` |
| `heal.hp` | yes | `amount` |
| `mon.revive` | yes | `hp` |

### pokemon

| Event | Refusal | Editable fields |
| --- | --- | --- |
| `mon.create` | No | `species`, `level`, `shiny`, `nature` |
| `mon.receive` | No | — |
| `mon.nickname` | No | `force` |
| `mon.evolve` | yes | `to` |
| `mon.exp` | No | `amount` |
| `mon.levelup` | No | — |
| `move.learn` | yes | — |
| `mon.release` | yes | — |
| `box.deposit` | yes | — |
| `box.withdraw` | yes | — |
| `party.swap` | yes | — |
| `mon.helditem` | No | — |
| `egg.hatch` | No | — |
| `trade.ingame` | yes | — |
| `mon.cure` | yes | — |
| `mon.pp` | yes | `amount` |
| `mon.form` | yes | `to` |

### Progress

| Event | Refusal | Editable fields |
| --- | --- | --- |
| `badge.get` | No | — |
| `flag.set` | No | — |
| `dex.register` | No | — |
| `script.done` | No | — |
| `move.forget` | No | `allowed` |
| `mon.shiny` | No | `threshold` |
| `item.usable` | No | `usable` |
| `season.change` | No | `season` |
| `encounter.slot` | No | `slot` |
| `battle.type_effect` | No | `effect` |
| `starter.choices` | No | `species` |
| `egg.species` | No | `species`, `rules` |
| `text_input.done` | No | — |
| `world` | No | — |
| `ap` | No | — |
| `move.known` | No | `known` |
| `web` | No | — |
| `setting.button` | No | — |
| `confirm.done` | No | — |
| `trade.link` | yes | — |
| `battle.link` | yes | — |

### session

| Event | Refusal | Editable fields |
| --- | --- | --- |
| `game.new` | No | — |
| `save.begin` | No | — |
| `save.done` | No | — |
| `save.load` | No | — |
| `game.cleared` | No | — |

### world

| Event | Refusal | Editable fields |
| --- | --- | --- |
| `route.change` | No | — |
| `map.warp` | No | `dest_zone`, `dest_x`, `dest_z` |
| `player.step` | No | — |
| `trainer.spotted` | yes | — |
| `npc.talk` | yes | — |
| `menu.open` | yes | — |
| `menu.build` | No | `entries` |
| `field.move` | yes | — |
| `pc.open` | yes | — |
