# HallOfFame

[Indigo Plateau and Hall of Fame](../league.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 5, 2 | `HALLOFFAME_OAK` | Stationary, facing south | `TEXT_HALLOFFAME_OAK` | [`HallOfFameOakText`](HallOfFame.md#halloffameoaktext) |

## Conditions and sequence

### `scripts/HallOfFame.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `HallOfFameResetEventsAndSaveScript` | 24–51 | Set `BIT_UNUSED_BEAT_ELITE_4` · Clear `INDIGO_PLATEAU_EVENTS_START` to `INDIGO_PLATEAU_EVENTS_END` |
| `HallOfFameDefaultScript` | 61–71 | See `HallOfFameEntryMovement` · Impaired procedure · Next → `HallOfFameOakCongratulationsScript` |
| `HallOfFameEntryMovement` | 74–75 | Player ↑×5 |
| `HallOfFameOakCongratulationsScript` | 78–104 | Facing `PLAYER_DIR_RIGHT` · Facing `SPRITE_FACING_LEFT` · Text [`_HallOfFameOakText`](HallOfFame.md#halloffameoaktext) · Hide `TOGGLE_CERULEAN_CAVE_GUY` · Next → `HallOfFameResetEventsAndSaveScript` |

## English dialogue

### HallOfFameOakText

`_HallOfFameOakText` · [text/HallOfFame.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/HallOfFame.asm#L1) · `HallOfFameOakText`

~~~text
OAK: Er-hem!
Congratulations
<PLAYER>!

This floor is the
POKéMON HALL OF
FAME!

POKéMON LEAGUE
champions are
honored for their
exploits here!

Their POKéMON are
also recorded in
the HALL OF FAME!

<PLAYER>! You have
endeavored hard
to become the new
LEAGUE champion!

Congratulations,
<PLAYER>, you and
your POKéMON are
HALL OF FAMERs!
~~~

## Exits and connections

Sources · `data/maps/objects/HallOfFame.asm` and `data/maps/headers/HallOfFame.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 4, 7 | [ChampionsRoom](ChampionsRoom.md) | 3 |
| 2 | 5, 7 | [ChampionsRoom](ChampionsRoom.md) | 4 |
