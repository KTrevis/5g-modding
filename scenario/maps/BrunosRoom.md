# BrunosRoom

[Indigo Plateau and Hall of Fame](../league.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 2 | `BRUNOSROOM_BRUNO` | Stationary, facing south | `TEXT_BRUNOSROOM_BRUNO` | `BrunosRoomBrunoText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `BRUNOSROOM_BRUNO` | `OPP_BRUNO` 1 | Onix 53, Hitmonchan 55, Hitmonlee 55, Onix 56, Machamp 58 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `BRUNOSROOM_BRUNO` | 0 | `EVENT_BEAT_BRUNOS_ROOM_TRAINER_0` | [`BrunoBeforeBattleText`](BrunosRoom.md#brunobeforebattletext) | [`BrunoEndBattleText`](BrunosRoom.md#brunoendbattletext) | [`BrunoAfterBattleText`](BrunosRoom.md#brunoafterbattletext) |

## Conditions and sequence

### `scripts/BrunosRoom.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `BrunoShowOrHideExitBlock` | 13–20 | Check `EVENT_BEAT_BRUNOS_ROOM_TRAINER_0` → initially clear: `.blockExitToNextRoom` · To `.setExitBlock` |
| `BrunoShowOrHideExitBlock.setExitBlock` | 24–26 | Edit decor |
| `BrunoScriptWalkIntoRoom` | 46–60 | Directorate `PAD_UP` · Impaired procedure · Next → `BrunosRoomPlayerIsMovingScript` |
| `BrunosRoomDefaultScript` | 63–75 | See `BrunoEntranceCoords` · Test Position → Off-area: `CheckFightingMapTrainers` · Compare `wCoordIndex` to `$3` → Lower: `.stopPlayerFromLeaving` · Check, then set `EVENT_AUTOWALKED_INTO_BRUNOS_ROOM` → initially clear: `BrunoScriptWalkIntoRoom` |
| `BrunosRoomDefaultScript.stopPlayerFromLeaving` | 77–88 | Text [`_BrunosRoomBrunoDontRunAwayText`](BrunosRoom.md#brunosroombrunodontrunawaytext) · Directorate `PAD_UP` · Impaired procedure · Next → `BrunosRoomPlayerIsMovingScript` |
| `BrunoEntranceCoords` | 91–95 | Boxes (4, 10), (5, 10), (4, 11), (5, 11) |
| `BrunosRoomBrunoEndBattleScript` | 109–115 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `ResetBrunoScript` · Text `BrunosRoomBrunoText` |
| `BrunosRoomTrainerHeader0` | 125–126 | `EVENT_BEAT_BRUNOS_ROOM_TRAINER_0` · range 0 · opening, defeat, after battle → [`_BrunoBeforeBattleText`](BrunosRoom.md#brunobeforebattletext) / [`_BrunoEndBattleText`](BrunosRoom.md#brunoendbattletext) / [`_BrunoAfterBattleText`](BrunosRoom.md#brunoafterbattletext) |

## English dialogue

### BrunoBeforeBattleText

`_BrunoBeforeBattleText` · [text/BrunosRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BrunosRoom.asm#L1) · `BrunoBeforeBattleText`

~~~text
I am BRUNO of
the ELITE FOUR!

Through rigorous
training, people
and POKéMON can
become stronger!

I've weight
trained with
my POKéMON!

<PLAYER>!

We will grind you
down with our
superior power!

Hoo hah!
~~~

### BrunoEndBattleText

`_BrunoEndBattleText` · [text/BrunosRoom.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BrunosRoom.asm#L23) · `BrunoEndBattleText`

~~~text
Why?
How could I lose?
~~~

### BrunoAfterBattleText

`_BrunoAfterBattleText` · [text/BrunosRoom.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BrunosRoom.asm#L28) · `BrunoAfterBattleText`

~~~text
My job is done!
Go face your next
challenge!
~~~

### BrunosRoomBrunoDontRunAwayText

`_BrunosRoomBrunoDontRunAwayText` · [text/BrunosRoom.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BrunosRoom.asm#L34) · `BrunosRoomBrunoDontRunAwayText`

~~~text
Someone's voice:
Don't run away!
~~~

## Exits and connections

Sources · `data/maps/objects/BrunosRoom.asm` and `data/maps/headers/BrunosRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 11 | [LoreleisRoom](LoreleisRoom.md) | 3 |
| 2 | 5, 11 | [LoreleisRoom](LoreleisRoom.md) | 4 |
| 3 | 4, 0 | [AgathasRoom](AgathasRoom.md) | 1 |
| 4 | 5, 0 | [AgathasRoom](AgathasRoom.md) | 2 |
