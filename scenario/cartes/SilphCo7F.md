# SilphCo7F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 5 | `SILPHCO7F_SILPH_WORKER_M1` | Fixe, sans direction imposée | `TEXT_SILPHCO7F_SILPH_WORKER_M1` | [`SilphCo7FSilphWorkerM1Text`](SilphCo7F.md#silphco7fsilphworkerm1havethispokemontext) |
| 13, 13 | `SILPHCO7F_SILPH_WORKER_M2` | Fixe, nord | `TEXT_SILPHCO7F_SILPH_WORKER_M2` | [`SilphCo7FSilphWorkerM2Text`](SilphCo7F.md#silphco7fsilphworkerm2afterthemasterballtext) |
| 7, 10 | `SILPHCO7F_SILPH_WORKER_M3` | Fixe, sans direction imposée | `TEXT_SILPHCO7F_SILPH_WORKER_M3` | [`SilphCo7FSilphWorkerM3Text`](SilphCo7F.md#silphco7fsilphworkerm3itwouldbebadtext) |
| 10, 8 | `SILPHCO7F_SILPH_WORKER_M4` | Fixe, sans direction imposée | `TEXT_SILPHCO7F_SILPH_WORKER_M4` | [`SilphCo7FSilphWorkerM4Text`](SilphCo7F.md#silphco7fsilphworkerm4itsreallydangerousheretext) |
| 13, 1 | `SILPHCO7F_ROCKET1` · visible au départ (`TOGGLE_SILPH_CO_7F_1`) | Fixe, sud | `TEXT_SILPHCO7F_ROCKET1` | `SilphCo7FRocket1Text` |
| 2, 13 | `SILPHCO7F_SCIENTIST` · visible au départ (`TOGGLE_SILPH_CO_7F_2`) | Fixe, sud | `TEXT_SILPHCO7F_SCIENTIST` | `SilphCo7FScientistText` |
| 20, 2 | `SILPHCO7F_ROCKET2` · visible au départ (`TOGGLE_SILPH_CO_7F_3`) | Fixe, ouest | `TEXT_SILPHCO7F_ROCKET2` | `SilphCo7FRocket2Text` |
| 19, 14 | `SILPHCO7F_ROCKET3` · visible au départ (`TOGGLE_SILPH_CO_7F_4`) | Fixe, est | `TEXT_SILPHCO7F_ROCKET3` | `SilphCo7FRocket3Text` |
| 3, 7 | `SILPHCO7F_RIVAL` · visible au départ (`TOGGLE_SILPH_CO_7F_RIVAL`) | Fixe, nord | `TEXT_SILPHCO7F_RIVAL` | [`SilphCo7FRivalText`](SilphCo7F.md#silphco7frivaltext) |
| 1, 9 | `SILPHCO7F_CALCIUM` · visible au départ (`TOGGLE_SILPH_CO_7F_ITEM_1`) · objet `CALCIUM` | Fixe, sans direction imposée | `TEXT_SILPHCO7F_CALCIUM` | `PickUpItemText` |
| 24, 11 | `SILPHCO7F_TM_SWORDS_DANCE` · visible au départ (`TOGGLE_SILPH_CO_7F_ITEM_2`) · objet `TM_SWORDS_DANCE` | Fixe, sans direction imposée | `TEXT_SILPHCO7F_TM_SWORDS_DANCE` | `PickUpItemText` |

### Équipes

Niveaux et numéros dans `data/trainers/parties.asm`.
Les trois variantes de chaque duel suivent le choix initial du rival, dans l’ordre Squirtle, Bulbasaur, Charmander.

| Dresseur | Classe et numéro | Équipe et niveaux |
| --- | --- | --- |
| `SILPHCO7F_ROCKET1` | `OPP_ROCKET` 32 | Raticate 26, Arbok 26, Koffing 26, Golbat 26 |
| `SILPHCO7F_SCIENTIST` | `OPP_SCIENTIST` 8 | Electrode 29, Muk 29 |
| `SILPHCO7F_ROCKET2` | `OPP_ROCKET` 33 | Cubone 29, Cubone 29 |
| `SILPHCO7F_ROCKET3` | `OPP_ROCKET` 34 | Sandshrew 29, Sandslash 29 |
| `SILPHCO7F_RIVAL` | `OPP_RIVAL2` 7 | Pidgeot 37, Growlithe 38, Exeggcute 35, Alakazam 35, Blastoise 40 |
| `SILPHCO7F_RIVAL` | `OPP_RIVAL2` 8 | Pidgeot 37, Gyarados 38, Growlithe 35, Alakazam 35, Venusaur 40 |
| `SILPHCO7F_RIVAL` | `OPP_RIVAL2` 9 | Pidgeot 37, Exeggcute 38, Gyarados 35, Alakazam 35, Charizard 40 |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `SILPHCO7F_ROCKET1` | 2 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_0` | [`SilphCo7FRocket1BattleText`](SilphCo7F.md#silphco7frocket1battletext) | [`SilphCo7FRocket1EndBattleText`](SilphCo7F.md#silphco7frocket1endbattletext) | [`SilphCo7FRocket1AfterBattleText`](SilphCo7F.md#silphco7frocket1afterbattletext) |
| `SILPHCO7F_SCIENTIST` | 3 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_1` | [`SilphCo7FScientistBattleText`](SilphCo7F.md#silphco7fscientistbattletext) | [`SilphCo7FScientistEndBattleText`](SilphCo7F.md#silphco7fscientistendbattletext) | [`SilphCo7FScientistAfterBattleText`](SilphCo7F.md#silphco7fscientistafterbattletext) |
| `SILPHCO7F_ROCKET2` | 3 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_2` | [`SilphCo7FRocket2BattleText`](SilphCo7F.md#silphco7frocket2battletext) | [`SilphCo7FRocket2EndBattleText`](SilphCo7F.md#silphco7frocket2endbattletext) | [`SilphCo7FRocket2AfterBattleText`](SilphCo7F.md#silphco7frocket2afterbattletext) |
| `SILPHCO7F_ROCKET3` | 4 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_3` | [`SilphCo7FRocket3BattleText`](SilphCo7F.md#silphco7frocket3battletext) | [`SilphCo7FRocket3EndBattleText`](SilphCo7F.md#silphco7frocket3endbattletext) | [`SilphCo7FRocket3AfterBattleText`](SilphCo7F.md#silphco7frocket3afterbattletext) |

## Conditions et déroulement

### `scripts/SilphCo7F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `SilphCo7F_Script` | 2–9 | Vers `SilphCo7F_GateCallbackScript` |
| `SilphCo7F_GateCallbackScript` | 12–26 | Voir `.GateCoordinates` · Vers `SilphCo7F_SetCardKeyDoorYScript` · Vers `SilphCo7F_UnlockedDoorEventScript` · Tester `EVENT_SILPH_CO_7_UNLOCKED_DOOR1` → actif au départ : `.unlock_door1` · Modifier le décor |
| `SilphCo7F_GateCallbackScript.unlock_door1` | 28–35 | Tester `EVENT_SILPH_CO_7_UNLOCKED_DOOR2` → actif au départ : `.unlock_door2` · Modifier le décor |
| `SilphCo7F_GateCallbackScript.unlock_door2` | 37–42 | Tester `EVENT_SILPH_CO_7_UNLOCKED_DOOR3` → actif au départ : retour · Modifier le décor |
| `SilphCo7F_GateCallbackScript.GateCoordinates` | 45–48 | Cases (5, 3), (10, 2), (10, 6) |
| `SilphCo7F_SetCardKeyDoorYScript.loop_check_doors` | 61–71 | Comparer `hli` à `$ff` → égal : `.exit_loop` · Vers `.loop_check_doors` |
| `SilphCo7F_UnlockedDoorEventScript` | 87–94 | Comparer à `$1` → différent : `.unlock_door1` · Activer `EVENT_SILPH_CO_7_UNLOCKED_DOOR1` |
| `SilphCo7F_UnlockedDoorEventScript.unlock_door1` | 96–99 | Comparer à `$2` → différent : `.unlock_door2` · Activer `EVENT_SILPH_CO_7_UNLOCKED_DOOR2` |
| `SilphCo7F_UnlockedDoorEventScript.unlock_door2` | 101–102 | Activer `EVENT_SILPH_CO_7_UNLOCKED_DOOR3` |
| `SilphCo7FDefaultScript` | 123–151 | Tester `EVENT_BEAT_SILPH_CO_RIVAL` → actif au départ : `CheckFightingMapTrainers` · Voir `.RivalEncounterCoordinates` · Tester la position → hors zone : `CheckFightingMapTrainers` · Orientation `PLAYER_DIR_DOWN` · Texte [`SilphCo7FRivalText`](SilphCo7F.md#silphco7frivaltext) · Comparer à `1` → égal : `.full_rival_movement` |
| `SilphCo7FDefaultScript.full_rival_movement` | 153–157 | Déplacer le PNJ · Suite → `SilphCo7FRivalStartBattleScript` · Vers `SilphCo7FSetCurScript` |
| `SilphCo7FDefaultScript.RivalEncounterCoordinates` | 160–162 | Cases (3, 2), (3, 3) |
| `SilphCo7FDefaultScript.RivalMovementUp` | 165–169 | PNJ ↑×4 |
| `SilphCo7FRivalStartBattleScript` | 172–193 | Texte [`_SilphCo7FRivalWaitedHereText`](SilphCo7F.md#silphco7frivalwaitedheretext) · Texte [`_SilphCo7FRivalDefeatedText`](SilphCo7F.md#silphco7frivaldefeatedtext) · Texte [`_SilphCo7FRivalVictoryText`](SilphCo7F.md#silphco7frivalvictorytext) · Duel `OPP_RIVAL2` · Comparer `wRivalStarter` à `STARTER2` → différent : `.not_starter_2` · Vers `.set_trainer_no` |
| `SilphCo7FRivalStartBattleScript.not_starter_2` | 195–198 | Comparer à `STARTER3` → différent : `.no_starter_3` · Vers `.set_trainer_no` |
| `SilphCo7FRivalStartBattleScript.set_trainer_no` | 202–204 | Suite → `SilphCo7FRivalAfterBattleScript` · Vers `SilphCo7FSetCurScript` |
| `SilphCo7FRivalAfterBattleScript` | 207–231 | Comparer `wIsInBattle` à `LOST_BATTLE` → égal : `SilphCo7FSetDefaultScript` · Activer `EVENT_BEAT_SILPH_CO_RIVAL` · Orientation `PLAYER_DIR_DOWN` · Orientation `SPRITE_FACING_UP` · Texte [`_SilphCo7FRivalGoodLuckToYouText`](SilphCo7F.md#silphco7frivalgoodlucktoyoutext) · Voir `.RivalWalkAroundPlayerMovement` |
| `SilphCo7FRivalAfterBattleScript` | 207–231 | Comparer `wSavedCoordIndex` à `1` → différent : `.walk_around_player` · Voir `.RivalExitRightMovement` |
| `SilphCo7FRivalAfterBattleScript.walk_around_player` | 233–237 | Déplacer le PNJ · Suite → `SilphCo7FRivalExitScript` · Vers `SilphCo7FSetCurScript` |
| `SilphCo7FRivalAfterBattleScript.RivalExitRightMovement` | 240–242 | PNJ →×2 |
| `SilphCo7FRivalAfterBattleScript.RivalWalkAroundPlayerMovement` | 245–252 | PNJ ← ↑×2 →×3 ↓ |
| `SilphCo7FRivalExitScript` | 255–264 | Masquer `TOGGLE_SILPH_CO_7F_RIVAL` · Vers `SilphCo7FSetCurScript` |
| `SilphCo7TrainerHeader0` | 287 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_0` · portée 2 · ouverture, fin, après combat → [`_SilphCo7FRocket1BattleText`](SilphCo7F.md#silphco7frocket1battletext) / [`_SilphCo7FRocket1EndBattleText`](SilphCo7F.md#silphco7frocket1endbattletext) / [`_SilphCo7FRocket1AfterBattleText`](SilphCo7F.md#silphco7frocket1afterbattletext) |
| `SilphCo7TrainerHeader1` | 289 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_1` · portée 3 · ouverture, fin, après combat → [`_SilphCo7FScientistBattleText`](SilphCo7F.md#silphco7fscientistbattletext) / [`_SilphCo7FScientistEndBattleText`](SilphCo7F.md#silphco7fscientistendbattletext) / [`_SilphCo7FScientistAfterBattleText`](SilphCo7F.md#silphco7fscientistafterbattletext) |
| `SilphCo7TrainerHeader2` | 291 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_2` · portée 3 · ouverture, fin, après combat → [`_SilphCo7FRocket2BattleText`](SilphCo7F.md#silphco7frocket2battletext) / [`_SilphCo7FRocket2EndBattleText`](SilphCo7F.md#silphco7frocket2endbattletext) / [`_SilphCo7FRocket2AfterBattleText`](SilphCo7F.md#silphco7frocket2afterbattletext) |
| `SilphCo7TrainerHeader3` | 293–294 | `EVENT_BEAT_SILPH_CO_7F_TRAINER_3` · portée 4 · ouverture, fin, après combat → [`_SilphCo7FRocket3BattleText`](SilphCo7F.md#silphco7frocket3battletext) / [`_SilphCo7FRocket3EndBattleText`](SilphCo7F.md#silphco7frocket3endbattletext) / [`_SilphCo7FRocket3AfterBattleText`](SilphCo7F.md#silphco7frocket3afterbattletext) |
| [`SilphCo7FSilphWorkerM1Text`](SilphCo7F.md#silphco7fsilphworkerm1havethispokemontext) | 298–306 | Tester `BIT_GOT_LAPRAS` → inactif : `.give_lapras` · Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` → actif au départ : `.saved_silph` · Texte [`_SilphCo7FSilphWorkerM1IsOurPresidentOkText`](SilphCo7F.md#silphco7fsilphworkerm1isourpresidentoktext) |
| `SilphCo7FSilphWorkerM1Text.give_lapras` | 308–321 | Texte [`_SilphCo7FSilphWorkerM1HaveThisPokemonText`](SilphCo7F.md#silphco7fsilphworkerm1havethispokemontext) · Proposer `LAPRAS` niv. 15 · Si zéro → `WaitForTextScrollButtonPress` · Texte [`_SilphCo7FSilphWorkerM1LaprasDescriptionText`](SilphCo7F.md#silphco7fsilphworkerm1laprasdescriptiontext) · Activer `BIT_GOT_LAPRAS` |
| `SilphCo7FSilphWorkerM1Text.saved_silph` | 323–324 | Texte [`_SilphCo7FSilphWorkerM1SavedText`](SilphCo7F.md#silphco7fsilphworkerm1savedtext) |
| [`SilphCo7FSilphWorkerM2Text`](SilphCo7F.md#silphco7fsilphworkerm2afterthemasterballtext) | 345–350 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` → actif au départ : `.saved_silph` · Texte [`_SilphCo7FSilphWorkerM2AfterTheMasterBallText`](SilphCo7F.md#silphco7fsilphworkerm2afterthemasterballtext) |
| `SilphCo7FSilphWorkerM2Text.saved_silph` | 352–353 | Texte [`_SilphCo7FSilphWorkerM2CancelledMasterBallText`](SilphCo7F.md#silphco7fsilphworkerm2cancelledmasterballtext) |
| [`SilphCo7FSilphWorkerM3Text`](SilphCo7F.md#silphco7fsilphworkerm3itwouldbebadtext) | 366–371 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` → actif au départ : `.saved_silph` · Texte [`_SilphCo7FSilphWorkerM3ItWouldBeBadText`](SilphCo7F.md#silphco7fsilphworkerm3itwouldbebadtext) |
| `SilphCo7FSilphWorkerM3Text.saved_silph` | 373–374 | Texte [`_SilphCo7FSilphWorkerM3YouChasedOffTeamRocketText`](SilphCo7F.md#silphco7fsilphworkerm3youchasedoffteamrockettext) |
| [`SilphCo7FSilphWorkerM4Text`](SilphCo7F.md#silphco7fsilphworkerm4itsreallydangerousheretext) | 387–392 | Tester `EVENT_BEAT_SILPH_CO_GIOVANNI` → actif au départ : `.saved_silph` · Texte [`_SilphCo7FSilphWorkerM4ItsReallyDangerousHereText`](SilphCo7F.md#silphco7fsilphworkerm4itsreallydangerousheretext) |
| `SilphCo7FSilphWorkerM4Text.saved_silph` | 394–395 | Texte [`_SilphCo7FSilphWorkerM4SafeAtLastText`](SilphCo7F.md#silphco7fsilphworkerm4safeatlasttext) |
| [`SilphCo7FRivalText`](SilphCo7F.md#silphco7frivaltext) | 480–483 | Texte [`_SilphCo7FRivalText`](SilphCo7F.md#silphco7frivaltext) |

## Dialogues anglais

### SilphCo7FSilphWorkerM1HaveThisPokemonText

`_SilphCo7FSilphWorkerM1HaveThisPokemonText` · [text/SilphCo7F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L1) · `SilphCo7FSilphWorkerM1Text.HaveThisPokemonText`

~~~text
Oh! Hi! You're
not a ROCKET! You
came to save us?
Why, thank you!

I want you to
have this POKéMON
for saving us.
~~~

### SilphCo7FSilphWorkerM1LaprasDescriptionText

`_SilphCo7FSilphWorkerM1LaprasDescriptionText` · [text/SilphCo7F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L12) · `SilphCo7FSilphWorkerM1Text.LaprasDescriptionText`

~~~text
It's LAPRAS. It's
very intelligent.

We kept it in our
lab, but it will
be much better
off with you!

I think you will
be a good trainer
for LAPRAS!

It's a good
swimmer. It'll
give you a lift!
~~~

### SilphCo7FSilphWorkerM1IsOurPresidentOkText

`_SilphCo7FSilphWorkerM1IsOurPresidentOkText` · [text/SilphCo7F.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L30) · `SilphCo7FSilphWorkerM1Text.IsOurPresidentOkText`

~~~text
TEAM ROCKET's
BOSS went to the
boardroom! Is our
PRESIDENT OK?
~~~

### SilphCo7FSilphWorkerM1SavedText

`_SilphCo7FSilphWorkerM1SavedText` · [text/SilphCo7F.asm:37](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L37) · `SilphCo7FSilphWorkerM1Text.SavedText`

~~~text
Saved at last!
Thank you!
~~~

### SilphCo7FSilphWorkerM2AfterTheMasterBallText

`_SilphCo7FSilphWorkerM2AfterTheMasterBallText` · [text/SilphCo7F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L42) · `SilphCo7FSilphWorkerM2Text.AfterTheMasterBallText`

~~~text
TEAM ROCKET was
after the MASTER
BALL which will
catch any POKéMON!
~~~

### SilphCo7FSilphWorkerM2CancelledMasterBallText

`_SilphCo7FSilphWorkerM2CancelledMasterBallText` · [text/SilphCo7F.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L49) · `SilphCo7FSilphWorkerM2Text.CancelledTheMasterBallText`

~~~text
We canceled the
MASTER BALL
project because
of TEAM ROCKET.
~~~

### SilphCo7FSilphWorkerM3ItWouldBeBadText

`_SilphCo7FSilphWorkerM3ItWouldBeBadText` · [text/SilphCo7F.asm:56](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L56) · `SilphCo7FSilphWorkerM3Text.ItWouldBeBadText`

~~~text
It would be bad
if TEAM ROCKET
took over SILPH
or our POKéMON!
~~~

### SilphCo7FSilphWorkerM3YouChasedOffTeamRocketText

`_SilphCo7FSilphWorkerM3YouChasedOffTeamRocketText` · [text/SilphCo7F.asm:63](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L63) · `SilphCo7FSilphWorkerM3Text.YouChasedOffTeamRocketText`

~~~text
Wow! You chased
off TEAM ROCKET
all by yourself?
~~~

### SilphCo7FSilphWorkerM4ItsReallyDangerousHereText

`_SilphCo7FSilphWorkerM4ItsReallyDangerousHereText` · [text/SilphCo7F.asm:69](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L69) · `SilphCo7FSilphWorkerM4Text.ItsReallyDangerousHereText`

~~~text
You! It's really
dangerous here!
You came to save
me? You can't!
~~~

### SilphCo7FSilphWorkerM4SafeAtLastText

`_SilphCo7FSilphWorkerM4SafeAtLastText` · [text/SilphCo7F.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L76) · `SilphCo7FSilphWorkerM4Text.SafeAtLastText`

~~~text
Safe at last!
Oh thank you!
~~~

### SilphCo7FRocket1BattleText

`_SilphCo7FRocket1BattleText` · [text/SilphCo7F.asm:81](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L81) · `SilphCo7FRocket1BattleText`

~~~text
Oh ho! I smell a
little rat!
~~~

### SilphCo7FRocket1EndBattleText

`_SilphCo7FRocket1EndBattleText` · [text/SilphCo7F.asm:86](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L86) · `SilphCo7FRocket1EndBattleText`

~~~text
Lights
out!
~~~

### SilphCo7FRocket1AfterBattleText

`_SilphCo7FRocket1AfterBattleText` · [text/SilphCo7F.asm:91](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L91) · `SilphCo7FRocket1AfterBattleText`

~~~text
You won't find my
BOSS by just
scurrying around!
~~~

### SilphCo7FScientistBattleText

`_SilphCo7FScientistBattleText` · [text/SilphCo7F.asm:97](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L97) · `SilphCo7FScientistBattleText`

~~~text
Heheh!

You mistook me for
a SILPH worker?
~~~

### SilphCo7FScientistEndBattleText

`_SilphCo7FScientistEndBattleText` · [text/SilphCo7F.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L104) · `SilphCo7FScientistEndBattleText`

~~~text
I'm
done!
~~~

### SilphCo7FScientistAfterBattleText

`_SilphCo7FScientistAfterBattleText` · [text/SilphCo7F.asm:109](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L109) · `SilphCo7FScientistAfterBattleText`

~~~text
Despite your age,
you are a skilled
trainer!
~~~

### SilphCo7FRocket2BattleText

`_SilphCo7FRocket2BattleText` · [text/SilphCo7F.asm:115](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L115) · `SilphCo7FRocket2BattleText`

~~~text
I am one of the 4
ROCKET BROTHERS!
~~~

### SilphCo7FRocket2EndBattleText

`_SilphCo7FRocket2EndBattleText` · [text/SilphCo7F.asm:120](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L120) · `SilphCo7FRocket2EndBattleText`

~~~text
Aack!
Brothers, I lost!
~~~

### SilphCo7FRocket2AfterBattleText

`_SilphCo7FRocket2AfterBattleText` · [text/SilphCo7F.asm:125](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L125) · `SilphCo7FRocket2AfterBattleText`

~~~text
Doesn't matter.
My brothers will
repay the favor!
~~~

### SilphCo7FRocket3BattleText

`_SilphCo7FRocket3BattleText` · [text/SilphCo7F.asm:131](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L131) · `SilphCo7FRocket3BattleText`

~~~text
A child intruder?
That must be you!
~~~

### SilphCo7FRocket3EndBattleText

`_SilphCo7FRocket3EndBattleText` · [text/SilphCo7F.asm:136](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L136) · `SilphCo7FRocket3EndBattleText`

~~~text
Fine!
I lost!
~~~

### SilphCo7FRocket3AfterBattleText

`_SilphCo7FRocket3AfterBattleText` · [text/SilphCo7F.asm:141](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L141) · `SilphCo7FRocket3AfterBattleText`

~~~text
Go on home
before my BOSS
gets ticked off!
~~~

### SilphCo7FRivalText

`_SilphCo7FRivalText` · [text/SilphCo7F.asm:147](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L147) · `SilphCo7FRivalText.Text`

~~~text
<RIVAL>: What
kept you <PLAYER>?
~~~

### SilphCo7FRivalWaitedHereText

`_SilphCo7FRivalWaitedHereText` · [text/SilphCo7F.asm:152](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L152) · `SilphCo7FRivalWaitedHereText`

~~~text
<RIVAL>: Hahaha!
I thought you'd
turn up if I
waited here!

I guess TEAM
ROCKET slowed you
down! Not that I
care!

I saw you in
SAFFRON, so I
decided to see if
you got better!
~~~

### SilphCo7FRivalDefeatedText

`_SilphCo7FRivalDefeatedText` · [text/SilphCo7F.asm:169](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L169) · `SilphCo7FRivalDefeatedText`

~~~text
Oh ho!
So, you are ready
for BOSS ROCKET!
~~~

### SilphCo7FRivalVictoryText

`_SilphCo7FRivalVictoryText` · [text/SilphCo7F.asm:175](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L175) · `SilphCo7FRivalVictoryText`

~~~text
<RIVAL>: How can
I put this?

You're not good
enough to play
with us big boys!
~~~

### SilphCo7FRivalGoodLuckToYouText

`_SilphCo7FRivalGoodLuckToYouText` · [text/SilphCo7F.asm:184](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SilphCo7F.asm#L184) · `SilphCo7FRivalGoodLuckToYouText`

~~~text
Well, <PLAYER>!

I'm moving on up
and ahead!

By checking my
POKéDEX, I'm
starting to see
what's strong and
how they evolve!

I'm going to the
POKéMON LEAGUE
to boot out the
ELITE FOUR!

I'll become the
world's most
powerful trainer!

<PLAYER>, well
good luck to you!
Don't sweat it!
Smell ya!
~~~

## Accès et passages

Sources · `data/maps/objects/SilphCo7F.asm` et `data/maps/headers/SilphCo7F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 16, 0 | [SilphCo8F](SilphCo8F.md) | 2 |
| 2 | 22, 0 | [SilphCo6F](SilphCo6F.md) | 1 |
| 3 | 18, 0 | [SilphCoElevator](SilphCoElevator.md) | 1 |
| 4 | 5, 7 | [SilphCo11F](SilphCo11F.md) | 4 |
| 5 | 5, 3 | [SilphCo3F](SilphCo3F.md) | 9 |
| 6 | 21, 15 | [SilphCo5F](SilphCo5F.md) | 4 |
