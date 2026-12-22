# SSAnne2F

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 7 | `SSANNE2F_WAITER` | Walks north–south | `TEXT_SSANNE2F_WAITER` | [`SSAnne2FWaiterText`](SSAnne2F.md#ssanne2fwaitertext) |
| 36, 4 | `SSANNE2F_RIVAL` · initially hidden (`TOGGLE_SS_ANNE_2F_RIVAL`) | Stationary, facing south | `TEXT_SSANNE2F_RIVAL` | [`SSAnne2FRivalText`](SSAnne2F.md#ssanne2frivaltext) |

### Teams

Levels and numbers in `data/trainers/parties.asm`.
The three variants of each duel follow the initial choice of the rival, in the order Squirtle, Bulbasaur, Charmander.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `SSANNE2F_RIVAL` | `OPP_RIVAL2` 1 | Pidgeotto 19, Raticate 16, Kadabra 18, Wartortle 20 |
| `SSANNE2F_RIVAL` | `OPP_RIVAL2` 2 | Pidgeotto 19, Raticate 16, Kadabra 18, Ivysaur 20 |
| `SSANNE2F_RIVAL` | `OPP_RIVAL2` 3 | Pidgeotto 19, Raticate 16, Kadabra 18, Charmeleon 20 |

## Conditions and sequence

### `scripts/SSAnne2F.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SSAnne2FDefaultScript` | 25–51 | Test Position → off zone: back · Show `TOGGLE_SS_ANNE_2F_RIVAL` · Compare `hSavedCoordIndex` to `$2` → different: `.player_standing_right` · See `.RivalDownFourMovement` · To `.move_sprite` |
| `SSAnne2FDefaultScript.player_standing_right` | 53 | See `.RivalDownThreeMovement` |
| `SSAnne2FDefaultScript.move_sprite` | 55–58 | Move NPC · Next → `SSAnne2FRivalStartBattleScript` |
| `SSAnne2FDefaultScript.RivalDownFourMovement` | 61 | PNJ ↓ |
| `SSAnne2FDefaultScript.RivalDownThreeMovement` | 63–66 | PNJ ↓×3 |
| `SSAnne2FDefaultScript.PlayerCoordinatesArray` | 69–71 | Boxes (36, 8), (37, 8) |
| `SSAnne2FSetFacingDirectionScript` | 74–80 | Compare `wXCoord` to `37` → different: `.player_standing_left` · Facing `PLAYER_DIR_LEFT` · Facing `SPRITE_FACING_RIGHT` · To `.set_facing_direction` |
| `SSAnne2FRivalStartBattleScript` | 90–108 | To `SSAnne2FSetFacingDirectionScript` · Text [`SSAnne2FRivalText`](SSAnne2F.md#ssanne2frivaltext) · Duel `OPP_RIVAL2` · Compare `wRivalStarter` to `STARTER2` → different: `.NotSquirtle` |
| `SSAnne2FRivalStartBattleScript.NotSquirtle` | 110–113 | Compare to `STARTER3` → different: `.Charmander` |
| `SSAnne2FRivalStartBattleScript.done` | 117–122 | To `SSAnne2FSetFacingDirectionScript` · Next → `SSAnne2FRivalAfterBattleScript` |
| `SSAnne2FRivalAfterBattleScript` | 125–141 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `SSAnne2FResetScripts` · To `SSAnne2FSetFacingDirectionScript` · Text [`_SSAnne2FRivalCutMasterText`](SSAnne2F.md#ssanne2frivalcutmastertext) · Compare `wXCoord` to `37` → different: `.player_standing_left` · See `.RivalDownFourMovement` · To `.move_sprite` |
| `SSAnne2FRivalAfterBattleScript.player_standing_left` | 143 | See `.RivalWalkAroundPlayerMovement` |
| `SSAnne2FRivalAfterBattleScript.move_sprite` | 145–154 | Move NPC · Next → `SSAnne2FRivalExitScript` |
| `SSAnne2FRivalAfterBattleScript.RivalWalkAroundPlayerMovement` | 157–158 | PNJ → ↓ |
| `SSAnne2FRivalAfterBattleScript.RivalDownFourMovement` | 160–164 | PNJ ↓×4 |
| `SSAnne2FRivalExitScript` | 167–178 | Hide `TOGGLE_SS_ANNE_2F_RIVAL` · Next → `SSAnne2FNoopScript` |
| [`SSAnne2FRivalText`](SSAnne2F.md#ssanne2frivaltext) | 191–200 | Text [`_SSAnne2FRivalText`](SSAnne2F.md#ssanne2frivaltext) · Text [`_SSAnne2FRivalDefeatedText`](SSAnne2F.md#ssanne2frivaldefeatedtext) · Text [`_SSAnne2FRivalVictoryText`](SSAnne2F.md#ssanne2frivalvictorytext) |

## English dialogue

### SSAnne2FWaiterText

`_SSAnne2FWaiterText` · [text/SSAnne2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L1) · `SSAnne2FWaiterText`

~~~text
This ship, she is
a luxury liner
for trainers!

At every port, we
hold parties with
invited trainers!
~~~

### SSAnne2FRivalText

`_SSAnne2FRivalText` · [text/SSAnne2F.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L11) · `SSAnne2FRivalText.Text`

~~~text
<RIVAL>: Bonjour!
<PLAYER>!

Imagine seeing
you here!

<PLAYER>, were you
really invited?

So how's your
POKéDEX coming?

I already caught
40 kinds, pal!

Different kinds
are everywhere!

Crawl around in
grassy areas!
~~~

### SSAnne2FRivalDefeatedText

`_SSAnne2FRivalDefeatedText` · [text/SSAnne2F.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L34) · `SSAnne2FRivalDefeatedText`

~~~text
Humph!

At least you're
raising your
POKéMON!
~~~

### SSAnne2FRivalVictoryText

`_SSAnne2FRivalVictoryText` · [text/SSAnne2F.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L42) · `SSAnne2FRivalVictoryText`

~~~text
<PLAYER>! What are
you, seasick?

You should shape
up, pal!
~~~

### SSAnne2FRivalCutMasterText

`_SSAnne2FRivalCutMasterText` · [text/SSAnne2F.asm:50](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne2F.asm#L50) · `SSAnne2FRivalCutMasterText`

~~~text
<RIVAL>: I heard
there was a CUT
master on board.

But, he was just a
seasick, old man!

But, CUT itself is
really useful!

You should go see
him! Smell ya!
~~~

## Exits and connections

Sources · `data/maps/objects/SSAnne2F.asm` and `data/maps/headers/SSAnne2F.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 9, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 1 |
| 2 | 13, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 3 |
| 3 | 17, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 5 |
| 4 | 21, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 7 |
| 5 | 25, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 9 |
| 6 | 29, 11 | [SSAnne2FRooms](SSAnne2FRooms.md) | 11 |
| 7 | 2, 4 | [SSAnne1F](SSAnne1F.md) | 9 |
| 8 | 2, 12 | [SSAnne3F](SSAnne3F.md) | 2 |
| 9 | 36, 4 | [SSAnneCaptainsRoom](SSAnneCaptainsRoom.md) | 1 |
