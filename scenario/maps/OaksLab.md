# OaksLab

[Pallet Town](../pallet-town.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md) · [Evaluations](pokedex_ratings.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 4, 3 | `OAKSLAB_RIVAL` · initially visible (`TOGGLE_OAKS_LAB_RIVAL`) | Stationary, any direction | `TEXT_OAKSLAB_RIVAL` | [`OaksLabRivalText`](OaksLab.md#oakslabrivalgrampsisntaroundtext) |
| 6, 3 | `OAKSLAB_CHARMANDER_POKE_BALL` · initially visible (`TOGGLE_STARTER_BALL_1`) | Stationary, any direction | `TEXT_OAKSLAB_CHARMANDER_POKE_BALL` | `OaksLabCharmanderPokeBallText` |
| 7, 3 | `OAKSLAB_SQUIRTLE_POKE_BALL` · initially visible (`TOGGLE_STARTER_BALL_2`) | Stationary, any direction | `TEXT_OAKSLAB_SQUIRTLE_POKE_BALL` | `OaksLabSquirtlePokeBallText` |
| 8, 3 | `OAKSLAB_BULBASAUR_POKE_BALL` · initially visible (`TOGGLE_STARTER_BALL_3`) | Stationary, any direction | `TEXT_OAKSLAB_BULBASAUR_POKE_BALL` | `OaksLabBulbasaurPokeBallText` |
| 5, 2 | `OAKSLAB_OAK1` · initially hidden (`TOGGLE_OAKS_LAB_OAK_1`) | Stationary, facing south | `TEXT_OAKSLAB_OAK1` | [`OaksLabOak1Text`](OaksLab.md#oakslaboak1whichpokemondoyouwanttext) |
| 2, 1 | `OAKSLAB_POKEDEX1` · initially visible (`TOGGLE_POKEDEX_1`) | Stationary, any direction | `TEXT_OAKSLAB_POKEDEX1` | [`OaksLabPokedexText`](OaksLab.md#oakslabpokedextext) |
| 3, 1 | `OAKSLAB_POKEDEX2` · initially visible (`TOGGLE_POKEDEX_2`) | Stationary, any direction | `TEXT_OAKSLAB_POKEDEX2` | [`OaksLabPokedexText`](OaksLab.md#oakslabpokedextext) |
| 5, 10 | `OAKSLAB_OAK2` · initially hidden (`TOGGLE_OAKS_LAB_OAK_2`) | Stationary, facing north | `TEXT_OAKSLAB_OAK2` | [`OaksLabOak2Text`](OaksLab.md#oakslaboak2text) |
| 1, 9 | `OAKSLAB_GIRL` | Walks north–south | `TEXT_OAKSLAB_GIRL` | [`OaksLabGirlText`](OaksLab.md#oakslabgirltext) |
| 2, 10 | `OAKSLAB_SCIENTIST1` | Stationary, any direction | `TEXT_OAKSLAB_SCIENTIST1` | [`OaksLabScientistText`](OaksLab.md#oakslabscientisttext) |
| 8, 10 | `OAKSLAB_SCIENTIST2` | Stationary, any direction | `TEXT_OAKSLAB_SCIENTIST2` | [`OaksLabScientistText`](OaksLab.md#oakslabscientisttext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.
The three variants of each duel follow the initial choice of the rival, in the order Squirtle, Bulbasaur, Charmander.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `OAKSLAB_RIVAL` | `OPP_RIVAL1` 1 | Squirtle 5 |
| `OAKSLAB_RIVAL` | `OPP_RIVAL1` 2 | Bulbasaur 5 |
| `OAKSLAB_RIVAL` | `OPP_RIVAL1` 3 | Charmander 5 |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 4, 0 | `DisplayOakLabLeftPoster` | `SPRITE_FACING_UP` |
| 5, 0 | `DisplayOakLabRightPoster` | `SPRITE_FACING_UP` |
| 0, 1 | `DisplayOakLabEmailText` | `SPRITE_FACING_UP` |
| 1, 1 | `DisplayOakLabEmailText` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/OaksLab.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `OaksLab_Script` | 2–10 | Check `EVENT_PALLET_AFTER_GETTING_POKEBALLS_2` → active at the start: call `OaksLabLoadTextPointers2Script` |
| `OaksLabDefaultScript` | 35–48 | Check `EVENT_OAK_APPEARED_IN_PALLET` → inactive at departure: return · Show `TOGGLE_OAKS_LAB_OAK_2` · Clear `BIT_NO_BATTLES` · Next → `OaksLabOakEntersLabScript` |
| `OaksLabOakEntersLabScript` | 51–58 | See `OakEntryMovement` · Move NPC · Next → `OaksLabToggleOaksScript` |
| `OakEntryMovement` | 61–64 | PNJ ↑×3 |
| `OaksLabToggleOaksScript` | 67–79 | Hide `TOGGLE_OAKS_LAB_OAK_2` · Show `TOGGLE_OAKS_LAB_OAK_1` · Next → `OaksLabPlayerEntersLabScript` |
| `OaksLabPlayerEntersLabScript` | 82–102 | Impaired procedure · Next → `OaksLabFollowedOakScript` |
| `PlayerEntryMovementRLE` | 105–106 | Player ↑×8 |
| `OaksLabFollowedOakScript` | 109–126 | Set `EVENT_FOLLOWED_OAK_INTO_LAB` · Set `EVENT_FOLLOWED_OAK_INTO_LAB_2` · Facing `SPRITE_FACING_UP` · Next → `OaksLabOakChooseMonSpeechScript` |
| `OaksLabOakChooseMonSpeechScript` | 129–152 | Text [`OaksLabRivalFedUpWithWaitingText`](OaksLab.md#oakslabrivalfedupwithwaitingtext) · Text [`OaksLabOakChooseMonText`](OaksLab.md#oakslaboakchoosemontext) · Text [`OaksLabRivalWhatAboutMeText`](OaksLab.md#oakslabrivalwhataboutmetext) · Text [`OaksLabOakBePatientText`](OaksLab.md#oakslaboakbepatienttext) · Set `EVENT_OAK_ASKED_TO_CHOOSE_MON` · Next → `OaksLabPlayerDontGoAwayScript` |
| `OaksLabPlayerDontGoAwayScript` | 155–182 | Compare `wYCoord` to `6` → different: back · Text [`OaksLabOakDontGoAwayYetText`](OaksLab.md#oakslaboakdontgoawayyettext) · Directorate `PAD_UP` · Impaired procedure · Facing `PLAYER_DIR_UP` · Next → `OaksLabPlayerForcedToWalkBackScript` |
| `OaksLabPlayerForcedToWalkBackScript` | 185–192 | Next → `OaksLabPlayerDontGoAwayScript` |
| `OaksLabChoseStarterScript` | 195–200 | Compare `wPlayerStarter` to `STARTER1` → equal: `.Charmander` · Compare to `STARTER2` → equal: `.Squirtle` · To `.Bulbasaur` |
| `OaksLabChoseStarterScript.Charmander` | 202–207 | See `.MiddleBallMovement1` · Compare `wYCoord` to `4` → equal: `.moveBlue` · See `.MiddleBallMovement2` · To `.moveBlue` |
| `OaksLabChoseStarterScript.MiddleBallMovement1` | 210–216 | PNJ ↓×2 →×3 ↑ |
| `OaksLabChoseStarterScript.MiddleBallMovement2` | 219–223 | PNJ ↓ →×3 |
| `OaksLabChoseStarterScript.Squirtle` | 226–231 | See `.RightBallMovement1` · Compare `wYCoord` to `4` → equal: `.moveBlue` · See `.RightBallMovement2` · To `.moveBlue` |
| `OaksLabChoseStarterScript.RightBallMovement1` | 234–241 | PNJ ↓×2 →×4 ↑ |
| `OaksLabChoseStarterScript.RightBallMovement2` | 244–249 | PNJ ↓ →×4 |
| `OaksLabChoseStarterScript.Bulbasaur` | 252–274 | See `.LeftBallMovement1` · Compare `wXCoord` to `9` → different: `.moveBlue` · See `.LeftBallMovement2` · To `.moveBlue` |
| `OaksLabChoseStarterScript.LeftBallMovement1` | 277–278 | PNJ ↓ → |
| `OaksLabChoseStarterScript.LeftBallMovement2` | 280–281 | PNJ → |
| `OaksLabChoseStarterScript.moveBlue` | 284–290 | Move NPC · Next → `OaksLabRivalChoosesStarterScript` |
| `OaksLabRivalChoosesStarterScript` | 293–310 | Facing `SPRITE_FACING_UP` · Text [`OaksLabRivalIllTakeThisOneText`](OaksLab.md#oakslabrivalilltakethisonetext) · Compare `wRivalStarterBallSpriteIndex` to `OAKSLAB_CHARMANDER_POKE_BALL` → different: `.not_charmander` · Presence of `TOGGLE_STARTER_BALL_1` · To `.hideBallAndContinue` |
| `OaksLabRivalChoosesStarterScript.not_charmander` | 312–315 | Compare to `OAKSLAB_SQUIRTLE_POKE_BALL` → different: `.not_squirtle` · Presence of `TOGGLE_STARTER_BALL_2` · To `.hideBallAndContinue` |
| `OaksLabRivalChoosesStarterScript.not_squirtle` | 317 | Presence of `TOGGLE_STARTER_BALL_3` |
| `OaksLabRivalChoosesStarterScript.hideBallAndContinue` | 319–341 | Facing `SPRITE_FACING_UP` · Text [`OaksLabRivalReceivedMonText`](OaksLab.md#oakslabrivalreceivedmontext) · Set `EVENT_GOT_STARTER` · Next → `OaksLabRivalChallengesPlayerScript` |
| `OaksLabRivalChallengesPlayerScript` | 344–377 | Compare `wYCoord` to `6` → different: back · Facing `PLAYER_DIR_UP` · Text [`OaksLabRivalIllTakeYouOnText`](OaksLab.md#oakslabrivalilltakeyouontext) · Move NPC · Next → `OaksLabRivalStartBattleScript` |
| `OaksLabRivalStartBattleScript` | 380–391 | Duel `OPP_RIVAL1` · Compare `wRivalStarter` to `STARTER2` → different: `.not_squirtle` |
| `OaksLabRivalStartBattleScript.not_squirtle` | 393–396 | Compare to `STARTER3` → different: `.not_bulbasaur` |
| `OaksLabRivalStartBattleScript.done` | 400–416 | Text [`_OaksLabRivalIPickedTheWrongPokemonText`](OaksLab.md#oakslabrivalipickedthewrongpokemontext) · Text [`_OaksLabRivalAmIGreatOrWhatText`](OaksLab.md#oakslabrivalamigreatorwhattext) · Facing `PLAYER_DIR_UP` · Next → `OaksLabRivalEndBattleScript` |
| `OaksLabRivalEndBattleScript` | 419–437 | Facing `PLAYER_DIR_UP` · Care Team · Set `EVENT_BATTLED_RIVAL_IN_OAKS_LAB` · Next → `OaksLabRivalStartsExitScript` |
| `OaksLabRivalStartsExitScript` | 440–455 | Text [`OaksLabRivalSmellYouLaterText`](OaksLab.md#oakslabrivalsmellyoulatertext) · See `.RivalExitMovement` · Move NPC · Compare `wXCoord` to `4` → different: `.moveLeft` · Directorate `NPC_MOVEMENT_RIGHT` · To `.next` |
| `OaksLabRivalStartsExitScript.moveLeft` | 457 | Directorate `NPC_MOVEMENT_LEFT` |
| `OaksLabRivalStartsExitScript.next` | 459–463 | Next → `OaksLabPlayerWatchRivalExitScript` |
| `OaksLabRivalStartsExitScript.RivalExitMovement` | 466–472 | NPC orientation ▼×5 |
| `OaksLabPlayerWatchRivalExitScript` | 475–486 | Hide `TOGGLE_OAKS_LAB_RIVAL` · Next → `OaksLabNoopScript` |
| `OaksLabPlayerWatchRivalExitScript.checkRivalPosition` | 489–497 | Compare `wNPCNumScriptedSteps` to `$5` → different: `.turnPlayerDown` · Compare `wXCoord` to `4` → different: `.turnPlayerLeft` · Facing `SPRITE_FACING_RIGHT` |
| `OaksLabPlayerWatchRivalExitScript.turnPlayerLeft` | 499–501 | Facing `SPRITE_FACING_LEFT` |
| `OaksLabPlayerWatchRivalExitScript.turnPlayerDown` | 503–506 | Compare to `$4` → different: back |
| `OaksLabRivalArrivesAtOaksRequestScript` | 511–540 | Text [`_OaksLabRivalGrampsText`](OaksLab.md#oakslabrivalgrampstext) · To `OaksLabCalcRivalMovementScript` · Show `TOGGLE_OAKS_LAB_RIVAL` · Directorate `NPC_MOVEMENT_UP` · Move NPC · Next → `OaksLabOakGivesPokedexScript` |
| `OaksLabRivalFaceUpOakFaceDownScript` | 543–552 | Facing `SPRITE_FACING_UP` |
| `OaksLabOakGivesPokedexScript` | 555–626 | To `OaksLabRivalFaceUpOakFaceDownScript` · Text [`_OaksLabRivalWhatDidYouCallMeForText`](OaksLab.md#oakslabrivalwhatdidyoucallmefortext) · To `OaksLabRivalFaceUpOakFaceDownScript` · Text [`_OaksLabOakIHaveARequestText`](OaksLab.md#oakslaboakihavearequesttext) · To `OaksLabRivalFaceUpOakFaceDownScript` · Text [`_OaksLabOakMyInventionPokedexText`](OaksLab.md#oakslaboakmyinventionpokedextext) |
| `OaksLabOakGivesPokedexScript` | 555–626 | Text [`_OaksLabOakGotPokedexText`](OaksLab.md#oakslaboakgotpokedextext) · Hide `TOGGLE_POKEDEX_1` · Hide `TOGGLE_POKEDEX_2` · To `OaksLabRivalFaceUpOakFaceDownScript` · Text [`_OaksLabOakThatWasMyDreamText`](OaksLab.md#oakslaboakthatwasmydreamtext) · Facing `SPRITE_FACING_RIGHT` |
| `OaksLabOakGivesPokedexScript` | 555–626 | Text [`_OaksLabRivalLeaveItAllToMeText`](OaksLab.md#oakslabrivalleaveitalltometext) · Set `EVENT_GOT_POKEDEX` · Set `EVENT_OAK_GOT_PARCEL` · Hide `TOGGLE_LYING_OLD_MAN` · Show `TOGGLE_OLD_MAN` · Move NPC |
| `OaksLabOakGivesPokedexScript` | 555–626 | Next → `OaksLabRivalLeavesWithPokedexScript` |
| `OaksLabRivalLeavesWithPokedexScript` | 629–649 | Hide `TOGGLE_OAKS_LAB_RIVAL` · Set `EVENT_1ST_ROUTE22_RIVAL_BATTLE` · Clear `EVENT_2ND_ROUTE22_RIVAL_BATTLE` · Set `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` · Show `TOGGLE_ROUTE_22_RIVAL_1` · Next → `OaksLabNoopScript` |
| `OaksLabScript_RemoveParcel.loop` | 658–665 | Compare `hli` to `$ff` → equal: return · Compare to `OAKS_PARCEL` → equal: `.foundParcel` |
| `OaksLabCalcRivalMovementScript` | 675–686 | Compare `wYCoord` to `3` → different: `.not_below_oak` |
| `OaksLabCalcRivalMovementScript.not_below_oak` | 688–694 | Compare to `1` → different: `.not_above_oak` |
| `OaksLabCalcRivalMovementScript.not_above_oak` | 696–703 | Compare `wXCoord` to `4` → different: `.not_left_of_oak` |
| `OaksLabLoadTextPointers2Script` | 716–721 | See `OaksLab_TextPointers2` |
| [`OaksLabRivalText`](OaksLab.md#oakslabrivalgrampsisntaroundtext) | 767–772 | Check `EVENT_FOLLOWED_OAK_INTO_LAB_2` → initially set: `.beforeChooseMon` · Text [`_OaksLabRivalGrampsIsntAroundText`](OaksLab.md#oakslabrivalgrampsisntaroundtext) |
| `OaksLabRivalText.beforeChooseMon` | 774–778 | Check `EVENT_GOT_STARTER` → initially set: `.afterChooseMon` · Text [`_OaksLabRivalGoAheadAndChooseText`](OaksLab.md#oakslabrivalgoaheadandchoosetext) |
| `OaksLabRivalText.afterChooseMon` | 780–781 | Text [`_OaksLabRivalMyPokemonLooksStrongerText`](OaksLab.md#oakslabrivalmypokemonlooksstrongertext) |
| `OaksLabCharmanderPokeBallText` | 798–805 | To `OaksLabSelectedPokeBallScript` |
| `OaksLabSquirtlePokeBallText` | 808–815 | To `OaksLabSelectedPokeBallScript` |
| `OaksLabSelectedPokeBallScript` | 827–837 | Check `EVENT_GOT_STARTER` → initially set: `OaksLabLastMonScript` · Check `EVENT_OAK_ASKED_TO_CHOOSE_MON` → initially set: `OaksLabShowPokeBallPokemonScript` · Text [`_OaksLabThoseArePokeBallsText`](OaksLab.md#oakslabthosearepokeballstext) |
| `OaksLabShowPokeBallPokemonScript` | 844–869 | Facing `SPRITE_FACING_DOWN` · Facing `SPRITE_FACING_RIGHT` · Set `BIT_NO_TEXT_DELAY` · Clear `BIT_NO_TEXT_DELAY` · Compare `wSpriteIndex` to `OAKSLAB_CHARMANDER_POKE_BALL` → equal: [`OaksLabYouWantCharmanderText`](OaksLab.md#oakslabyouwantcharmandertext) · Compare to `OAKSLAB_SQUIRTLE_POKE_BALL` → equal: [`OaksLabYouWantSquirtleText`](OaksLab.md#oakslabyouwantsquirtletext) |
| [`OaksLabYouWantCharmanderText`](OaksLab.md#oakslabyouwantcharmandertext) | 872–873 | Text [`_OaksLabYouWantCharmanderText`](OaksLab.md#oakslabyouwantcharmandertext) |
| [`OaksLabYouWantSquirtleText`](OaksLab.md#oakslabyouwantsquirtletext) | 879–880 | Text [`_OaksLabYouWantSquirtleText`](OaksLab.md#oakslabyouwantsquirtletext) |
| [`OaksLabYouWantBulbasaurText`](OaksLab.md#oakslabyouwantbulbasaurtext) | 886–887 | Text [`_OaksLabYouWantBulbasaurText`](OaksLab.md#oakslabyouwantbulbasaurtext) |
| `OaksLabMonChoiceMenu` | 893–908 | Choice yes/no · Read `wCurrentMenuItem` · If not zero → `OaksLabMonChoiceEnd` · Compare `wSpriteIndex` to `OAKSLAB_CHARMANDER_POKE_BALL` → different: `.not_charmander` · Presence of `TOGGLE_STARTER_BALL_1` · To `.continue` |
| `OaksLabMonChoiceMenu.not_charmander` | 910–913 | Compare to `OAKSLAB_SQUIRTLE_POKE_BALL` → different: `.not_squirtle` · Presence of `TOGGLE_STARTER_BALL_2` · To `.continue` |
| `OaksLabMonChoiceMenu.not_squirtle` | 915 | Presence of `TOGGLE_STARTER_BALL_3` |
| `OaksLabMonChoiceMenu.continue` | 917–937 | Text [`_OaksLabMonEnergeticText`](OaksLab.md#oakslabmonenergetictext) · Text [`_OaksLabReceivedMonText`](OaksLab.md#oakslabreceivedmontext) · Set `BIT_GOT_STARTER` · Next → `OaksLabChoseStarterScript` |
| `OaksLabLastMonScript` | 951–959 | Facing `SPRITE_FACING_DOWN` · Text [`_OaksLabLastMonText`](OaksLab.md#oakslablastmontext) |
| [`OaksLabOak1Text`](OaksLab.md#oakslaboak1whichpokemondoyouwanttext) | 966–976 | Check `EVENT_PALLET_AFTER_GETTING_POKEBALLS` → initially set: `.already_got_poke_balls` · Count indicators · Compare `wNumSetBits` to `2` → Lower: `.check_for_poke_balls` · Check `EVENT_GOT_POKEDEX` → initially clear: `.check_for_poke_balls` |
| `OaksLabOak1Text.already_got_poke_balls` | 978–983 | Text [`_OaksLabOak1HowIsYourPokedexComingText`](OaksLab.md#oakslaboak1howisyourpokedexcomingtext) |
| `OaksLabOak1Text.check_for_poke_balls` | 985–999 | Check the Bag `POKE_BALL` → present: `.come_see_me_sometimes` · Check `EVENT_BEAT_ROUTE22_RIVAL_1ST_BATTLE` → initially set: `.give_poke_balls` · Check `EVENT_GOT_POKEDEX` → initially set: `.mon_around_the_world` · Check `EVENT_BATTLED_RIVAL_IN_OAKS_LAB` → initially set: `.check_got_parcel` · Check `BIT_GOT_STARTER` → active: `.already_got_pokemon` · Text [`_OaksLabOak1WhichPokemonDoYouWantText`](OaksLab.md#oakslaboak1whichpokemondoyouwanttext) |
| `OaksLabOak1Text.already_got_pokemon` | 1001–1003 | Text [`_OaksLabOak1YourPokemonCanFightText`](OaksLab.md#oakslaboak1yourpokemoncanfighttext) |
| `OaksLabOak1Text.check_got_parcel` | 1005–1010 | Check the Bag `OAKS_PARCEL` → present: `.got_parcel` · Text [`_OaksLabOak1RaiseYourYoungPokemonText`](OaksLab.md#oakslaboak1raiseyouryoungpokemontext) |
| `OaksLabOak1Text.got_parcel` | 1012–1017 | Text [`_OaksLabOak1DeliverParcelText`](OaksLab.md#oakslaboak1deliverparceltext) + [`_OaksLabOak1ParcelThanksText`](OaksLab.md#oakslaboak1parcelthankstext) · Next → `OaksLabRivalArrivesAtOaksRequestScript` |
| `OaksLabOak1Text.mon_around_the_world` | 1019–1021 | Text [`_OaksLabOak1PokemonAroundTheWorldText`](OaksLab.md#oakslaboak1pokemonaroundtheworldtext) |
| `OaksLabOak1Text.give_poke_balls` | 1023–1029 | Check, then set `EVENT_GOT_POKEBALLS_FROM_OAK` → initially set: `.come_see_me_sometimes` · Offer `POKE_BALL` × 5 · Text [`_OaksLabOak1ReceivedPokeballsText`](OaksLab.md#oakslaboak1receivedpokeballstext) + [`_OaksLabGivePokeballsExplanationText`](OaksLab.md#oakslabgivepokeballsexplanationtext) |
| `OaksLabOak1Text.come_see_me_sometimes` | 1031–1032 | Text [`_OaksLabOak1ComeSeeMeSometimesText`](OaksLab.md#oakslaboak1comeseemesometimestext) |
| [`OaksLabPokedexText`](OaksLab.md#oakslabpokedextext) | 1073–1076 | Text [`_OaksLabPokedexText`](OaksLab.md#oakslabpokedextext) |
| [`OaksLabGirlText`](OaksLab.md#oakslabgirltext) | 1087–1090 | Text [`_OaksLabGirlText`](OaksLab.md#oakslabgirltext) |
| [`OaksLabRivalFedUpWithWaitingText`](OaksLab.md#oakslabrivalfedupwithwaitingtext) | 1097–1100 | Text [`_OaksLabRivalFedUpWithWaitingText`](OaksLab.md#oakslabrivalfedupwithwaitingtext) |
| [`OaksLabOakChooseMonText`](OaksLab.md#oakslaboakchoosemontext) | 1107–1110 | Text [`_OaksLabOakChooseMonText`](OaksLab.md#oakslaboakchoosemontext) |
| [`OaksLabRivalWhatAboutMeText`](OaksLab.md#oakslabrivalwhataboutmetext) | 1117–1120 | Text [`_OaksLabRivalWhatAboutMeText`](OaksLab.md#oakslabrivalwhataboutmetext) |
| [`OaksLabOakBePatientText`](OaksLab.md#oakslaboakbepatienttext) | 1127–1130 | Text [`_OaksLabOakBePatientText`](OaksLab.md#oakslaboakbepatienttext) |
| [`OaksLabOakDontGoAwayYetText`](OaksLab.md#oakslaboakdontgoawayyettext) | 1137–1140 | Text [`_OaksLabOakDontGoAwayYetText`](OaksLab.md#oakslaboakdontgoawayyettext) |
| [`OaksLabRivalIllTakeThisOneText`](OaksLab.md#oakslabrivalilltakethisonetext) | 1147–1150 | Text [`_OaksLabRivalIllTakeThisOneText`](OaksLab.md#oakslabrivalilltakethisonetext) |
| [`OaksLabRivalReceivedMonText`](OaksLab.md#oakslabrivalreceivedmontext) | 1157–1160 | Text [`_OaksLabRivalReceivedMonText`](OaksLab.md#oakslabrivalreceivedmontext) |
| [`OaksLabRivalIllTakeYouOnText`](OaksLab.md#oakslabrivalilltakeyouontext) | 1168–1171 | Text [`_OaksLabRivalIllTakeYouOnText`](OaksLab.md#oakslabrivalilltakeyouontext) |
| [`OaksLabRivalSmellYouLaterText`](OaksLab.md#oakslabrivalsmellyoulatertext) | 1186–1189 | Text [`_OaksLabRivalSmellYouLaterText`](OaksLab.md#oakslabrivalsmellyoulatertext) |
| [`OaksLabScientistText`](OaksLab.md#oakslabscientisttext) | 1225–1228 | Text [`_OaksLabScientistText`](OaksLab.md#oakslabscientisttext) |

## English dialogue

### OaksLabRivalGrampsIsntAroundText

`_OaksLabRivalGrampsIsntAroundText` · [text/OaksLab.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L1) · `OaksLabRivalText.GrampsIsntAroundText`

~~~text
<RIVAL>: Yo
<PLAYER>! Gramps
isn't around!
~~~

### OaksLabRivalGoAheadAndChooseText

`_OaksLabRivalGoAheadAndChooseText` · [text/OaksLab.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L7) · `OaksLabRivalText.GoAheadAndChooseText`

~~~text
<RIVAL>: Heh, I
don't need to be
greedy like you!

Go ahead and
choose, <PLAYER>!
~~~

### OaksLabRivalMyPokemonLooksStrongerText

`_OaksLabRivalMyPokemonLooksStrongerText` · [text/OaksLab.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L16) · `OaksLabRivalText.MyPokemonLooksStrongerText`

~~~text
<RIVAL>: My
POKéMON looks a
lot stronger.
~~~

### OaksLabThoseArePokeBallsText

`_OaksLabThoseArePokeBallsText` · [text/OaksLab.asm:22](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L22) · `OaksLabThoseArePokeBallsText`

~~~text
Those are POKé
BALLs. They
contain POKéMON!
~~~

### OaksLabYouWantCharmanderText

`_OaksLabYouWantCharmanderText` · [text/OaksLab.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L28) · `OaksLabYouWantCharmanderText.Text`

~~~text
So! You want the
fire POKéMON,
CHARMANDER?
~~~

### OaksLabYouWantSquirtleText

`_OaksLabYouWantSquirtleText` · [text/OaksLab.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L34) · `OaksLabYouWantSquirtleText.Text`

~~~text
So! You want the
water POKéMON,
SQUIRTLE?
~~~

### OaksLabYouWantBulbasaurText

`_OaksLabYouWantBulbasaurText` · [text/OaksLab.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L40) · `OaksLabYouWantBulbasaurText.Text`

~~~text
So! You want the
plant POKéMON,
BULBASAUR?
~~~

### OaksLabMonEnergeticText

`_OaksLabMonEnergeticText` · [text/OaksLab.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L46) · `OaksLabMonEnergeticText`

~~~text
This POKéMON is
really energetic!
~~~

### OaksLabReceivedMonText

`_OaksLabReceivedMonText` · [text/OaksLab.asm:51](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L51) · `OaksLabReceivedMonText`

~~~text
<PLAYER> received
a <wNameBuffer>!
~~~

### OaksLabLastMonText

`_OaksLabLastMonText` · [text/OaksLab.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L58) · `OaksLabLastMonText`

~~~text
That's PROF.OAK's
last POKéMON!
~~~

### OaksLabOak1WhichPokemonDoYouWantText

`_OaksLabOak1WhichPokemonDoYouWantText` · [text/OaksLab.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L63) · `OaksLabOak1Text.WhichPokemonDoYouWantText`

~~~text
OAK: Now, <PLAYER>,
which POKéMON do
you want?
~~~

### OaksLabOak1YourPokemonCanFightText

`_OaksLabOak1YourPokemonCanFightText` · [text/OaksLab.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L69) · `OaksLabOak1Text.YourPokemonCanFightText`

~~~text
OAK: If a wild
POKéMON appears,
your POKéMON can
fight against it!
~~~

### OaksLabOak1RaiseYourYoungPokemonText

`_OaksLabOak1RaiseYourYoungPokemonText` · [text/OaksLab.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L76) · `OaksLabOak1Text.RaiseYourYoungPokemonText`

~~~text
OAK: <PLAYER>,
raise your young
POKéMON by making
it fight!
~~~

### OaksLabOak1DeliverParcelText

`_OaksLabOak1DeliverParcelText` · [text/OaksLab.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L83) · `OaksLabOak1Text.DeliverParcelText`

~~~text
OAK: Oh, <PLAYER>!

How is my old
POKéMON?

Well, it seems to
like you a lot.

You must be
talented as a
POKéMON trainer!

What? You have
something for me?

<PLAYER> delivered
OAK's PARCEL.
~~~

### OaksLabOak1ParcelThanksText

`_OaksLabOak1ParcelThanksText` · [text/OaksLab.asm:103](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L103) · `OaksLabOak1Text.DeliverParcelText`

~~~text
Ah! This is the
custom POKé BALL
I ordered!
Thank you!
~~~

### OaksLabOak1PokemonAroundTheWorldText

`_OaksLabOak1PokemonAroundTheWorldText` · [text/OaksLab.asm:112](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L112) · `OaksLabOak1Text.PokemonAroundTheWorldText`

~~~text
POKéMON around the
world wait for
you, <PLAYER>!
~~~

### OaksLabOak1ReceivedPokeballsText

`_OaksLabOak1ReceivedPokeballsText` · [text/OaksLab.asm:118](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L118) · `OaksLabOak1Text.GivePokeballsText`

~~~text
OAK: You can't get
detailed data on
POKéMON by just
seeing them.

You must catch
them! Use these
to capture wild
POKéMON.

<PLAYER> got 5
POKé BALLs!
~~~

### OaksLabGivePokeballsExplanationText

`_OaksLabGivePokeballsExplanationText` · [text/OaksLab.asm:133](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L133) · `OaksLabOak1Text.GivePokeballsText`

~~~text
When a wild
POKéMON appears,
it's fair game.

Just throw a POKé
BALL at it and try
to catch it!

This won't always
work, though.

A healthy POKéMON
could escape. You
have to be lucky!
~~~

### OaksLabOak1ComeSeeMeSometimesText

`_OaksLabOak1ComeSeeMeSometimesText` · [text/OaksLab.asm:152](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L152) · `OaksLabOak1Text.ComeSeeMeSometimesText`

~~~text
OAK: Come see me
sometimes.

I want to know how
your POKéDEX is
coming along.
~~~

### OaksLabOak1HowIsYourPokedexComingText

`_OaksLabOak1HowIsYourPokedexComingText` · [text/OaksLab.asm:161](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L161) · `OaksLabOak1Text.HowIsYourPokedexComingText`

~~~text
OAK: Good to see
you! How is your
POKéDEX coming?
Here, let me take
a look!
~~~

### OaksLabPokedexText

`_OaksLabPokedexText` · [text/OaksLab.asm:169](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L169) · `OaksLabPokedexText.Text`

~~~text
It's encyclopedia-
like, but the
pages are blank!
~~~

### OaksLabOak2Text

`_OaksLabOak2Text` · [text/OaksLab.asm:175](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L175) · `OaksLabOak2Text`

~~~text
?
~~~

### OaksLabGirlText

`_OaksLabGirlText` · [text/OaksLab.asm:179](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L179) · `OaksLabGirlText.Text`

~~~text
PROF.OAK is the
authority on
POKéMON!

Many POKéMON
trainers hold him
in high regard!
~~~

### OaksLabRivalFedUpWithWaitingText

`_OaksLabRivalFedUpWithWaitingText` · [text/OaksLab.asm:189](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L189) · `OaksLabRivalFedUpWithWaitingText.Text`

~~~text
<RIVAL>: Gramps!
I'm fed up with
waiting!
~~~

### OaksLabOakChooseMonText

`_OaksLabOakChooseMonText` · [text/OaksLab.asm:195](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L195) · `OaksLabOakChooseMonText.Text`

~~~text
OAK: <RIVAL>?
Let me think...

Oh, that's right,
I told you to
come! Just wait!

Here, <PLAYER>!

There are 3
POKéMON here!

Haha!

They are inside
the POKé BALLs.

When I was young,
I was a serious
POKéMON trainer!

In my old age, I
have only 3 left,
but you can have
one! Choose!
~~~

### OaksLabRivalWhatAboutMeText

`_OaksLabRivalWhatAboutMeText` · [text/OaksLab.asm:223](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L223) · `OaksLabRivalWhatAboutMeText.Text`

~~~text
<RIVAL>: Hey!
Gramps! What
about me?
~~~

### OaksLabOakBePatientText

`_OaksLabOakBePatientText` · [text/OaksLab.asm:229](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L229) · `OaksLabOakBePatientText.Text`

~~~text
OAK: Be patient!
<RIVAL>, you can
have one too!
~~~

### OaksLabOakDontGoAwayYetText

`_OaksLabOakDontGoAwayYetText` · [text/OaksLab.asm:235](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L235) · `OaksLabOakDontGoAwayYetText.Text`

~~~text
OAK: Hey! Don't go
away yet!
~~~

### OaksLabRivalIllTakeThisOneText

`_OaksLabRivalIllTakeThisOneText` · [text/OaksLab.asm:240](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L240) · `OaksLabRivalIllTakeThisOneText.Text`

~~~text
<RIVAL>: I'll take
this one, then!
~~~

### OaksLabRivalReceivedMonText

`_OaksLabRivalReceivedMonText` · [text/OaksLab.asm:245](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L245) · `OaksLabRivalReceivedMonText.Text`

~~~text
<RIVAL> received
a <wNameBuffer>!
~~~

### OaksLabRivalIllTakeYouOnText

`_OaksLabRivalIllTakeYouOnText` · [text/OaksLab.asm:252](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L252) · `OaksLabRivalIllTakeYouOnText.Text`

~~~text
<RIVAL>: Wait
<PLAYER>!
Let's check out
our POKéMON!

Come on, I'll take
you on!
~~~

### OaksLabRivalIPickedTheWrongPokemonText

`_OaksLabRivalIPickedTheWrongPokemonText` · [text/OaksLab.asm:262](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L262) · `OaksLabRivalIPickedTheWrongPokemonText`

~~~text
WHAT?
Unbelievable!
I picked the
wrong POKéMON!
~~~

### OaksLabRivalAmIGreatOrWhatText

`_OaksLabRivalAmIGreatOrWhatText` · [text/OaksLab.asm:269](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L269) · `OaksLabRivalAmIGreatOrWhatText`

~~~text
<RIVAL>: Yeah! Am
I great or what?
~~~

### OaksLabRivalSmellYouLaterText

`_OaksLabRivalSmellYouLaterText` · [text/OaksLab.asm:274](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L274) · `OaksLabRivalSmellYouLaterText.Text`

~~~text
<RIVAL>: Okay!
I'll make my
POKéMON fight to
toughen it up!

<PLAYER>! Gramps!
Smell you later!
~~~

### OaksLabRivalGrampsText

`_OaksLabRivalGrampsText` · [text/OaksLab.asm:284](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L284) · `OaksLabRivalGrampsText`

~~~text
<RIVAL>: Gramps!
~~~

### OaksLabRivalWhatDidYouCallMeForText

`_OaksLabRivalWhatDidYouCallMeForText` · [text/OaksLab.asm:288](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L288) · `OaksLabRivalWhatDidYouCallMeForText`

~~~text
<RIVAL>: What did
you call me for?
~~~

### OaksLabOakIHaveARequestText

`_OaksLabOakIHaveARequestText` · [text/OaksLab.asm:293](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L293) · `OaksLabOakIHaveARequestText`

~~~text
OAK: Oh right! I
have a request
of you two.
~~~

### OaksLabOakMyInventionPokedexText

`_OaksLabOakMyInventionPokedexText` · [text/OaksLab.asm:299](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L299) · `OaksLabOakMyInventionPokedexText`

~~~text
On the desk there
is my invention,
POKéDEX!

It automatically
records data on
POKéMON you've
seen or caught!

It's a hi-tech
encyclopedia!
~~~

### OaksLabOakGotPokedexText

`_OaksLabOakGotPokedexText` · [text/OaksLab.asm:313](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L313) · `OaksLabOakGotPokedexText`

~~~text
OAK: <PLAYER> and
<RIVAL>! Take
these with you!

<PLAYER> got
POKéDEX from OAK!
~~~

### OaksLabOakThatWasMyDreamText

`_OaksLabOakThatWasMyDreamText` · [text/OaksLab.asm:322](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L322) · `OaksLabOakThatWasMyDreamText`

~~~text
To make a complete
guide on all the
POKéMON in the
world...

That was my dream!

But, I'm too old!
I can't do it!

So, I want you two
to fulfill my
dream for me!

Get moving, you
two!

This is a great
undertaking in
POKéMON history!
~~~

### OaksLabRivalLeaveItAllToMeText

`_OaksLabRivalLeaveItAllToMeText` · [text/OaksLab.asm:345](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L345) · `OaksLabRivalLeaveItAllToMeText`

~~~text
<RIVAL>: Alright
Gramps! Leave it
all to me!

<PLAYER>, I hate to
say it, but I
don't need you!

I know! I'll
borrow a TOWN MAP
from my sis!

I'll tell her not
to lend you one,
<PLAYER>! Hahaha!
~~~

### OaksLabScientistText

`_OaksLabScientistText` · [text/OaksLab.asm:363](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/OaksLab.asm#L363) · `OaksLabScientistText.Text`

~~~text
I study POKéMON as
PROF.OAK's AIDE.
~~~

## Exits and connections

Sources · `data/maps/objects/OaksLab.asm` and `data/maps/headers/OaksLab.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 11 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 5, 11 | Dynamic return (`LAST_MAP`) | 3 |
