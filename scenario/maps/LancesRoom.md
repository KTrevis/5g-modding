# LancesRoom

[Indigo Plateau and Hall of Fame](../league.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 6, 1 | `LANCESROOM_LANCE` | Stationary, facing south | `TEXT_LANCESROOM_LANCE` | `LancesRoomLanceText` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `LANCESROOM_LANCE` | `OPP_LANCE` 1 | Gyarados 58, Dragonair 56, Dragonair 56, Aerodactyl 60, Dragonite 62 |

### Battle triggers

Worn in tiles in the meeting table. A zero range does not trigger a distance fight.

| Actor | Range | State | Before | End of the fight | After |
| --- | --- | --- | --- | --- | --- |
| `LANCESROOM_LANCE` | 0 | `EVENT_BEAT_LANCES_ROOM_TRAINER_0` | [`LancesRoomLanceBeforeBattleText`](LancesRoom.md#lancesroomlancebeforebattletext) | [`LancesRoomLanceEndBattleText`](LancesRoom.md#lancesroomlanceendbattletext) | [`LancesRoomLanceAfterBattleText`](LancesRoom.md#lancesroomlanceafterbattletext) |

## Conditions and sequence

### `scripts/LancesRoom.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `LanceShowOrHideEntranceBlocks` | 12–21 | Check `EVENT_LANCES_ROOM_LOCK_DOOR` → initially set: `.closeEntrance` · To `.setEntranceBlocks` |
| `LanceShowOrHideEntranceBlocks.SetEntranceBlock` | 36 | Edit decor |
| `LancesRoomDefaultScript` | 55–67 | Check `EVENT_BEAT_LANCE` → active at the start: return · See `LanceTriggerMovementCoords` · Test Position → Off-area: `CheckFightingMapTrainers` · Compare `wCoordIndex` to `$3` → Not less than 50 % of the ex-works price `.notStandingNextToLance` · Text `LancesRoomLanceText` |
| `LancesRoomDefaultScript.notStandingNextToLance` | 69–77 | Compare to `$5` → equal: `WalkToLance` · Check, then set `EVENT_LANCES_ROOM_LOCK_DOOR` → active at the start: return |
| `LanceTriggerMovementCoords` | 80–85 | Boxes (5, 1), (6, 2), (5, 11), (6, 11), (24, 16) |
| `LancesRoomLanceEndBattleScript` | 88–94 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `ResetLanceScript` · Text `LancesRoomLanceText` |
| `WalkToLance` | 98–109 | See `WalkToLance_RLEList` · Impaired procedure · Next → `LancesRoomPlayerIsMovingScript` |
| `WalkToLance_RLEList` | 112–116 | Player ←×6 ▼×7 ←×12 ↑×12 |
| `LancesRoomTrainerHeader0` | 136–137 | `EVENT_BEAT_LANCES_ROOM_TRAINER_0` · range 0 · opening, defeat, after battle → [`_LancesRoomLanceBeforeBattleText`](LancesRoom.md#lancesroomlancebeforebattletext) / [`_LancesRoomLanceEndBattleText`](LancesRoom.md#lancesroomlanceendbattletext) / [`_LancesRoomLanceAfterBattleText`](LancesRoom.md#lancesroomlanceafterbattletext) |
| [`LancesRoomLanceAfterBattleText`](LancesRoom.md#lancesroomlanceafterbattletext) | 154–157 | Set `EVENT_BEAT_LANCE` |

## English dialogue

### LancesRoomLanceBeforeBattleText

`_LancesRoomLanceBeforeBattleText` · [text/LancesRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LancesRoom.asm#L1) · `LancesRoomLanceBeforeBattleText`

~~~text
Ah! I heard about
you <PLAYER>!

I lead the ELITE
FOUR! You can
call me LANCE the
dragon trainer!

You know that
dragons are
mythical POKéMON!

They're hard to
catch and raise,
but their powers
are superior!

They're virtually
indestructible!

Well, are you
ready to lose?

Your LEAGUE
challenge ends
with me, <PLAYER>!
~~~

### LancesRoomLanceEndBattleText

`_LancesRoomLanceEndBattleText` · [text/LancesRoom.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LancesRoom.asm#L30) · `LancesRoomLanceEndBattleText`

~~~text
That's it!

I hate to admit
it, but you are a
POKéMON master!
~~~

### LancesRoomLanceAfterBattleText

`_LancesRoomLanceAfterBattleText` · [text/LancesRoom.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LancesRoom.asm#L38) · `LancesRoomLanceAfterBattleText`

~~~text
I still can't
believe my
dragons lost to
you, <PLAYER>!

You are now the
POKéMON LEAGUE
champion!

...Or, you would
have been, but
you have one more
challenge ahead.

You have to face
another trainer!
His name is...

<RIVAL>!
He beat the ELITE
FOUR before you!

He is the real
POKéMON LEAGUE
champion!
~~~

## Exits and connections

Sources · `data/maps/objects/LancesRoom.asm` and `data/maps/headers/LancesRoom.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 24, 16 | [AgathasRoom](AgathasRoom.md) | 3 |
| 2 | 5, 0 | [ChampionsRoom](ChampionsRoom.md) | 1 |
| 3 | 6, 0 | [ChampionsRoom](ChampionsRoom.md) | 1 |
