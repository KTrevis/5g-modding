# Correspondance entre Lua et l’API native v7

Les mesures après extension concernent la [révision moteur `100310677`](README.md#révision-moteur). La documentation peut être consultée indépendamment du déploiement de ces extensions.

[Synthèse](README.md) · [Chargement et sauvegarde](runtime.md) · [Cartes](cartes.md)

Ce relevé porte sur les deux tables publiques de l’API v7, les événements et les fonctions énumérables dans le SDK de test avec interface. Les fonctions internes du moteur ne font pas toutes partie de ces tables.

## Fonctions constatées au chargement

Le [contrôle](verifier.py) instancie le SDK, sans appeler les opérations qui exigent un terrain actif. La fonction globale `tp` est également présente. Les méthodes fournies par les objets retournés, comme les Pokémon et les acteurs contrôlés, se consultent dans les [types LuaLS](../../eidos/sdk/lua/types).

| Objet | Nombre | Fonctions |
| --- | ---: | --- |
| `Mod.Game` | 93 | `AddPartyMember`, `AreaOf`, `Ask`, `BadgeCount`, `BadgeHas`, `BadgeSet`, `BattleStyle`, `BattleTrainer`, `BattleWeather`, `BattleWild`, `BoxCount`, `ChangeMusic`, `Choose`, `ControlNPC`, `DepositDaycare`, `DespawnNPC`, `DexCaught`, `EventPlayer`, `FieldMusic`, `FieldReady`, `Flag`, `FlagSet`, `FocusCamera`, `FollowPlayer`, `GetBattler`, `GetBox`, `GetBoxMember`, `GetCameraTarget`, `GetDaycare`, `GetInventory`, `GetItem`, `GetMove`, `GetNPC`, `GetParty`, `GetPartyMember`, `GetPlayer`, `GetPlayerFacing`, `GetSpecies`, `GivePokedex`, `GivePokemon`, `HealParty`, `HoldDirections`, `ItemAdd`, `ItemCount`, `ItemValue`, `ListNPCs`, `MonFromBox`, `Money`, `MoneySet`, `MoveValue`, `MusicBusy`, `NationalDex`, `NationalDexSet`, `OnZoneEnter`, `OpenPC`, `OpenShop`, `OpenStarterCase`, `PartyCount`, `PlaySeconds`, `PlaySound`, `RandNext`, `RandSeed`, `RestoreNPC`, `RunScript`, `SetPokedexRegions`, `SetTileBlocked`, `SetTileCollision`, `ShowMessage`, `ShowReward`, `SpawnNPC`, `SpeciesBase`, `SpeciesLearns`, `SpeciesShiny`, `SpeciesValue`, `StartGameClear`, `StartTrainerDuel`, `StartWildBattle`, `TakeChoice`, `TakeStarterChoice`, `TextInput`, `TextLanguage`, `TicksMs`, `TimeUtc`, `TimerMs`, `TimerStart`, `TimerStop`, `TypeEffect`, `Warp`, `Whiteout`, `WithdrawDaycare`, `WorkGet`, `WorkSet`, `Zone` |
| `Q.map(zone)` | 4 | `npc`, `onEnter`, `onInteract`, `onStep` |
| `Mod` | 8 | `DeferReload`, `GetString`, `On`, `OnFrame`, `OnLoad`, `OnScript`, `OnUnload`, `Quest` |
| `Mod.Game.Move` | 8 | `down`, `left`, `loop`, `right`, `run`, `sequence`, `up`, `wait` |
| `map:npc(id)` | 8 | `battle`, `face`, `onTalk`, `position`, `say`, `sightDistance`, `visibleWhen`, `walkTo` |
| `Q.player` | 7 | `handOverItem`, `hasItem`, `heal`, `position`, `receiveItem`, `receivePokedex`, `walkTo` |
| `Mod.Quest()` | 23 | `active`, `ask`, `cancel`, `choose`, `choosePokemon`, `completed`, `define`, `journal`, `map`, `notCompleted`, `onReady`, `openPC`, `openShop`, `register`, `reward`, `run`, `say`, `shop`, `starter`, `state`, `status`, `textInput`, `wildBattle` |
| `Mod.Storage` | 3 | `InStep`, `Load`, `Store` |
| `Mod.UI` | 1 | `CreateFrame` |

## Lecture des tables

- **Direct** — appel de Mod.Game dans le [pont généré](../../eidos/sdk/lua/services.inc).
- **Adapté** — appel via [les objets Lua](../../eidos/sdk/lua/objects.lua), [les accès C](../../eidos/sdk/lua/access.h) ou [le chargeur](../../eidos/sdk/mod_loader.c). Les types et les restrictions peuvent différer.
- **Voisin** — primitive apparentée qui ne donne pas accès au contrat natif complet.
- **Sans liaison** — aucun appel direct ni adaptation identifié dans les tables inspectées. Cela ne justifie pas automatiquement une extension pour Kanto.

Les méthodes non générées sont à examiner séparément. Par exemple, la suppression d’un objet du sac passe par `LUA_ITEM_REMOVE`. Le [générateur](../../eidos/tools/apigen.py) choisit explicitement les services compatibles. La présence d’un symbole en C ne garantit pas sa disponibilité dans un contexte donné.

## État

[49 entrées](../../eidos/sdk/api/v7/state.json) · 32 appels directs, 15 adaptés et 2 sans liaison.

| Interface native | Accès | Point d’entrée Lua |
| --- | --- | --- |
| `party_count` | Direct | `PartyCount` |
| `party_ref` | Adapté | `GetPartyMember · référence` |
| `party_get` | Adapté | `GetPartyMember · lecture` |
| `party_set` | Adapté | `GetPartyMember · écriture filtrée` |
| `box_count` | Direct | `BoxCount` |
| `box_ref` | Adapté | `GetBoxMember · référence` |
| `box_get` | Adapté | `GetBoxMember · lecture` |
| `box_set` | Adapté | `GetBoxMember · écriture filtrée` |
| `battle_ref` | Adapté | `GetBattler · référence` |
| `battle_get` | Adapté | `GetBattler · lecture` |
| `battle_set` | Adapté | `GetBattler · écriture filtrée` |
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
| `player_pos` | Adapté | `GetPlayer().position` |
| `battle_style` | Direct | `BattleStyle` |
| `mon_to_box` | Adapté | `mon:ToBox()` |
| `mon_take_item` | Adapté | `mon:TakeItem()` |
| `mon_release` | Adapté | `mon:Release()` |
| `item_count` | Direct | `ItemCount` |
| `item_add` | Direct | `ItemAdd` |
| `area_of` | Direct | `AreaOf` |
| `battle_wild` | Direct | `BattleWild` |
| `play_seconds` | Direct | `PlaySeconds` |
| `item_value` | Direct | `ItemValue` |
| `move_value` | Direct | `MoveValue` |
| `mon_to_box_n` | Adapté | `mon:ToBox(box)` |
| `mon_from_box` | Direct | `MonFromBox` |
| `mon_recalc` | Adapté | `mon:Recalculate()` |
| `species_base` | Direct | `SpeciesBase` |
| `battle_trainer` | Direct | `BattleTrainer` |
| `type_effect` | Direct | `TypeEffect` |
| `battle_weather` | Direct | `BattleWeather` |
| `species_learns` | Direct | `SpeciesLearns` |
| `whiteout` | Direct | `Whiteout` |
| `work_get` | Direct | `WorkGet` |
| `work_set` | Direct | `WorkSet` |
| `badge_set` | Direct | `BadgeSet` |
| `game_code` | Sans liaison | — |
| `national_dex` | Direct | `NationalDex` |
| `national_dex_set` | Direct | `NationalDexSet` |
| `mystery_card_add` | Sans liaison | — |

## Services

[83 entrées](../../eidos/sdk/api/v7/services.json) · 10 appels directs, 7 adaptés, 11 fonctions voisines et 55 sans liaison.

| Interface native | Accès | Point d’entrée Lua |
| --- | --- | --- |
| `message` · `bw_mod_message_show` | Adapté | `ShowMessage` |
| `confirm` · `bw_mod_message_confirm` | Voisin | `Ask, asynchrone` |
| `session_host` · `bw_mod_net_session_host` | Sans liaison | — |
| `session_join` · `bw_mod_net_session_join` | Sans liaison | — |
| `session_leave` · `bw_mod_net_session_leave` | Sans liaison | — |
| `session_send` · `bw_mod_net_session_send` | Sans liaison | — |
| `on_session` · `bw_mod_net_on_session` | Sans liaison | — |
| `avatar_create` · `bw_mod_avatar_create` | Voisin | `SpawnNPC` |
| `avatar_move` · `bw_mod_avatar_move` | Voisin | `acteur:Play` |
| `avatar_delete` · `bw_mod_avatar_delete` | Voisin | `acteur:Stop, voir cycle de vie` |
| `mon_export` · `bw_mod_mon_export` | Sans liaison | — |
| `mon_import` · `bw_mod_mon_import` | Sans liaison | — |
| `panel_set` · `bw_mod_panel_set` | Voisin | `Mod.UI, selon compilation` |
| `panel_clear` · `bw_mod_panel_clear` | Voisin | `Mod.UI, selon compilation` |
| `timer_start` · `bw_mod_timer_start` | Direct | `TimerStart` |
| `timer_stop` · `bw_mod_timer_stop` | Direct | `TimerStop` |
| `timer_ms` · `bw_mod_timer_ms` | Direct | `TimerMs` |
| `split` · `bw_mod_timer_split` | Sans liaison | — |
| `run_restart` · `bw_mod_restart` | Sans liaison | — |
| `rand_seed` · `bw_mod_rand_seed` | Direct | `RandSeed` |
| `rand_next` · `bw_mod_rand_next` | Direct | `RandNext` |
| `on_command` · `bw_mod_net_on_command` | Sans liaison | — |
| `publish` · `bw_mod_net_publish` | Sans liaison | — |
| `input_press` · `bw_mod_input_press` | Voisin | `HoldDirections, croix seulement` |
| `on_frame` · `bw_mod_frame_on_frame` | Voisin | `Mod.OnFrame` |
| `save_send` · `bw_mod_handoff_send` | Sans liaison | — |
| `on_save_received` · `bw_mod_handoff_on_save` | Sans liaison | — |
| `setting_get` · `bw_mod_menu_setting_get` | Voisin | `Mod.Settings` |
| `state_load` · `bw_mod_savedata_load` | Adapté | `Mod.Storage.Load` |
| `state_store` · `bw_mod_savedata_store` | Adapté | `Mod.Storage.Store` |
| `state_clear` · `bw_mod_savedata_clear` | Sans liaison | — |
| `state_info` · `bw_mod_savedata_info` | Sans liaison | — |
| `state_dir` · `bw_mod_savedata_dir` | Sans liaison | — |
| `state_in_step` · `bw_mod_savedata_in_step` | Adapté | `Mod.Storage.InStep()` |
| `table_get` · `bw_mod_table_get_calling` | Sans liaison | — |
| `event_player` · `bw_mod_event_player` | Direct | `EventPlayer` |
| `shared_get` · `bw_mp_shared_get_calling` | Sans liaison | — |
| `shared_set` · `bw_mp_shared_set_calling` | Sans liaison | — |
| `shared_add` · `bw_mp_shared_add_calling` | Sans liaison | — |
| `shared_cas` · `bw_mp_shared_cas_calling` | Sans liaison | — |
| `vfs_member_set` · `bw_mod_vfs_member_set` | Sans liaison | — |
| `vfs_member_clear` · `bw_mod_vfs_member_clear` | Sans liaison | — |
| `vfs_member_get` · `bw_mod_vfs_member_get` | Sans liaison | — |
| `text_get` · `bw_mod_text_get` | Sans liaison | — |
| `text_set` · `bw_mod_text_set` | Sans liaison | — |
| `text_language` · `bw_mod_text_language` | Direct | `TextLanguage` |
| `script_run` · `bw_mod_v6_script_run` | Direct | `RunScript` |
| `type_chart_set` · `bw_mod_v6_type_chart_set` | Sans liaison | — |
| `type_chart_get` · `bw_mod_v6_type_chart_get` | Sans liaison | — |
| `text_input` · `bw_mod_v6_text_input` | Adapté | `TextInput` et `Q.textInput` |
| `mod_file_write` · `bw_mod_file_write` | Sans liaison | — |
| `mod_file_read` · `bw_mod_file_read` | Sans liaison | — |
| `mod_file_list` · `bw_mod_file_list` | Sans liaison | — |
| `mod_file_delete` · `bw_mod_file_delete` | Sans liaison | — |
| `world_create` · `bw_mod_world_create` | Sans liaison | — |
| `world_owner` · `bw_mod_world_owner` | Sans liaison | — |
| `world_join` · `bw_mod_world_join` | Sans liaison | — |
| `world_checks` · `bw_mod_world_checks` | Sans liaison | — |
| `world_leave` · `bw_mod_world_leave` | Sans liaison | — |
| `world_read` · `bw_mod_world_read` | Sans liaison | — |
| `ap_link` · `bw_mod_ap_link` | Sans liaison | — |
| `ap_send` · `bw_mod_ap_send` | Sans liaison | — |
| `ap_read` · `bw_mod_ap_read` | Sans liaison | — |
| `peer_position` · `bw_mod_world_peer_position` | Sans liaison | — |
| `townmap_marker_set` · `bw_mod_townmap_marker_set` | Sans liaison | — |
| `townmap_marker_clear` · `bw_mod_townmap_marker_clear` | Sans liaison | — |
| `mode_get` · `bw_mod_menu_mode_get` | Sans liaison | — |
| `setting_text` · `bw_mod_menu_setting_text` | Sans liaison | — |
| `player_name` · `bw_mod_v6_player_name` | Adapté | `GetPlayer().name` |
| `mode_code` · `bw_mod_menu_mode_code` | Sans liaison | — |
| `tracker_set` · `bw_mod_tracker_set` | Sans liaison | — |
| `web_request` · `bw_mod_web_request` | Sans liaison | — |
| `web_read` · `bw_mod_web_read` | Sans liaison | — |
| `time_utc` · `bw_mod_v7_time_utc` | Direct | `TimeUtc` |
| `ticks_ms` · `bw_mod_v7_ticks_ms` | Direct | `TicksMs` |
| `game_hash` · `bw_mod_v7_game_hash` | Sans liaison | — |
| `popup` · `bw_mod_popup` | Voisin | `ShowReward, présentation spécifique` |
| `setting_show` · `bw_mod_menu_setting_show` | Sans liaison | — |
| `setting_set_text` · `bw_mod_menu_setting_set_text` | Sans liaison | — |
| `hardcore_allowed` · `bw_mod_v7_hardcore_allowed` | Sans liaison | — |
| `string_get` · `bw_mod_strings_service_get` | Voisin | `Mod.GetString` |
| `string_language` · `bw_mod_strings_service_language` | Sans liaison | — |
| `confirm_ask` · `bw_mod_message_confirm_ask` | Adapté | `Ask` |

## Événements

Les [83 noms v7](../../eidos/sdk/api/v7/events.json) sont acceptés par `Mod.On` et déclarés dans [game.lua](../../eidos/sdk/lua/types/game.lua). Le contrat autorise un refus pour 29 événements et expose au moins un champ modifiable pour 32. Ces ensembles se recoupent. Le comportement précis dépend du site natif. Un refus ne signifie pas systématiquement une annulation de toute la scène.

Un abonnement ne prouve ni l’émission ni le succès de l’action. Par exemple, `egg.species` est déclaré sans branchement dans le catalogue. Le cas de `badge.get` a été reproduit [en jeu](runtime.md#réentrance-et-badges). Les droits ci-dessous viennent du contrat généré.

### battle

| Événement | Refus | Champs modifiables |
| --- | --- | --- |
| `battle.start` | non | `format`, `level_adjust` |
| `battle.action` | oui | — |
| `battle.item` | oui | — |
| `battle.switch` | non | — |
| `battle.escape` | oui | — |
| `battle.move` | non | — |
| `battle.damage` | non | `amount` |
| `battle.faint` | non | — |
| `catch.attempt` | oui | `rate` |
| `catch.result` | non | — |
| `battle.end` | non | — |
| `whiteout` | non | — |
| `battle.trainer_mon` | oui | `level`, `species`, `item`, `move1`, `move2`, `move3`, `move4`, `ability`, `form` |
| `battle.exp` | oui | `scale`, `share` |
| `battle.ai` | non | `switch_to`, `move`, `target_pos`, `item` |
| `battle.ai_replace` | non | `order` |
| `battle.ability` | non | — |
| `battle.stat` | non | — |
| `battle.held_item` | non | — |
| `battle.status` | non | — |
| `battle.turn` | non | — |

### encounters

| Événement | Refus | Champs modifiables |
| --- | --- | --- |
| `encounter.wild` | oui | `species`, `level`, `shiny`, `reroll`, `level2`, `species2` |
| `encounter.static` | non | `species`, `level` |
| `encounter.trainer` | non | — |

### items, money and healing

| Événement | Refus | Champs modifiables |
| --- | --- | --- |
| `item.add` | non | `count` |
| `item.use` | oui | — |
| `shop.buy` | oui | `price` |
| `money.change` | non | `delta` |
| `heal` | oui | `mask` |
| `heal.hp` | oui | `amount` |
| `mon.revive` | oui | `hp` |

### pokemon

| Événement | Refus | Champs modifiables |
| --- | --- | --- |
| `mon.create` | non | `species`, `level`, `shiny`, `nature` |
| `mon.receive` | non | — |
| `mon.nickname` | non | `force` |
| `mon.evolve` | oui | `to` |
| `mon.exp` | non | `amount` |
| `mon.levelup` | non | — |
| `move.learn` | oui | — |
| `mon.release` | oui | — |
| `box.deposit` | oui | — |
| `box.withdraw` | oui | — |
| `party.swap` | oui | — |
| `mon.helditem` | non | — |
| `egg.hatch` | non | — |
| `trade.ingame` | oui | — |
| `mon.cure` | oui | — |
| `mon.pp` | oui | `amount` |
| `mon.form` | oui | `to` |

### progress

| Événement | Refus | Champs modifiables |
| --- | --- | --- |
| `badge.get` | non | — |
| `flag.set` | non | — |
| `dex.register` | non | — |
| `script.done` | non | — |
| `move.forget` | non | `allowed` |
| `mon.shiny` | non | `threshold` |
| `item.usable` | non | `usable` |
| `season.change` | non | `season` |
| `encounter.slot` | non | `slot` |
| `battle.type_effect` | non | `effect` |
| `starter.choices` | non | `species` |
| `egg.species` | non | `species`, `rules` |
| `text_input.done` | non | — |
| `world` | non | — |
| `ap` | non | — |
| `move.known` | non | `known` |
| `web` | non | — |
| `setting.button` | non | — |
| `confirm.done` | non | — |
| `trade.link` | oui | — |
| `battle.link` | oui | — |

### session

| Événement | Refus | Champs modifiables |
| --- | --- | --- |
| `game.new` | non | — |
| `save.begin` | non | — |
| `save.done` | non | — |
| `save.load` | non | — |
| `game.cleared` | non | — |

### world

| Événement | Refus | Champs modifiables |
| --- | --- | --- |
| `route.change` | non | — |
| `map.warp` | non | `dest_zone`, `dest_x`, `dest_z` |
| `player.step` | non | — |
| `trainer.spotted` | oui | — |
| `npc.talk` | oui | — |
| `menu.open` | oui | — |
| `menu.build` | non | `entries` |
| `field.move` | oui | — |
| `pc.open` | oui | — |
