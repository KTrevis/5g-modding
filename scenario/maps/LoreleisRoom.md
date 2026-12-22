# LoreleisRoom

[Indigo Plateau and Hall of Fame](../league.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 2 | `LORELEISROOM_LORELEI` | Stationary, facing south | `TEXT_LORELEISROOM_LORELEI` | `LoreleisRoomLoreleiText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `LORELEISROOM_LORELEI` | `OPP_LORELEI` 1 | Dewgong 54, Cloyster 53, Slowbro 54, Jynx 56, Lapras 56 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `LORELEISROOM_LORELEI` | 0 | `EVENT_BEAT_LORELEIS_ROOM_TRAINER_0` | [`LoreleisRoomLoreleiBeforeBattleText`](LoreleisRoom.md#loreleisroomloreleibeforebattletext) | [`LoreleisRoomLoreleiEndBattleText`](LoreleisRoom.md#loreleisroomloreleiendbattletext) | [`LoreleisRoomLoreleiAfterBattleText`](LoreleisRoom.md#loreleisroomloreleiafterbattletext) |

## Conditions and sequence

### `scripts/LoreleisRoom.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `LoreleiShowOrHideExitBlock` | 13–22 | Set `BIT_STARTED_ELITE_4` · Check `EVENT_BEAT_LORELEIS_ROOM_TRAINER_0` → initially clear: `.blockExitToNextRoom` · To `.setExitBlock` |
| `LoreleiShowOrHideExitBlock.setExitBlock` | 26–28 | Edit decor |
| `LoreleiScriptWalkIntoRoom` | 48–62 | Directorate `PAD_UP` · Impaired procedure · Next → `LoreleisRoomPlayerIsMovingScript` |
| `LoreleisRoomDefaultScript` | 65–77 | See `LoreleiEntranceCoords` · Test Position → Off-area: `CheckFightingMapTrainers` · Compare `wCoordIndex` to `$3` → Lower: `.stopPlayerFromLeaving` · Check, then set `EVENT_AUTOWALKED_INTO_LORELEIS_ROOM` → initially clear: `LoreleiScriptWalkIntoRoom` |
| `LoreleisRoomDefaultScript.stopPlayerFromLeaving` | 79–90 | Text [`_LoreleisRoomLoreleiDontRunAwayText`](LoreleisRoom.md#loreleisroomloreleidontrunawaytext) · Directorate `PAD_UP` · Impaired procedure · Next → `LoreleisRoomPlayerIsMovingScript` |
| `LoreleiEntranceCoords` | 93–97 | Boxes (4, 10), (5, 10), (4, 11), (5, 11) |
| `LoreleisRoomLoreleiEndBattleScript` | 111–117 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `ResetLoreleiScript` · Text `LoreleisRoomLoreleiText` |
| `LoreleisRoomTrainerHeader0` | 127–128 | `EVENT_BEAT_LORELEIS_ROOM_TRAINER_0` · range 0 · opening, defeat, after battle → [`_LoreleisRoomLoreleiBeforeBattleText`](LoreleisRoom.md#loreleisroomloreleibeforebattletext) / [`_LoreleisRoomLoreleiEndBattleText`](LoreleisRoom.md#loreleisroomloreleiendbattletext) / [`_LoreleisRoomLoreleiAfterBattleText`](LoreleisRoom.md#loreleisroomloreleiafterbattletext) |

## English dialogue

### LoreleisRoomLoreleiBeforeBattleText

`_LoreleisRoomLoreleiBeforeBattleText` · [text/LoreleisRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LoreleisRoom.asm#L1) · `LoreleisRoomLoreleiBeforeBattleText`

~~~text
Welcome to
POKéMON LEAGUE!

I am LORELEI of
the ELITE FOUR!

No one can best
me when it comes
to icy POKéMON!

Freezing moves
are powerful!

Your POKéMON will
be at my mercy
when they are
frozen solid!

Hahaha!
Are you ready?
~~~

### LoreleisRoomLoreleiEndBattleText

`_LoreleisRoomLoreleiEndBattleText` · [text/LoreleisRoom.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LoreleisRoom.asm#L24) · `LoreleisRoomLoreleiEndBattleText`

~~~text
How
dare you!
~~~

### LoreleisRoomLoreleiAfterBattleText

`_LoreleisRoomLoreleiAfterBattleText` · [text/LoreleisRoom.asm:29](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LoreleisRoom.asm#L29) · `LoreleisRoomLoreleiAfterBattleText`

~~~text
You're better
than I thought!
Go on ahead!

You only got a
taste of POKéMON
LEAGUE power!
~~~

### LoreleisRoomLoreleiDontRunAwayText

`_LoreleisRoomLoreleiDontRunAwayText` · [text/LoreleisRoom.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LoreleisRoom.asm#L39) · `LoreleisRoomLoreleiDontRunAwayText`

~~~text
Someone's voice:
Don't run away!
~~~

## Exits and connections

Sources · `data/maps/objects/LoreleisRoom.asm` and `data/maps/headers/LoreleisRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 11 | [IndigoPlateauLobby](IndigoPlateauLobby.md) | 3 |
| 2 | 5, 11 | [IndigoPlateauLobby](IndigoPlateauLobby.md) | 3 |
| 3 | 4, 0 | [BrunosRoom](BrunosRoom.md) | 1 |
| 4 | 5, 0 | [BrunosRoom](BrunosRoom.md) | 2 |
