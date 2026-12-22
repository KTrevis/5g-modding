# MtMoonB2F

[Routes 3 and 4](../mt-moon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_FoundItemText`](text_1.md#founditemtext) · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 12, 8 | `MTMOONB2F_SUPER_NERD` | Stationary, facing east | `TEXT_MTMOONB2F_SUPER_NERD` | `MtMoonB2FSuperNerdText` |
| 11, 16 | `MTMOONB2F_ROCKET1` | Stationary, facing south | `TEXT_MTMOONB2F_ROCKET1` | `MtMoonB2FRocket1Text` |
| 15, 22 | `MTMOONB2F_ROCKET2` | Stationary, facing south | `TEXT_MTMOONB2F_ROCKET2` | `MtMoonB2FRocket2Text` |
| 29, 11 | `MTMOONB2F_ROCKET3` | Stationary, facing north | `TEXT_MTMOONB2F_ROCKET3` | `MtMoonB2FRocket3Text` |
| 29, 17 | `MTMOONB2F_ROCKET4` | Stationary, facing west | `TEXT_MTMOONB2F_ROCKET4` | `MtMoonB2FRocket4Text` |
| 12, 6 | `MTMOONB2F_DOME_FOSSIL` · initially visible (`TOGGLE_MT_MOON_B2F_FOSSIL_1`) | Stationary, any direction | `TEXT_MTMOONB2F_DOME_FOSSIL` | [`MtMoonB2FDomeFossilText`](MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext) |
| 13, 6 | `MTMOONB2F_HELIX_FOSSIL` · initially visible (`TOGGLE_MT_MOON_B2F_FOSSIL_2`) | Stationary, any direction | `TEXT_MTMOONB2F_HELIX_FOSSIL` | [`MtMoonB2FHelixFossilText`](MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext) |
| 25, 21 | `MTMOONB2F_HP_UP` · initially visible (`TOGGLE_MT_MOON_B2F_ITEM_1`) · item `HP_UP` | Stationary, any direction | `TEXT_MTMOONB2F_HP_UP` | `PickUpItemText` |
| 29, 5 | `MTMOONB2F_TM_MEGA_PUNCH` · initially visible (`TOGGLE_MT_MOON_B2F_ITEM_2`) · item `TM_MEGA_PUNCH` | Stationary, any direction | `TEXT_MTMOONB2F_TM_MEGA_PUNCH` | `PickUpItemText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `MTMOONB2F_SUPER_NERD` | `OPP_SUPER_NERD` 2 | Grimer 12, Voltorb 12, Koffing 12 |
| `MTMOONB2F_ROCKET1` | `OPP_ROCKET` 1 | Rattata 13, Zubat 13 |
| `MTMOONB2F_ROCKET2` | `OPP_ROCKET` 2 | Sandshrew 11, Rattata 11, Zubat 11 |
| `MTMOONB2F_ROCKET3` | `OPP_ROCKET` 3 | Zubat 12, Ekans 12 |
| `MTMOONB2F_ROCKET4` | `OPP_ROCKET` 4 | Raticate 16 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `MTMOONB2F_ROCKET1` | 4 | `EVENT_BEAT_MT_MOON_3_TRAINER_0` | [`MtMoonB2FRocket1BattleText`](MtMoonB2F.md#mtmoonb2frocket1battletext) | [`MtMoonB2FRocket1EndBattleText`](MtMoonB2F.md#mtmoonb2frocket1endbattletext) | [`MtMoonB2FRocket1AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket1afterbattletext) |
| `MTMOONB2F_ROCKET2` | 4 | `EVENT_BEAT_MT_MOON_3_TRAINER_1` | [`MtMoonB2FRocket2BattleText`](MtMoonB2F.md#mtmoonb2frocket2battletext) | [`MtMoonB2FRocket2EndBattleText`](MtMoonB2F.md#mtmoonb2frocket2endbattletext) | [`MtMoonB2FRocket2AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket2afterbattletext) |
| `MTMOONB2F_ROCKET3` | 4 | `EVENT_BEAT_MT_MOON_3_TRAINER_2` | [`MtMoonB2FRocket3BattleText`](MtMoonB2F.md#mtmoonb2frocket3battletext) | [`MtMoonB2FRocket3EndBattleText`](MtMoonB2F.md#mtmoonb2frocket3endbattletext) | [`MtMoonB2FRocket3AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket3afterbattletext) |
| `MTMOONB2F_ROCKET4` | 4 | `EVENT_BEAT_MT_MOON_3_TRAINER_3` | [`MtMoonB2FRocket4BattleText`](MtMoonB2F.md#mtmoonb2frocket4battletext) | [`MtMoonB2FRocket4EndBattleText`](MtMoonB2F.md#mtmoonb2frocket4endbattletext) | [`MtMoonB2FRocket4AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket4afterbattletext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 18, 12 | `HiddenItems` | `MOON_STONE` |
| 33, 9 | `HiddenItems` | `ETHER` |

## Conditions and sequence

### `scripts/MtMoonB2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `MtMoonB2F_Script` | 2–15 | Check `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD` → inactive at departure: return · See `MtMoonB2FFossilAreaCoords` · Test Position → Off-area: `.enable_battles` · Set `BIT_NO_BATTLES` |
| `MtMoonB2F_Script.enable_battles` | 17–19 | Clear `BIT_NO_BATTLES` |
| `MtMoonB2FFossilAreaCoords` | 22–38 | Boxes (11, 5), (12, 5), (13, 5), (14, 5), (11, 6), (12, 6), (13, 6), (14, 6), (11, 7), (12, 7), (13, 7), (14, 7), (11, 8), (12, 8), (13, 8), (14, 8) |
| `MtMoonB2FDefaultScript` | 57–69 | Check `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD` → initially set: `MtMoonB2FCheckGotAFossil` · Compare `wYCoord` to `8` → different: `MtMoonB2FCheckGotAFossil` · Compare `wXCoord` to `13` → different: `MtMoonB2FCheckGotAFossil` · Text `MtMoonB2FSuperNerdText` |
| `MtMoonB2FCheckGotAFossil` | 72–74 | Check `EVENT_GOT_DOME_FOSSIL` or `EVENT_GOT_HELIX_FOSSIL` → None: `CheckFightingMapTrainers` |
| `MtMoonB2FDefeatedSuperNerdScript` | 77–88 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `MtMoonB2FResetScripts` · Set `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD` · Next → `MtMoonB2FDefaultScript` |
| `MtMoonB2FMoveSuperNerdScript` | 91–101 | See `MtMoonB2FPlayerNearDomeFossilCoords` · Test Position → on the area: `.player_near_dome_fossil` · See `MtMoonB2FPlayerNearHelixFossilCoords` · Test Position → Off-area: `CheckFightingMapTrainers` · See `MtMoonB2FSuperNerdMoveUpMovementData` · To `.continue` |
| `MtMoonB2FMoveSuperNerdScript.player_near_dome_fossil` | 103 | See `MtMoonB2FSuperNerdMoveRightMovementData` |
| `MtMoonB2FMoveSuperNerdScript.continue` | 105–111 | Move NPC · Next → `MtMoonB2FSuperNerdTakesOtherFossilScript` |
| `MtMoonB2FPlayerNearDomeFossilCoords` | 114–117 | Boxes (12, 7), (11, 6), (12, 5) |
| `MtMoonB2FPlayerNearHelixFossilCoords` | 120–123 | Boxes (13, 7), (14, 6), (14, 5) |
| `MtMoonB2FSuperNerdMoveRightMovementData` | 126 | PNJ → |
| `MtMoonB2FSuperNerdMoveUpMovementData` | 128–129 | PNJ ↑ |
| `MtMoonB2FSuperNerdTakesOtherFossilScript` | 132–145 | Text [`_MtMoonB2FSuperNerdThenThisIsMineText`](MtMoonB2F.md#mtmoonb2fsupernerdthenthisisminetext) · Check `EVENT_GOT_DOME_FOSSIL` → initially clear: `.got_dome_fossil` · Presence of `TOGGLE_MT_MOON_B2F_FOSSIL_2` · To `.continue` |
| `MtMoonB2FSuperNerdTakesOtherFossilScript.got_dome_fossil` | 147 | Presence of `TOGGLE_MT_MOON_B2F_FOSSIL_1` |
| `MtMoonB2FSuperNerdTakesOtherFossilScript.continue` | 149–156 | Next → `MtMoonB2FDefaultScript` |
| `MtMoon3TrainerHeader0` | 174 | `EVENT_BEAT_MT_MOON_3_TRAINER_0` · range 4 · opening, defeat, after battle → [`_MtMoonB2FRocket1BattleText`](MtMoonB2F.md#mtmoonb2frocket1battletext) / [`_MtMoonB2FRocket1EndBattleText`](MtMoonB2F.md#mtmoonb2frocket1endbattletext) / [`_MtMoonB2FRocket1AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket1afterbattletext) |
| `MtMoon3TrainerHeader1` | 176 | `EVENT_BEAT_MT_MOON_3_TRAINER_1` · range 4 · opening, defeat, after battle → [`_MtMoonB2FRocket2BattleText`](MtMoonB2F.md#mtmoonb2frocket2battletext) / [`_MtMoonB2FRocket2EndBattleText`](MtMoonB2F.md#mtmoonb2frocket2endbattletext) / [`_MtMoonB2FRocket2AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket2afterbattletext) |
| `MtMoon3TrainerHeader2` | 178 | `EVENT_BEAT_MT_MOON_3_TRAINER_2` · range 4 · opening, defeat, after battle → [`_MtMoonB2FRocket3BattleText`](MtMoonB2F.md#mtmoonb2frocket3battletext) / [`_MtMoonB2FRocket3EndBattleText`](MtMoonB2F.md#mtmoonb2frocket3endbattletext) / [`_MtMoonB2FRocket3AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket3afterbattletext) |
| `MtMoon3TrainerHeader3` | 180–181 | `EVENT_BEAT_MT_MOON_3_TRAINER_3` · range 4 · opening, defeat, after battle → [`_MtMoonB2FRocket4BattleText`](MtMoonB2F.md#mtmoonb2frocket4battletext) / [`_MtMoonB2FRocket4EndBattleText`](MtMoonB2F.md#mtmoonb2frocket4endbattletext) / [`_MtMoonB2FRocket4AfterBattleText`](MtMoonB2F.md#mtmoonb2frocket4afterbattletext) |
| `MtMoonB2FSuperNerdText` | 184–191 | Check `EVENT_BEAT_MT_MOON_EXIT_SUPER_NERD` → initially clear: `.beat_super_nerd` · Check `EVENT_GOT_DOME_FOSSIL` or `EVENT_GOT_HELIX_FOSSIL` → at least one: `.got_a_fossil` · Text [`_MtMoonB2fSuperNerdEachTakeOneText`](MtMoonB2F.md#mtmoonb2fsupernerdeachtakeonetext) |
| `MtMoonB2FSuperNerdText.beat_super_nerd` | 193–208 | Text [`_MtMoonB2FSuperNerdTheyreBothMineText`](MtMoonB2F.md#mtmoonb2fsupernerdtheyrebothminetext) · Text [`_MtMoonB2FSuperNerdOkIllShareText`](MtMoonB2F.md#mtmoonb2fsupernerdokillsharetext) · Engage in the fight · Next → `MtMoonB2FDefeatedSuperNerdScript` |
| `MtMoonB2FSuperNerdText.got_a_fossil` | 210–211 | Text [`_MtMoonB2FSuperNerdTheresAPokemonLabText`](MtMoonB2F.md#mtmoonb2fsupernerdtheresapokemonlabtext) |
| [`MtMoonB2FDomeFossilText`](MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext) | 240–259 | Text [`_MtMoonB2FDomeFossilYouWantText`](MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.done` · Offer `DOME_FOSSIL` × 1 → failure: [`MtMoonB2FYouHaveNoRoomText`](MtMoonB2F.md#mtmoonb2fyouhavenoroomtext) · Hide `TOGGLE_MT_MOON_B2F_FOSSIL_1` |
| [`MtMoonB2FDomeFossilText`](MtMoonB2F.md#mtmoonb2fdomefossilyouwanttext) | 240–259 | Set `EVENT_GOT_DOME_FOSSIL` · Next → `MtMoonB2FMoveSuperNerdScript` |
| [`MtMoonB2FHelixFossilText`](MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext) | 268–287 | Text [`_MtMoonB2FHelixFossilYouWantText`](MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.done` · Offer `HELIX_FOSSIL` × 1 → failure: [`MtMoonB2FYouHaveNoRoomText`](MtMoonB2F.md#mtmoonb2fyouhavenoroomtext) · Hide `TOGGLE_MT_MOON_B2F_FOSSIL_2` |
| [`MtMoonB2FHelixFossilText`](MtMoonB2F.md#mtmoonb2fhelixfossilyouwanttext) | 268–287 | Set `EVENT_GOT_HELIX_FOSSIL` · Next → `MtMoonB2FMoveSuperNerdScript` |
| [`MtMoonB2FReceivedFossilText`](MtMoonB2F.md#mtmoonb2freceivedfossiltext) | 296–297 | Text [`_MtMoonB2FReceivedFossilText`](MtMoonB2F.md#mtmoonb2freceivedfossiltext) |
| [`MtMoonB2FYouHaveNoRoomText`](MtMoonB2F.md#mtmoonb2fyouhavenoroomtext) | 306–308 | Text [`_MtMoonB2FYouHaveNoRoomText`](MtMoonB2F.md#mtmoonb2fyouhavenoroomtext) |

## English dialogue

### MtMoonB2FDomeFossilYouWantText

`_MtMoonB2FDomeFossilYouWantText` · [text/MtMoonB2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L1) · `MtMoonB2FDomeFossilText.YouWantText`

~~~text
You want the
DOME FOSSIL?
~~~

### MtMoonB2FHelixFossilYouWantText

`_MtMoonB2FHelixFossilYouWantText` · [text/MtMoonB2F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L6) · `MtMoonB2FHelixFossilText.YouWantText`

~~~text
You want the
HELIX FOSSIL?
~~~

### MtMoonB2FReceivedFossilText

`_MtMoonB2FReceivedFossilText` · [text/MtMoonB2F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L11) · `MtMoonB2FReceivedFossilText.Text`

~~~text
<PLAYER> got the
<wStringBuffer>!
~~~

### MtMoonB2FYouHaveNoRoomText

`_MtMoonB2FYouHaveNoRoomText` · [text/MtMoonB2F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L18) · `MtMoonB2FYouHaveNoRoomText.Text`

~~~text
Look, you've got
no room for this.
~~~

### MtMoonB2FSuperNerdTheyreBothMineText

`_MtMoonB2FSuperNerdTheyreBothMineText` · [text/MtMoonB2F.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L23) · `MtMoonB2FSuperNerdTheyreBothMineText`

~~~text
Hey, stop!

I found these
fossils! They're
both mine!
~~~

### MtMoonB2FSuperNerdOkIllShareText

`_MtMoonB2FSuperNerdOkIllShareText` · [text/MtMoonB2F.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L31) · `MtMoonB2FSuperNerdOkIllShareText`

~~~text
OK!
I'll share!
~~~

### MtMoonB2fSuperNerdEachTakeOneText

`_MtMoonB2fSuperNerdEachTakeOneText` · [text/MtMoonB2F.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L36) · `MtMoonB2fSuperNerdEachTakeOneText`

~~~text
We'll each take
one!
No being greedy!
~~~

### MtMoonB2FSuperNerdTheresAPokemonLabText

`_MtMoonB2FSuperNerdTheresAPokemonLabText` · [text/MtMoonB2F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L42) · `MtMoonB2FSuperNerdTheresAPokemonLabText`

~~~text
Far away, on
CINNABAR ISLAND,
there's a POKéMON
LAB.

They do research
on regenerating
fossils.
~~~

### MtMoonB2FSuperNerdThenThisIsMineText

`_MtMoonB2FSuperNerdThenThisIsMineText` · [text/MtMoonB2F.asm:53](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L53) · `MtMoonB2FSuperNerdThenThisIsMineText`

~~~text
All right. Then
this is mine!
~~~

### MtMoonB2FRocket1BattleText

`_MtMoonB2FRocket1BattleText` · [text/MtMoonB2F.asm:58](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L58) · `MtMoonB2FRocket1BattleText`

~~~text
TEAM ROCKET will
find the fossils,
revive and sell
them for cash!
~~~

### MtMoonB2FRocket1EndBattleText

`_MtMoonB2FRocket1EndBattleText` · [text/MtMoonB2F.asm:65](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L65) · `MtMoonB2FRocket1EndBattleText`

~~~text
Urgh!
Now I'm mad!
~~~

### MtMoonB2FRocket1AfterBattleText

`_MtMoonB2FRocket1AfterBattleText` · [text/MtMoonB2F.asm:70](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L70) · `MtMoonB2FRocket1AfterBattleText`

~~~text
You made me mad!
TEAM ROCKET will
blacklist you!
~~~

### MtMoonB2FRocket2BattleText

`_MtMoonB2FRocket2BattleText` · [text/MtMoonB2F.asm:76](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L76) · `MtMoonB2FRocket2BattleText`

~~~text
We, TEAM ROCKET,
are POKéMON
gangsters!
~~~

### MtMoonB2FRocket2EndBattleText

`_MtMoonB2FRocket2EndBattleText` · [text/MtMoonB2F.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L82) · `MtMoonB2FRocket2EndBattleText`

~~~text
I blew
it!
~~~

### MtMoonB2FRocket2AfterBattleText

`_MtMoonB2FRocket2AfterBattleText` · [text/MtMoonB2F.asm:87](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L87) · `MtMoonB2FRocket2AfterBattleText`

~~~text
Darn it all! My
associates won't
stand for this!
~~~

### MtMoonB2FRocket3BattleText

`_MtMoonB2FRocket3BattleText` · [text/MtMoonB2F.asm:93](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L93) · `MtMoonB2FRocket3BattleText`

~~~text
We're pulling a
big job here!
Get lost, kid!
~~~

### MtMoonB2FRocket3EndBattleText

`_MtMoonB2FRocket3EndBattleText` · [text/MtMoonB2F.asm:99](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L99) · `MtMoonB2FRocket3EndBattleText`

~~~text
So, you
are good.
~~~

### MtMoonB2FRocket3AfterBattleText

`_MtMoonB2FRocket3AfterBattleText` · [text/MtMoonB2F.asm:104](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L104) · `MtMoonB2FRocket3AfterBattleText`

~~~text
If you find a
fossil, give it
to me and scram!
~~~

### MtMoonB2FRocket4BattleText

`_MtMoonB2FRocket4BattleText` · [text/MtMoonB2F.asm:110](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L110) · `MtMoonB2FRocket4BattleText`

~~~text
Little kids
should leave
grown-ups alone!
~~~

### MtMoonB2FRocket4EndBattleText

`_MtMoonB2FRocket4EndBattleText` · [text/MtMoonB2F.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L116) · `MtMoonB2FRocket4EndBattleText`

~~~text
I'm
steamed!
~~~

### MtMoonB2FRocket4AfterBattleText

`_MtMoonB2FRocket4AfterBattleText` · [text/MtMoonB2F.asm:121](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonB2F.asm#L121) · `MtMoonB2FRocket4AfterBattleText`

~~~text
POKéMON lived
here long before
people came.
~~~

## Exits and connections

Sources · `data/maps/objects/MtMoonB2F.asm` and `data/maps/headers/MtMoonB2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 25, 9 | [MtMoonB1F](MtMoonB1F.md) | 2 |
| 2 | 21, 17 | [MtMoonB1F](MtMoonB1F.md) | 5 |
| 3 | 15, 27 | [MtMoonB1F](MtMoonB1F.md) | 6 |
| 4 | 5, 7 | [MtMoonB1F](MtMoonB1F.md) | 7 |
