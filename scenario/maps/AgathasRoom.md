# AgathasRoom

[Indigo Plateau and Hall of Fame](../league.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 2 | `AGATHASROOM_AGATHA` | Stationary, facing south | `TEXT_AGATHASROOM_AGATHA` | `AgathasRoomAgathaText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `AGATHASROOM_AGATHA` | `OPP_AGATHA` 1 | Gengar 56, Golbat 56, Haunter 55, Arbok 58, Gengar 60 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `AGATHASROOM_AGATHA` | 0 | `EVENT_BEAT_AGATHAS_ROOM_TRAINER_0` | [`AgathaBeforeBattleText`](AgathasRoom.md#agathabeforebattletext) | [`AgathaEndBattleText`](AgathasRoom.md#agathaendbattletext) | [`AgathaAfterBattleText`](AgathasRoom.md#agathaafterbattletext) |

## Conditions and sequence

### `scripts/AgathasRoom.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `AgathaShowOrHideExitBlock` | 13–20 | Check `EVENT_BEAT_AGATHAS_ROOM_TRAINER_0` → initially clear: `.blockExitToNextRoom` · To `.setExitBlock` |
| `AgathaShowOrHideExitBlock.setExitBlock` | 24–26 | Edit decor |
| `AgathaScriptWalkIntoRoom` | 46–60 | Directorate `PAD_UP` · Impaired procedure · Next → `AgathasRoomPlayerIsMovingScript` |
| `AgathasRoomDefaultScript` | 63–75 | See `AgathaEntranceCoords` · Test Position → Off-area: `CheckFightingMapTrainers` · Compare `wCoordIndex` to `$3` → Lower: `.stopPlayerFromLeaving` · Check, then set `EVENT_AUTOWALKED_INTO_AGATHAS_ROOM` → initially clear: `AgathaScriptWalkIntoRoom` |
| `AgathasRoomDefaultScript.stopPlayerFromLeaving` | 77–88 | Text [`_AgathasRoomAgathaDontRunAwayText`](AgathasRoom.md#agathasroomagathadontrunawaytext) · Directorate `PAD_UP` · Impaired procedure · Next → `AgathasRoomPlayerIsMovingScript` |
| `AgathaEntranceCoords` | 91–95 | Boxes (4, 10), (5, 10), (4, 11), (5, 11) |
| `AgathasRoomAgathaEndBattleScript` | 109–118 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `ResetAgathaScript` · Text `AgathasRoomAgathaText` |
| `AgathasRoomTrainerHeader0` | 128–129 | `EVENT_BEAT_AGATHAS_ROOM_TRAINER_0` · range 0 · opening, defeat, after battle → [`_AgathaBeforeBattleText`](AgathasRoom.md#agathabeforebattletext) / [`_AgathaEndBattleText`](AgathasRoom.md#agathaendbattletext) / [`_AgathaAfterBattleText`](AgathasRoom.md#agathaafterbattletext) |

## English dialogue

### AgathaBeforeBattleText

`_AgathaBeforeBattleText` · [text/AgathasRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/AgathasRoom.asm#L1) · `AgathaBeforeBattleText`

~~~text
I am AGATHA of
the ELITE FOUR!

OAK's taken a lot
of interest in
you, child!

That old duff was
once tough and
handsome! That
was decades ago!

Now he just wants
to fiddle with
his POKéDEX! He's
wrong! POKéMON
are for fighting!

<PLAYER>! I'll show
you how a real
trainer fights!
~~~

### AgathaEndBattleText

`_AgathaEndBattleText` · [text/AgathasRoom.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/AgathasRoom.asm#L25) · `AgathaEndBattleText`

~~~text
Oh ho!
You're something
special, child!
~~~

### AgathaAfterBattleText

`_AgathaAfterBattleText` · [text/AgathasRoom.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/AgathasRoom.asm#L31) · `AgathaAfterBattleText`

~~~text
You win! I see
what the old duff
sees in you now!

I have nothing
else to say! Run
along now, child!
~~~

### AgathasRoomAgathaDontRunAwayText

`_AgathasRoomAgathaDontRunAwayText` · [text/AgathasRoom.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/AgathasRoom.asm#L41) · `AgathasRoomAgathaDontRunAwayText`

~~~text
Someone's voice:
Don't run away!
~~~

## Exits and connections

Sources · `data/maps/objects/AgathasRoom.asm` and `data/maps/headers/AgathasRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 11 | [BrunosRoom](BrunosRoom.md) | 3 |
| 2 | 5, 11 | [BrunosRoom](BrunosRoom.md) | 4 |
| 3 | 4, 0 | [LancesRoom](LancesRoom.md) | 1 |
| 4 | 5, 0 | [LancesRoom](LancesRoom.md) | 1 |
