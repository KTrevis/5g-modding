# Combats, Pokémon and Progress

**Decision.** First test the duels on existing Gen V lines. The six required team sizes have candidates. The least covered points are the triggering of fixed encounters, the donation of a Pokémon with registration at the Pokédex, exchanges, Safari and the end sequence. Do not confuse the event that announces an action with the command that launches it.

## Perimeter and method

- The 223 names from `data/maps/objects` pokered to [revision of the course](../walkthrough.md) have a [Local file](../maps/README.md). The inventory records 145 maps with at least one need of this domain. The categories overlap, without assuming that all interactions are mandatory or accessible.
- For each sheet, record teams `OPP_*` and the services of the corresponding script, including `CeruleanCity_2.asm`. Complete with special scenes and shared calls, including casino prizes, Bill's PC, assistants and the League.
- For random encounters, align the 248 positions of the Gen I `data/maps/map_header_pointers.asm` and `data/wild/grass_water.asm` tables. Ignore the zero rates. Count separately the `data/wild/super_rod.asm` locations. This last table does not describe all the tiles where the other canes work.
- The evidence on the Lua side is based on [types](../../eidos/sdk/lua/types/game.lua), [events and fields really related](../../eidos/sdk/lua/generated.inc), [services](../../eidos/sdk/lua/services.inc), [Lua objects](../../eidos/sdk/lua/objects.lua) and C calls. The native functions cited are tracks to be tested. Their presence in Aletheia does not prove their availability in each compilation or their direct call from Lua.
- Counting and source control are static. Previous tests in play are described in [initial audit](eidos.md). The tests proposed below remain to be performed unless explicitly stated.

## 1. Traineres and defeats

**74 maps, 356 compositions, of which 293 are multi-member.** The variants of [rival](../rival.md) count separately. The two fights on Route 22 share a map.

| Size | Compositions in the sheets | Gen V lines candidates in local extraction |
| --- | ---: | ---: |
| 1 | 63 | 224 |
| 2 | 138 | 181 |
| 3 | 85 | 102 |
| 4 | 41 | 40 |
| 5 | 22 | 5 |
| 6 | 7 | 22 |

The local archive `a/0/9/2` contains 616 entries. The [bw_lua_trainer_duel](../../eidos/sdk/mod_state.c) filter retains 574 entries by reading metadata. It requires a positive ID, a 20 byte line, a third byte zero and a fourth between 1 and 6. The table contains reusable candidates. It does not validate the winnings or data of the associated team.

| Need | Evidence and scope | Decision and test |
| --- | --- | --- |
| Identification and challenge | [build_trainer_spotted](../../eidos/sdk/mod_event_field.c) provides distance and ID, with possible refusal. `encounter.trainer` describes the read-only format. | Test a native target and an actor created in Lua separately. Check for detection on axes, obstacle, refusal after victory and revenge after defeat. |
| Opposite team | [fire_trainer_mons](../../eidos/sdk/mod_event_battle.c) Go through the first opposing team. `battle.trainer_mon` modifies species, form, level, object, talent and four abilities. **0**. A refusal may withdraw the member if `POKEPARTY_RemoveMember` is available and there is at least one other member left. The next one will take up the index. | No addition of members via this hook. First choose a line of the right size. Test 1, 2 and 6 members, then reduce from 6 to 2. Control PV, statistics, PP and inherited objects. Separately check the gain and AI. |
| Identity of a fight | [npc:battle and Q.register](../../mods/scenario-kit/quest.lua) bring the result closer to `trainer_id[1]`. `battleTrainer` accept both exits, `defeatTrainer` wait `OUTCOME_WIN`. | Two active goals that share a model ID are likely to advance on the same duel. Test two distinct NPCs with the same ID. Keep a scene identity and a persistent victory by NPC. |
| Defeat | [run_duel](../../eidos/sdk/mod_state.c) Use option 1 to avoid automatic return to the Centre. [state_whiteout](../../eidos/sdk/mod_state.c) Exhibit `Whiteout()` deferred. `HealParty()` intervenes on the free ground. | The [First duel](../../mods/kanto/blue.lua) test the ordinary case where the defeat must stop the scene, collect the money once and bring back to the last Centre. Also check the destination in a custom area. |
| Outcome and reward | [build_batter_end](../../eidos/sdk/mod_event_battle.c) provides exit, opponents, towers and wild type. `BattleTrainer(n)` and `BattleWild()` question a fight in progress. | Do not mark a reward at the launch. Check back to the field, defeat, full bag victory and subsequent recovery without further fight. |

