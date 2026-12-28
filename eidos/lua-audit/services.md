# Lua coverage of interactions and services

**Decision.** Simple dialogues, yes/no, gifts and simple payments are made up of Lua. Multi-option menus, inputting, opening native services, and staging still require targeted testing. Provide extensions if host game scripts are not enough.

## Perimeter and method

- The 223 card names come from `data/maps/objects/*.asm` of the local reference indicated in the increase. For each name, compare the form, its hidden interactions and `scripts/<name>.asm` without comments. Include `CeruleanCity_2.asm`, lists of `data/items/marts.asm` and shared interactions.
- To identify direct calls and some common routines such as `OaksAideScript`, `script_pokecenter_nurse` and `DoInGameTradeDialogue`. To add the specific services identified in the maps. The index indicates 221 maps concerned. No index of this field on DiglettsCave and SSAnneB1F.
- The numbers below count maps and overlap, unless otherwise stated. A symbol may belong to an unused branch. Indirect calls, common texts and inaccessible entries limit these counts. They do not measure the number of playable scenes or the success rate.
- For each need, distinguish [Lua surface generated](../../eidos/sdk/lua/generated.inc), [manual links](../../eidos/sdk/lua/bindings.c), [Lua objects](../../eidos/sdk/lua/objects.lua), SDK C services and virtual machine controls from the game. Only C command proves no Lua coverage.

### Common limit for native services

`Mod.Game.RunScript(id)` returns a ticket or a null value. [case 39](../../eidos/sdk/lua/services.inc) and [bw_mod_v6_script_run_for](../../eidos/sdk/mod_v6.c) put on hold a 16-bit ID for `SCRIPT_SYS_CallScriptEvent`. The event `script.done` allows to reconcile ticket and ID. This interface does not transmit any business arguments and does not guarantee any selection results. [Mod.OnScript](../../eidos/sdk/lua/types/eidos.lua) intercepts an order. It does not launch it.

Before concluding an extension, identify a host script accessible on the map, check its preconditions, result variables and its effects on the save. Test the end and cancellation. No identifier suitable for the services below has been validated in this audit.

## P0 — Dialogues and decisions that affect progress

| Need | Verdict and Evidence | Control to be carried out |
|---|---|---|
| English text, substitutions and yes/no | 204 maps have a text block or reference `text_far`, 59 local markers and 43 a direct or shared yes/no index. [Q.say and Q.ask](../../mods/scenario-kit/quest.lua) wait for the availability of the land or the answer `confirm.done` Associated with the ticket. [Mod.GetString](../../eidos/sdk/lua/runtime.c) bed one [catalogue](../../eidos/docs/mod-strings.md). The markers of the corpus require explicit substitution. | Keep English. Control the name of the empty player, the name of a rival, the numbers, the refusal, the loss of the scene to the change of zone and the resumption. Do not treat a lack of response as a voluntary refusal. |
| Length and effective distribution | [LUA_TEXT_CAP](../../eidos/sdk/lua/game.h) and [LUA_MESSAGE, LUA_ASK](../../eidos/sdk/lua/bindings.c) allow up to 512 bytes UTF-8 without internal NUL. [BW_MOD_MESSAGE_MAX_UNITS](../../eidos/sdk/mod_message.h) is 128 units and the line contains eight entries. [tail_push_ticket](../../eidos/sdk/mod_message.c) Truncated. `bw_mod_message_show` logs before insertion and ignores the failure of the line. [LUA_MESSAGE](../../eidos/sdk/lua/access.h) again return 0. | Check on screen 127, 128 and 129 units, accented characters and file eight and then nine messages. Cut by line after substitution, keep the question complete, let the engine manage the returns to the line. Explain the failure of insertion if a scene requires a guaranteed delivery. |
| Several choices | CeladonMartRoof, CeruleanBadgeHouse And three elevators are asking for lists. [apply_menu_build](../../eidos/sdk/mod_event_field.c) masks buttons from the existing menu. Generic graphics alone do not provide a modal selection. [SCRC®_MSGWIN_CmdInitMenu, CmdAddMenuItem and CmdStartMenu](../../aletheia/src/game/ov021/scrcmd_msgwin.c) exist in the VM. | Test a dynamic list, the current choice, the last choice and B. Identify the cancellation value before any expense. If there is no suitable script, display a list with ticket, index and cancellation. A suite of yes/no changes ergonomics. |
| Seizure and selection of team member | NameRatersHouse and exchanges require separate choices. [text_input.done](../../eidos/sdk/lua/types/game.lua) described ticket, size, cancellation and units. [mod_loader.c](../../eidos/sdk/mod_loader.c) branch service C on [bw_mod_v6_text_input_for](../../eidos/sdk/mod_v6.c). No Lua input calls identified. The NameIn screen accepts up to ten units and does not automatically rename the selected member. | Connect C to Lua if necessary. Check character conversion, B, member identity, nickname validity and persistence. Test team selection and name writing separately. |

**Length measurement.** Of 2,441 non-empty English blocks of common card maps and interactions, 108 exceed 128 characters after space reduction, before substitution. This includes 99 local blocks spread over 51 maps and nine common blocks. Of the 108, 76 contain no marker. A block of ChampionsRoom reaches 378 characters. This count excludes menus and the choice document. An editorial block can cover several windows. The measure indicates the texts to be reviewed, without accurately predicting the number of units encoded from the engine.

## P0 — Objects, money and rewards

