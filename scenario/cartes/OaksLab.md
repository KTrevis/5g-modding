# OaksLab

[Bourg Palette](../bourg-palette.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md) · [Évaluations](pokedex_ratings.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 3 | `OAKSLAB_RIVAL` · visible au départ (`TOGGLE_OAKS_LAB_RIVAL`) | Fixe, sans direction imposée | `TEXT_OAKSLAB_RIVAL` | [`OaksLabRivalText`](OaksLab.md#oakslabrivalgrampsisntaroundtext) |
| 6, 3 | `OAKSLAB_CHARMANDER_POKE_BALL` · visible au départ (`TOGGLE_STARTER_BALL_1`) | Fixe, sans direction imposée | `TEXT_OAKSLAB_CHARMANDER_POKE_BALL` | `OaksLabCharmanderPokeBallText` |
| 7, 3 | `OAKSLAB_SQUIRTLE_POKE_BALL` · visible au départ (`TOGGLE_STARTER_BALL_2`) | Fixe, sans direction imposée | `TEXT_OAKSLAB_SQUIRTLE_POKE_BALL` | `OaksLabSquirtlePokeBallText` |
| 8, 3 | `OAKSLAB_BULBASAUR_POKE_BALL` · visible au départ (`TOGGLE_STARTER_BALL_3`) | Fixe, sans direction imposée | `TEXT_OAKSLAB_BULBASAUR_POKE_BALL` | `OaksLabBulbasaurPokeBallText` |
| 5, 2 | `OAKSLAB_OAK1` · masqué au départ (`TOGGLE_OAKS_LAB_OAK_1`) | Fixe, sud | `TEXT_OAKSLAB_OAK1` | [`OaksLabOak1Text`](OaksLab.md#oakslaboak1whichpokemondoyouwanttext) |
| 2, 1 | `OAKSLAB_POKEDEX1` · visible au départ (`TOGGLE_POKEDEX_1`) | Fixe, sans direction imposée | `TEXT_OAKSLAB_POKEDEX1` | [`OaksLabPokedexText`](OaksLab.md#oakslabpokedextext) |
| 3, 1 | `OAKSLAB_POKEDEX2` · visible au départ (`TOGGLE_POKEDEX_2`) | Fixe, sans direction imposée | `TEXT_OAKSLAB_POKEDEX2` | [`OaksLabPokedexText`](OaksLab.md#oakslabpokedextext) |
| 5, 10 | `OAKSLAB_OAK2` · masqué au départ (`TOGGLE_OAKS_LAB_OAK_2`) | Fixe, nord | `TEXT_OAKSLAB_OAK2` | [`OaksLabOak2Text`](OaksLab.md#oakslaboak2text) |
| 1, 9 | `OAKSLAB_GIRL` | Marche, axe nord–sud | `TEXT_OAKSLAB_GIRL` | [`OaksLabGirlText`](OaksLab.md#oakslabgirltext) |
| 2, 10 | `OAKSLAB_SCIENTIST1` | Fixe, sans direction imposée | `TEXT_OAKSLAB_SCIENTIST1` | [`OaksLabScientistText`](OaksLab.md#oakslabscientisttext) |
| 8, 10 | `OAKSLAB_SCIENTIST2` | Fixe, sans direction imposée | `TEXT_OAKSLAB_SCIENTIST2` | [`OaksLabScientistText`](OaksLab.md#oakslabscientisttext) |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.
Les trois variantes de chaque duel suivent le choix initial du rival, dans l’ordre Squirtle, Bulbasaur, Charmander.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `OAKSLAB_RIVAL` | `OPP_RIVAL1` 1 | Squirtle 5 |
| `OAKSLAB_RIVAL` | `OPP_RIVAL1` 2 | Bulbasaur 5 |
| `OAKSLAB_RIVAL` | `OPP_RIVAL1` 3 | Charmander 5 |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 4, 0 | `DisplayOakLabLeftPoster` | `SPRITE_FACING_UP` |
| 5, 0 | `DisplayOakLabRightPoster` | `SPRITE_FACING_UP` |
| 0, 1 | `DisplayOakLabEmailText` | `SPRITE_FACING_UP` |
| 1, 1 | `DisplayOakLabEmailText` | `SPRITE_FACING_UP` |

## Conditions et déroulement

### `scripts/OaksLab.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `OaksLab_Script` | 2–10 | Tester `EVENT_PALLET_AFTER_GETTING_POKEBALLS_2` → actif au départ : appel `OaksLabLoadTextPointers2Script` |
| `OaksLabDefaultScript` | 35–48 | Tester `EVENT_OAK_APPEARED_IN_PALLET` → inactif au départ : retour · Montrer `TOGGLE_OAKS_LAB_OAK_2` · Effacer `BIT_NO_BATTLES` · Suite → `OaksLabOakEntersLabScript` |
| `OaksLabOakEntersLabScript` | 51–58 | Voir `OakEntryMovement` · Déplacer le PNJ · Suite → `OaksLabToggleOaksScript` |
| `OakEntryMovement` | 61–64 | PNJ ↑×3 |
| `OaksLabToggleOaksScript` | 67–79 | Masquer `TOGGLE_OAKS_LAB_OAK_2` · Montrer `TOGGLE_OAKS_LAB_OAK_1` · Suite → `OaksLabPlayerEntersLabScript` |
| `OaksLabPlayerEntersLabScript` | 82–102 | Marche imposée · Suite → `OaksLabFollowedOakScript` |
| `PlayerEntryMovementRLE` | 105–106 | Joueur ↑×8 |
| `OaksLabFollowedOakScript` | 109–126 | Activer `EVENT_FOLLOWED_OAK_INTO_LAB` · Activer `EVENT_FOLLOWED_OAK_INTO_LAB_2` · Orientation `SPRITE_FACING_UP` · Suite → `OaksLabOakChooseMonSpeechScript` |
| `OaksLabOakChooseMonSpeechScript` | 129–152 | Texte [`OaksLabRivalFedUpWithWaitingText`](OaksLab.md#oakslabrivalfedupwithwaitingtext) · Texte [`OaksLabOakChooseMonText`](OaksLab.md#oakslaboakchoosemontext) · Texte [`OaksLabRivalWhatAboutMeText`](OaksLab.md#oakslabrivalwhataboutmetext) · Texte [`OaksLabOakBePatientText`](OaksLab.md#oakslaboakbepatienttext) · Activer `EVENT_OAK_ASKED_TO_CHOOSE_MON` · Suite → `OaksLabPlayerDontGoAwayScript` |
| `OaksLabPlayerDontGoAwayScript` | 155–182 | Comparer `wYCoord` à `6` → différent : retour · Texte [`OaksLabOakDontGoAwayYetText`](OaksLab.md#oakslaboakdontgoawayyettext) · Direction `PAD_UP` · Marche imposée · Orientation `PLAYER_DIR_UP` · Suite → `OaksLabPlayerForcedToWalkBackScript` |
| `OaksLabPlayerForcedToWalkBackScript` | 185–192 | Suite → `OaksLabPlayerDontGoAwayScript` |
| `OaksLabChoseStarterScript` | 195–200 | Comparer `wPlayerStarter` à `STARTER1` → égal : `.Charmander` · Comparer à `STARTER2` → égal : `.Squirtle` · Vers `.Bulbasaur` |
| `OaksLabChoseStarterScript.Charmander` | 202–207 | Voir `.MiddleBallMovement1` · Comparer `wYCoord` à `4` → égal : `.moveBlue` · Voir `.MiddleBallMovement2` · Vers `.moveBlue` |
| `OaksLabChoseStarterScript.MiddleBallMovement1` | 210–216 | PNJ ↓×2 →×3 ↑ |
| `OaksLabChoseStarterScript.MiddleBallMovement2` | 219–223 | PNJ ↓ →×3 |
| `OaksLabChoseStarterScript.Squirtle` | 226–231 | Voir `.RightBallMovement1` · Comparer `wYCoord` à `4` → égal : `.moveBlue` · Voir `.RightBallMovement2` · Vers `.moveBlue` |
| `OaksLabChoseStarterScript.RightBallMovement1` | 234–241 | PNJ ↓×2 →×4 ↑ |
| `OaksLabChoseStarterScript.RightBallMovement2` | 244–249 | PNJ ↓ →×4 |
| `OaksLabChoseStarterScript.Bulbasaur` | 252–274 | Voir `.LeftBallMovement1` · Comparer `wXCoord` à `9` → différent : `.moveBlue` · Voir `.LeftBallMovement2` · Vers `.moveBlue` |
| `OaksLabChoseStarterScript.LeftBallMovement1` | 277–278 | PNJ ↓ → |
| `OaksLabChoseStarterScript.LeftBallMovement2` | 280–281 | PNJ → |
| `OaksLabChoseStarterScript.moveBlue` | 284–290 | Déplacer le PNJ · Suite → `OaksLabRivalChoosesStarterScript` |
| `OaksLabRivalChoosesStarterScript` | 293–310 | Orientation `SPRITE_FACING_UP` · Texte [`OaksLabRivalIllTakeThisOneText`](OaksLab.md#oakslabrivalilltakethisonetext) · Comparer `wRivalStarterBallSpriteIndex` à `OAKSLAB_CHARMANDER_POKE_BALL` → différent : `.not_charmander` · Présence de `TOGGLE_STARTER_BALL_1` · Vers `.hideBallAndContinue` |
| `OaksLabRivalChoosesStarterScript.not_charmander` | 312–315 | Comparer à `OAKSLAB_SQUIRTLE_POKE_BALL` → différent : `.not_squirtle` · Présence de `TOGGLE_STARTER_BALL_2` · Vers `.hideBallAndContinue` |
| `OaksLabRivalChoosesStarterScript.not_squirtle` | 317 | Présence de `TOGGLE_STARTER_BALL_3` |
| `OaksLabRivalChoosesStarterScript.hideBallAndContinue` | 319–341 | Orientation `SPRITE_FACING_UP` · Texte [`OaksLabRivalReceivedMonText`](OaksLab.md#oakslabrivalreceivedmontext) · Activer `EVENT_GOT_STARTER` · Suite → `OaksLabRivalChallengesPlayerScript` |
| `OaksLabRivalChallengesPlayerScript` | 344–377 | Comparer `wYCoord` à `6` → différent : retour · Orientation `PLAYER_DIR_UP` · Texte [`OaksLabRivalIllTakeYouOnText`](OaksLab.md#oakslabrivalilltakeyouontext) · Déplacer le PNJ · Suite → `OaksLabRivalStartBattleScript` |
| `OaksLabRivalStartBattleScript` | 380–391 | Duel `OPP_RIVAL1` · Comparer `wRivalStarter` à `STARTER2` → différent : `.not_squirtle` |
| `OaksLabRivalStartBattleScript.not_squirtle` | 393–396 | Comparer à `STARTER3` → différent : `.not_bulbasaur` |
| `OaksLabRivalStartBattleScript.done` | 400–416 | Texte [`_OaksLabRivalIPickedTheWrongPokemonText`](OaksLab.md#oakslabrivalipickedthewrongpokemontext) · Texte [`_OaksLabRivalAmIGreatOrWhatText`](OaksLab.md#oakslabrivalamigreatorwhattext) · Orientation `PLAYER_DIR_UP` · Suite → `OaksLabRivalEndBattleScript` |
| `OaksLabRivalEndBattleScript` | 419–437 | Orientation `PLAYER_DIR_UP` · Soigner l’équipe · Activer `EVENT_BATTLED_RIVAL_IN_OAKS_LAB` · Suite → `OaksLabRivalStartsExitScript` |
| `OaksLabRivalStartsExitScript` | 440–455 | Texte [`OaksLabRivalSmellYouLaterText`](OaksLab.md#oakslabrivalsmellyoulatertext) · Voir `.RivalExitMovement` · Déplacer le PNJ · Comparer `wXCoord` à `4` → différent : `.moveLeft` · Direction `NPC_MOVEMENT_RIGHT` · Vers `.next` |
| `OaksLabRivalStartsExitScript.moveLeft` | 457 | Direction `NPC_MOVEMENT_LEFT` |
| `OaksLabRivalStartsExitScript.next` | 459–463 | Suite → `OaksLabPlayerWatchRivalExitScript` |
| `OaksLabRivalStartsExitScript.RivalExitMovement` | 466–472 | PNJ orientation ↓×5 |
| `OaksLabPlayerWatchRivalExitScript` | 475–486 | Masquer `TOGGLE_OAKS_LAB_RIVAL` · Suite → `OaksLabNoopScript` |
| `OaksLabPlayerWatchRivalExitScript.checkRivalPosition` | 489–497 | Comparer `wNPCNumScriptedSteps` à `$5` → différent : `.turnPlayerDown` · Comparer `wXCoord` à `4` → différent : `.turnPlayerLeft` · Orientation `SPRITE_FACING_RIGHT` |
| `OaksLabPlayerWatchRivalExitScript.turnPlayerLeft` | 499–501 | Orientation `SPRITE_FACING_LEFT` |
| `OaksLabPlayerWatchRivalExitScript.turnPlayerDown` | 503–506 | Comparer à `$4` → différent : retour |
| `OaksLabRivalArrivesAtOaksRequestScript` | 511–540 | Texte [`_OaksLabRivalGrampsText`](OaksLab.md#oakslabrivalgrampstext) · Vers `OaksLabCalcRivalMovementScript` · Montrer `TOGGLE_OAKS_LAB_RIVAL` · Direction `NPC_MOVEMENT_UP` · Déplacer le PNJ · Suite → `OaksLabOakGivesPokedexScript` |
| `OaksLabRivalFaceUpOakFaceDownScript` | 543–552 | Orientation `SPRITE_FACING_UP` |
| `OaksLabOakGivesPokedexScript` | 555–626 | Vers `OaksLabRivalFaceUpOakFaceDownScript` · Texte [`_OaksLabRivalWhatDidYouCallMeForText`](OaksLab.md#oakslabrivalwhatdidyoucallmefortext) · Vers `OaksLabRivalFaceUpOakFaceDownScript` · Texte [`_OaksLabOakIHaveARequestText`](OaksLab.md#oakslaboakihavearequesttext) · Vers `OaksLabRivalFaceUpOakFaceDownScript` · Texte [`_OaksLabOakMyInventionPokedexText`](OaksLab.md#oakslaboakmyinventionpokedextext) |
| `OaksLabOakGivesPokedexScript` | 555–626 | Texte [`_OaksLabOakGotPokedexText`](OaksLab.md#oakslaboakgotpokedextext) · Masquer `TOGGLE_POKEDEX_1` · Masquer `TOGGLE_POKEDEX_2` · Vers `OaksLabRivalFaceUpOakFaceDownScript` · Texte [`_OaksLabOakThatWasMyDreamText`](OaksLab.md#oakslaboakthatwasmydreamtext) · Orientation `SPRITE_FACING_RIGHT` |
| `OaksLabOakGivesPokedexScript` | 555–626 | Texte [`_OaksLabRivalLeaveItAllToMeText`](OaksLab.md#oakslabrivalleaveitalltometext) · Activer `EVENT_GOT_POKEDEX` · Activer `EVENT_OAK_GOT_PARCEL` · Masquer `TOGGLE_LYING_OLD_MAN` · Montrer `TOGGLE_OLD_MAN` · Déplacer le PNJ |
| `OaksLabOakGivesPokedexScript` | 555–626 | Suite → `OaksLabRivalLeavesWithPokedexScript` |
| `OaksLabRivalLeavesWithPokedexScript` | 629–649 | Masquer `TOGGLE_OAKS_LAB_RIVAL` · Activer `EVENT_1ST_ROUTE22_RIVAL_BATTLE` · Effacer `EVENT_2ND_ROUTE22_RIVAL_BATTLE` · Activer `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` · Montrer `TOGGLE_ROUTE_22_RIVAL_1` · Suite → `OaksLabNoopScript` |
| `OaksLabScript_RemoveParcel.loop` | 658–665 | Comparer `hli` à `$ff` → égal : retour · Comparer à `OAKS_PARCEL` → égal : `.foundParcel` |
| `OaksLabCalcRivalMovementScript` | 675–686 | Comparer `wYCoord` à `3` → différent : `.not_below_oak` |
| `OaksLabCalcRivalMovementScript.not_below_oak` | 688–694 | Comparer à `1` → différent : `.not_above_oak` |
| `OaksLabCalcRivalMovementScript.not_above_oak` | 696–703 | Comparer `wXCoord` à `4` → différent : `.not_left_of_oak` |
| `OaksLabLoadTextPointers2Script` | 716–721 | Voir `OaksLab_TextPointers2` |
| [`OaksLabRivalText`](OaksLab.md#oakslabrivalgrampsisntaroundtext) | 767–772 | Tester `EVENT_FOLLOWED_OAK_INTO_LAB_2` → actif au départ : `.beforeChooseMon` · Texte [`_OaksLabRivalGrampsIsntAroundText`](OaksLab.md#oakslabrivalgrampsisntaroundtext) |
| `OaksLabRivalText.beforeChooseMon` | 774–778 | Tester `EVENT_GOT_STARTER` → actif au départ : `.afterChooseMon` · Texte [`_OaksLabRivalGoAheadAndChooseText`](OaksLab.md#oakslabrivalgoaheadandchoosetext) |
| `OaksLabRivalText.afterChooseMon` | 780–781 | Texte [`_OaksLabRivalMyPokemonLooksStrongerText`](OaksLab.md#oakslabrivalmypokemonlooksstrongertext) |
| `OaksLabCharmanderPokeBallText` | 798–805 | Vers `OaksLabSelectedPokeBallScript` |
| `OaksLabSquirtlePokeBallText` | 808–815 | Vers `OaksLabSelectedPokeBallScript` |
| `OaksLabSelectedPokeBallScript` | 827–837 | Tester `EVENT_GOT_STARTER` → actif au départ : `OaksLabLastMonScript` · Tester `EVENT_OAK_ASKED_TO_CHOOSE_MON` → actif au départ : `OaksLabShowPokeBallPokemonScript` · Texte [`_OaksLabThoseArePokeBallsText`](OaksLab.md#oakslabthosearepokeballstext) |
| `OaksLabShowPokeBallPokemonScript` | 844–869 | Orientation `SPRITE_FACING_DOWN` · Orientation `SPRITE_FACING_RIGHT` · Activer `BIT_NO_TEXT_DELAY` · Effacer `BIT_NO_TEXT_DELAY` · Comparer `wSpriteIndex` à `OAKSLAB_CHARMANDER_POKE_BALL` → égal : [`OaksLabYouWantCharmanderText`](OaksLab.md#oakslabyouwantcharmandertext) · Comparer à `OAKSLAB_SQUIRTLE_POKE_BALL` → égal : [`OaksLabYouWantSquirtleText`](OaksLab.md#oakslabyouwantsquirtletext) |
| [`OaksLabYouWantCharmanderText`](OaksLab.md#oakslabyouwantcharmandertext) | 872–873 | Texte [`_OaksLabYouWantCharmanderText`](OaksLab.md#oakslabyouwantcharmandertext) |
| [`OaksLabYouWantSquirtleText`](OaksLab.md#oakslabyouwantsquirtletext) | 879–880 | Texte [`_OaksLabYouWantSquirtleText`](OaksLab.md#oakslabyouwantsquirtletext) |
| [`OaksLabYouWantBulbasaurText`](OaksLab.md#oakslabyouwantbulbasaurtext) | 886–887 | Texte [`_OaksLabYouWantBulbasaurText`](OaksLab.md#oakslabyouwantbulbasaurtext) |
| `OaksLabMonChoiceMenu` | 893–908 | Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `OaksLabMonChoiceEnd` · Comparer `wSpriteIndex` à `OAKSLAB_CHARMANDER_POKE_BALL` → différent : `.not_charmander` · Présence de `TOGGLE_STARTER_BALL_1` · Vers `.continue` |
| `OaksLabMonChoiceMenu.not_charmander` | 910–913 | Comparer à `OAKSLAB_SQUIRTLE_POKE_BALL` → différent : `.not_squirtle` · Présence de `TOGGLE_STARTER_BALL_2` · Vers `.continue` |
| `OaksLabMonChoiceMenu.not_squirtle` | 915 | Présence de `TOGGLE_STARTER_BALL_3` |
| `OaksLabMonChoiceMenu.continue` | 917–937 | Texte [`_OaksLabMonEnergeticText`](OaksLab.md#oakslabmonenergetictext) · Texte [`_OaksLabReceivedMonText`](OaksLab.md#oakslabreceivedmontext) · Activer `BIT_GOT_STARTER` · Suite → `OaksLabChoseStarterScript` |
| `OaksLabLastMonScript` | 951–959 | Orientation `SPRITE_FACING_DOWN` · Texte [`_OaksLabLastMonText`](OaksLab.md#oakslablastmontext) |
| [`OaksLabOak1Text`](OaksLab.md#oakslaboak1whichpokemondoyouwanttext) | 966–976 | Tester `EVENT_PALLET_AFTER_GETTING_POKEBALLS` → actif au départ : `.already_got_poke_balls` · Compter les indicateurs · Comparer `wNumSetBits` à `2` → inférieur : `.check_for_poke_balls` · Tester `EVENT_GOT_POKEDEX` → inactif au départ : `.check_for_poke_balls` |
| `OaksLabOak1Text.already_got_poke_balls` | 978–983 | Texte [`_OaksLabOak1HowIsYourPokedexComingText`](OaksLab.md#oakslaboak1howisyourpokedexcomingtext) |
| `OaksLabOak1Text.check_for_poke_balls` | 985–999 | Vérifier le sac `POKE_BALL` → présent : `.come_see_me_sometimes` · Tester `EVENT_BEAT_ROUTE22_RIVAL_1ST_BATTLE` → actif au départ : `.give_poke_balls` · Tester `EVENT_GOT_POKEDEX` → actif au départ : `.mon_around_the_world` · Tester `EVENT_BATTLED_RIVAL_IN_OAKS_LAB` → actif au départ : `.check_got_parcel` · Tester `BIT_GOT_STARTER` → actif : `.already_got_pokemon` · Texte [`_OaksLabOak1WhichPokemonDoYouWantText`](OaksLab.md#oakslaboak1whichpokemondoyouwanttext) |
| `OaksLabOak1Text.already_got_pokemon` | 1001–1003 | Texte [`_OaksLabOak1YourPokemonCanFightText`](OaksLab.md#oakslaboak1yourpokemoncanfighttext) |
| `OaksLabOak1Text.check_got_parcel` | 1005–1010 | Vérifier le sac `OAKS_PARCEL` → présent : `.got_parcel` · Texte [`_OaksLabOak1RaiseYourYoungPokemonText`](OaksLab.md#oakslaboak1raiseyouryoungpokemontext) |
| `OaksLabOak1Text.got_parcel` | 1012–1017 | Texte [`_OaksLabOak1DeliverParcelText`](OaksLab.md#oakslaboak1deliverparceltext) + [`_OaksLabOak1ParcelThanksText`](OaksLab.md#oakslaboak1parcelthankstext) · Suite → `OaksLabRivalArrivesAtOaksRequestScript` |
| `OaksLabOak1Text.mon_around_the_world` | 1019–1021 | Texte [`_OaksLabOak1PokemonAroundTheWorldText`](OaksLab.md#oakslaboak1pokemonaroundtheworldtext) |
| `OaksLabOak1Text.give_poke_balls` | 1023–1029 | Tester puis activer `EVENT_GOT_POKEBALLS_FROM_OAK` → actif au départ : `.come_see_me_sometimes` · Proposer `POKE_BALL` × 5 · Texte [`_OaksLabOak1ReceivedPokeballsText`](OaksLab.md#oakslaboak1receivedpokeballstext) + [`_OaksLabGivePokeballsExplanationText`](OaksLab.md#oakslabgivepokeballsexplanationtext) |
| `OaksLabOak1Text.come_see_me_sometimes` | 1031–1032 | Texte [`_OaksLabOak1ComeSeeMeSometimesText`](OaksLab.md#oakslaboak1comeseemesometimestext) |
| [`OaksLabPokedexText`](OaksLab.md#oakslabpokedextext) | 1073–1076 | Texte [`_OaksLabPokedexText`](OaksLab.md#oakslabpokedextext) |
| [`OaksLabGirlText`](OaksLab.md#oakslabgirltext) | 1087–1090 | Texte [`_OaksLabGirlText`](OaksLab.md#oakslabgirltext) |
| [`OaksLabRivalFedUpWithWaitingText`](OaksLab.md#oakslabrivalfedupwithwaitingtext) | 1097–1100 | Texte [`_OaksLabRivalFedUpWithWaitingText`](OaksLab.md#oakslabrivalfedupwithwaitingtext) |
| [`OaksLabOakChooseMonText`](OaksLab.md#oakslaboakchoosemontext) | 1107–1110 | Texte [`_OaksLabOakChooseMonText`](OaksLab.md#oakslaboakchoosemontext) |
| [`OaksLabRivalWhatAboutMeText`](OaksLab.md#oakslabrivalwhataboutmetext) | 1117–1120 | Texte [`_OaksLabRivalWhatAboutMeText`](OaksLab.md#oakslabrivalwhataboutmetext) |
| [`OaksLabOakBePatientText`](OaksLab.md#oakslaboakbepatienttext) | 1127–1130 | Texte [`_OaksLabOakBePatientText`](OaksLab.md#oakslaboakbepatienttext) |
| [`OaksLabOakDontGoAwayYetText`](OaksLab.md#oakslaboakdontgoawayyettext) | 1137–1140 | Texte [`_OaksLabOakDontGoAwayYetText`](OaksLab.md#oakslaboakdontgoawayyettext) |
| [`OaksLabRivalIllTakeThisOneText`](OaksLab.md#oakslabrivalilltakethisonetext) | 1147–1150 | Texte [`_OaksLabRivalIllTakeThisOneText`](OaksLab.md#oakslabrivalilltakethisonetext) |
| [`OaksLabRivalReceivedMonText`](OaksLab.md#oakslabrivalreceivedmontext) | 1157–1160 | Texte [`_OaksLabRivalReceivedMonText`](OaksLab.md#oakslabrivalreceivedmontext) |
| [`OaksLabRivalIllTakeYouOnText`](OaksLab.md#oakslabrivalilltakeyouontext) | 1168–1171 | Texte [`_OaksLabRivalIllTakeYouOnText`](OaksLab.md#oakslabrivalilltakeyouontext) |
| [`OaksLabRivalSmellYouLaterText`](OaksLab.md#oakslabrivalsmellyoulatertext) | 1186–1189 | Texte [`_OaksLabRivalSmellYouLaterText`](OaksLab.md#oakslabrivalsmellyoulatertext) |
| [`OaksLabScientistText`](OaksLab.md#oakslabscientisttext) | 1225–1228 | Texte [`_OaksLabScientistText`](OaksLab.md#oakslabscientisttext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/OaksLab.asm` et `data/maps/headers/OaksLab.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 11 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 5, 11 | Retour dynamique (`LAST_MAP`) | 3 |