**Immediate priority.** Solve [loss of starter](../rival.md#gen-v-backup-risk) before evaluating the eight duels. A native team-building extension becomes relevant if the tests show that inherited parameters or identifiers prevent distinguishing opponents.

## 2. Meetings and Safari

| Need | Observed coverage | Verification or extension |
| --- | --- | --- |
| Random meetings | 55 maps with active terrestrial table, 3 with active aquatic table and 33 with Super Rod group. [encounter.slot and encounter.wild](../../eidos/sdk/lua/generated.inc) the existing drawings. A single plan explicitly declares `grass_encounters` in the plans file, the [Route 1](../../maps/plans/route-1.json). | Distinguish an absent table from a draw to be modified. Check season, soil type, water, fishing and interruption of encounters during a scene. The absence of JSON property does not prove the absence of inherited native data. |
| Fixed meetings | 7 maps concerned, of which [Central](../maps/PowerPlant.md), Routes 12 and 16, the other three legendary places and the [spectrum](../maps/PokemonTower6F.md). [apply_encounter_static](../../eidos/sdk/mod_event_field.c) written species and level on a Pokémon already prepared **without reconstructing data or recalculating statistics**. | No generic wild launcher found in Lua. Try an identified Gen V script. Otherwise review [FIELD_ENCOUNT_SetupWildBattle](../../aletheia/src/game/ov021/field_encount.c) and [EVENT_BATTLE_CreateScriptedBattle](../../aletheia/src/game/ov010/event_battle.c). Verify that the statistics and capabilities correspond to the level requested. |
| Captures and special cases | [watch.attempt](../../eidos/sdk/mod_event_battle.c) may refuse the Ball or change the rate. `catch.result` and `battle.end` describe the result. [Tower](../lavender.md) and the [demonstration of Viridian City](../maps/ViridianCity.md) have additional rules. | Test capture, leak, K.O., defeat, full team and saturated PC tiles. Check both Snorlax independently. Denying a Ball does not manage the appearance of the spectrum, action restrictions, or automatic demonstration. |
| Safari | [Portico](../maps/SafariZoneGate.md) and four active areas. Money and not are observable. No dedicated Safari service identified in the Lua SDK. | Test the payment, the forced steps and the persistence of the meter out of shelters. Prototype the mode without active team and the specific commands before asserting that the native combat allows it. Check last Ball, last step, voluntary exit and return after backup. |

## 3. Pokémon, donations and services

| Need | Lua and limits | Native support and criteria |
| --- | --- | --- |
| Team, care and PC | [GetPartyMember, GetBoxMember and GetBattler](../../eidos/sdk/lua/objects.lua) Use Lua indices from 1. Transfers and releases are delayed. The 16 maps with care include 12 Centre counters and four scripted care. | [State of Pokémon](../../eidos/sdk/mod_state.h) and [test commands](../../eidos/tools/commands/party.lua). Read the locations after transfer. Test the last valid member, the full PC, invalidated references and the difference between restored PV and complete care. |
| Starter, donations, sales, prices and fossils | `OpenStarterCase`, `starter.choices`, `TakeStarterChoice` then `AddPartyMember`. [bw_lua_party_add](../../eidos/sdk/mod_state.c) failed in combat or six members. He did not deposit anything to the PC and did not call the recording to the Pokédex. | Test it [Dojo](../maps/FightingDojo.md), [The fossil](../maps/CinnabarLabFossilRoom.md), purchase and prices. Check the species obtained, the owner, nickname, reward validation and retention of payment in case of failure. If necessary, expose a native donation that returns its destination and cause of failure. |
| Choice in the team and nickname | `mon.nickname` allows to act at the opening of the dialogue. Pokémon exposes `otId`. [GetPlayer](../../eidos/sdk/lua/types/objects.lua) does not declare the player ID to compare owners. No direct Lua call identified to open the team selector or rename. | [SCRCMD_POKEMON_FLD_SelectPartyMon](../../aletheia/src/game/ov021/scrcmd_pokemon_fld.c) and [SCRCMD_NicknameEventMain](../../aletheia/src/game/ov021/scrcmd_sub_proc_events.c). Test cancellation, Pokémon exchanged and validation of name at the [Specialist](../maps/NameRatersHouse.md). |
| NPC trade | [9 offers on 8 maps](../shared-interactions.md#exchanges-with-npcs). `trade.ingame` is not acceptable, prior to the transaction. [build_trade_ingame](../../eidos/sdk/mod_event_mon.c) systematically written **0** in `received_species`. | [SCRCMD_POKEMON_FLD_CheckTradeMon and StartTradeEvent](../../aletheia/src/game/ov021/scrcmd_pokemon_fld.c). Check the ID, the given member and the actual result via `mon.receive` and reread. Cover refusal, bad species, full team and two independent offers. Avoid destructive sequence release then add. |
| Pension | [Daycare](../maps/Daycare.md) requires deposit, progression, price and restitution. Experience and learning events do not trigger these operations. | [SCRCMD_PROC_CallDaycarePartyMenu, DepositDaycareMon, WithdrawDaycareMon and GetDaycareSlotPrice](../../aletheia/src/game/ov010/scrcmd_proc.c). Test the only pensioner, the last member, the insufficient price and the refund after backup. Check the deviations with the Pension Gen V and the egg production. |
| Link Services | Events `trade.link` and `battle.link` They are not enough to establish a connection. | Check [native transport](../../eidos/docs/link-play.md), prerequisites, cancellation and waiting period. Test the two optional services separately. |

## 4. Pokedex, badges and end

- **Pokédex.** [bw_lua_give_pokedex](../../eidos/sdk/mod_state.c) unlocks the menu and lists the current members. `SetPokedexRegions` selects the catalogue. `DexCaught(id)` returns 1, 0 or -1 in case of unavailability. Compare explicitly to 1, because Lua also considers 0 as true. Count the species obtained from Kanto for [three assistants](../shared-interactions.md#professors-assistants) and [diploma](../postgame.md). Test the thresholds 10, 30, 50 and 150, before and after loading. The catch-hunting targets count the events received during activation.
- **Species viewed and individual sheets.** `dex.register` observe the changes. [ZUKAN_SAVE_IsSeen and ZUKAN _SAVE_RegisterCaught](../../aletheia/src/game/arm9/zukan_save.c) exist in native. No direct Lua public equivalent identified to view historical views, record an individual donation or open a sheet on request. Test the [Fuchsia City indicators panels](../maps/FuchsiaCity.md), Bill's PC and Pokémon delivered after the release of the Pokédex.
- **Badges.** [bw_mod_v6_badge_set](../../eidos/sdk/mod_v6.c) accepts 0 to 7. Read `BadgeHas` after writing. The [Re-entry test](runtime.md) shows that the calling mod can miss its own event `badge.get`. [Q.register](../../mods/scenario-kit/quest.lua) relies on this event for `obtainBadge`. Test victory, delayed CT, absence of duplicates and the [controls](../victory-road.md) after restarting.
- **League.** The five battles, defeat in each room and zero distribution must be tested as a series. [build_game_cleared](../../eidos/sdk/mod_event_session.c) announces the beginning of the native end. It does not prove the successful backup or the launch of credits. [EVENT_GAMECLEAR_Create](../../aletheia/src/game/ov010/event_gameclear.c) and `EVENT_GAMECLEAR_InitHallOfFameParam` exist in C. Check the end script, its consequences Gen V, the return to Pallet Town, access to the cavern and a second victory.
- **Native reuse.** [RunScript](../../eidos/sdk/lua/services.inc) accepts a script ID and provides a ticket. [script_frame](../../eidos/sdk/mod_v6.c) waits for a free field. Correlate `script.done` to the ticket and reread the business result. This path requires a compatible Gen V script checked, not only the presence of a C function.

## Order of validation

1. **Before multiplying the fights** — save choice, coach identity, ordinary defeat, badge and rereading of the Pokédex.
2. **Before the first specialized scenes** — gift full team, selection and exchange, fixed encounter, refusal to capture and from the spectra.
3. **Before late zones** — Safari, Pension and League End. Test the end sequence on a disposable profile to control the effects of the ship. Process the Link separately.