- **Bag.** 41 maps mention `GiveItem` or the teacher's assistant, 44 a pick-up and 37 an accessible hidden object. The index distinguishes another card with inaccessible object. [GetInventory and GetItem](../../eidos/sdk/lua/objects.lua) provide `Count`, `Add`, `Remove` and reading the pocket. Treat service not available separately from a zero quantity. Check the actual addition before masking an object or validating an event. Keep the game objects intact and reserve a new identifier for each adaptation.
- **Object Exchanges.** [Q.reward and finish](../../mods/scenario-kit/quest.lua) manage the simple distribution of a pile or Pokédex, with new verification and compensation if consumption fails. Validation precedes animation. Test BikeShop with and without good, bag full then new attempt. For several discounts, check the return to the initial state after each failure.
- **Presentation.** [ShowReward](../../eidos/sdk/lua/types/objects.lua) displays the award. Limits of 63 bytes UTF-8 per title and subtitle, jingle 1300 to 1330 or 0. [reward_sound and run_reward](../../eidos/sdk/mod_state.c) can omit the sound if the audio stack remains occupied for 180 ticks. Check inventory and backup independently of the window.
- **Money.** Five maps handle the balance or control of funds directly, of which Museum1F and Daycare. [state_money_set](../../eidos/sdk/mod_state.c) limits the amount between 0 and 9 999 999 before comparison. A return of error of `Mod.Game.MoneySet` does not guarantee an unchanged balance. Validate the price, the funds and the terminal before writing. Reread the balance, compensate for any failure of distribution and avoid a suspension between operations. Test insufficient funds, exact amount, refusal and double interaction.
- **Shops.** 12 maps reference a stock. [build_shop_buy, apply_shop_purchase and refuse_shop_Buy](../../eidos/sdk/mod_event_items.c) allow to modify the object or unit price or refuse before the choice of quantity. They do not define the catalog or the final confirmation. Examine [SCRCMD_SHOP_StartShop](../../aletheia/src/game/ov021/scrcmd_shop.c) and [SCRCMD_PROC_FLD_BuildItemListFixed or ByBadges](../../aletheia/src/game/ov021/scrcmd_proc_fld.c). Test the two counters of CeladonMart2F, the release of ViridianMart, the sale, the quantities, the Bag full and the cancellation. Provide an opening with explicit catalog if no host script is suitable.

## P1 — Specialized services

| Service | What Lua covers | What remains to be proven or exposed |
|---|---|---|
| Casino and Lots | A persistent meter via `Q.state` can be used as an independent balance. The maps list 36 machines and 12 hidden token locations. | No direct access identified to a casino currency or mini-game. Test possession of the token holder, zero, ceiling, single gain, exact cost, refusal and distribution impossible due to lack of space. A counter alone does not provide the game. |
| PC | 19 maps have 20 PC coordinates of Centre. [GetBox, GetParty, ToBox and Withdraw](../../eidos/sdk/lua/objects.lua) allow deferred transfers. [build_pc_open and refuse_pc_ open](../../eidos/sdk/mod_event_field.c) observe or block the opening. | Check [SCRCMD_PROC_FLD_CallOv170Event](../../aletheia/src/game/ov021/scrcmd_proc_fld.c) in context. Test full boxes, transfer completed and return. PC objects, separator terminal and the League register each ask for their own logic. |
| Care, Exchange and Club Link | 16 maps report treatment, 12 of which are counters. `HealParty` Nine NPC exchanges are spread over eight maps. `trade.link` and `battle.link` report an activity. | Check the point of return after defeat in case of acceptance or refusal of care. Test the choice of an incompatible member, cancellation and unique exchange. No proof that events open the Club or establish a connection. |
| Scene-specific services | Pension, fossils, Safari and diploma can memorize a step. | Check separately the same individual's deposit and return, restoration time, end of session and presentation of the diploma. A persistent step does not validate any of these native operations. |

## P1 — Audio, camera and kinematics

- **Audio.** 59 maps mention a sound effect, 21 a cry and 13 a music. [SCRC®_PlaySe, SCRC® _PlayPokeVoice, SCRCMD_ResumeZoneBgm and SCRC®-PushBgmAndPlayWait](../../aletheia/src/game/ov021/scrcmd_trainer_audio_item.c) exist side VM. No general Lua equivalent identified to drive these commands. Check for wait, the resumption of zone music and the interruption by combat. A reward jingle covers a subset.
- **Camera and transitions.** Seven maps mention a melt. [StartCameraMoveFromStream, StartCamerraShake, SaveCamera, RestoreCameraCmd and WaitCameraIdle](../../aletheia/src/game/ov021/scrcmd_encount.c) and [SCRCMD_SCREENEFFECTS_FadeOutSlow](../../aletheia/src/game/ov021/scrcmd_screeneffects.c) are native controls. Check the elevator shake, return to the player and the recovery of controls after cancellation. departure of the vessel also includes smoke and moving decor elements. One camera movement alone is not enough.
- **End of game.** Event `game.cleared` is a notification. [SCRCMD_PROC_FLD_SetGameClearEventAndEnd](../../aletheia/src/game/ov021/scrcmd_proc_fld.c) requires a check of the effects on the save before use. Check HallOfFame, credits, restart and recovery after victory. This check becomes priority to validate the end of the course.

## Verification carried out

CTest discovers each Lua file from Kanto's test folder. To include engine controls, execute the following command after compilation.

```sh
ctest --test-dir eidos/build-sdk -R '^lua_(game|objects|quest_registry|region_badges|kanto_.*)$' --output-on-failure
```

[Object testing](../../eidos/sdk/lua/test_objects.c) use simulated services. No testing in this pass. The controls proposed in this document are still to be performed.
