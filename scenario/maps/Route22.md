# Route22

[Back to Viridian City and Victory Road](../victory-road.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 7, 11 | Scenery | — | `TEXT_ROUTE22_POKEMON_LEAGUE_SIGN` | [`Route22PokemonLeagueSignText`](Route22.md#route22pokemonleaguesigntext) |
| 25, 5 | `ROUTE22_RIVAL1` · initially hidden (`TOGGLE_ROUTE_22_RIVAL_1`) | Stationary, any direction | `TEXT_ROUTE22_RIVAL1` | `Route22Rival1Text` |
| 25, 5 | `ROUTE22_RIVAL2` · initially hidden (`TOGGLE_ROUTE_22_RIVAL_2`) | Stationary, any direction | `TEXT_ROUTE22_RIVAL2` | `Route22Rival2Text` |

### Teams

Levels and numbers in `data/trainers/parties.asm`.
The three variants of each duel follow the initial choice of the rival, in the order Squirtle, Bulbasaur, Charmander.

| Trainer | Class and ID | Team and levels |
| --- | --- | --- |
| `ROUTE22_RIVAL1` | `OPP_RIVAL1` 4 | Pidgey 9, Squirtle 8 |
| `ROUTE22_RIVAL1` | `OPP_RIVAL1` 5 | Pidgey 9, Bulbasaur 8 |
| `ROUTE22_RIVAL1` | `OPP_RIVAL1` 6 | Pidgey 9, Charmander 8 |
| `ROUTE22_RIVAL2` | `OPP_RIVAL2` 10 | Pidgeot 47, Rhyhorn 45, Growlithe 45, Exeggcute 47, Alakazam 50, Blastoise 53 |
| `ROUTE22_RIVAL2` | `OPP_RIVAL2` 11 | Pidgeot 47, Rhyhorn 45, Gyarados 45, Growlithe 47, Alakazam 50, Venusaur 53 |
| `ROUTE22_RIVAL2` | `OPP_RIVAL2` 12 | Pidgeot 47, Rhyhorn 45, Exeggcute 45, Gyarados 47, Alakazam 50, Charizard 53 |

## Conditions and sequence

### `scripts/Route22.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route22GetRivalTrainerNoByStarterScript` | 26–27 | Read `wRivalStarter` |
| `Route22GetRivalTrainerNoByStarterScript.next_trainer_no` | 29–33 | To `.next_trainer_no` |
| `Route22MoveRivalRightScript` | 40–44 | See `Route22RivalMovementData` · Compare `wSavedCoordIndex` to `$1` → equal: `.skip_first_right` |
| `Route22MoveRivalRightScript.skip_first_right` | 46–49 | Move NPC · Facing `SPRITE_FACING_RIGHT` |
| `Route22RivalMovementData` | 52–56 | PNJ →×4 |
| `Route22DefaultScript` | 59–76 | Check `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` → inactive at departure: return · See `.Route22RivalBattleCoords` · Test Position → off zone: back · Facing `PLAYER_DIR_LEFT` · Check `EVENT_1ST_ROUTE22_RIVAL_BATTLE` → initially set: `Route22FirstRivalBattleScript` · Check `EVENT_2ND_ROUTE22_RIVAL_BATTLE` → initially set: `Route22SecondRivalBattleScript` |
| `Route22DefaultScript.Route22RivalBattleCoords` | 79–81 | Boxes (29, 4), (29, 5) |
| `Route22FirstRivalBattleScript` | 84–94 | If zero → `.walking` |
| `Route22FirstRivalBattleScript.walking` | 96–104 | To `Route22MoveRivalRightScript` · Next → `Route22Rival1StartBattleScript` |
| `Route22Rival1StartBattleScript` | 107–116 | Compare `wSavedCoordIndex` to `1` → different: `.set_rival_facing_right` · Facing `PLAYER_DIR_DOWN` · Facing `SPRITE_FACING_UP` · To `.set_rival_facing_direction` |
| `Route22Rival1StartBattleScript.set_rival_facing_right` | 118 | Facing `SPRITE_FACING_RIGHT` |
| `Route22Rival1StartBattleScript.set_rival_facing_direction` | 120–141 | Text `Route22Rival1Text` · Text [`_Route22Rival1DefeatedText`](Route22.md#route22rival1defeatedtext) · Text [`_Route22Rival1VictoryText`](Route22.md#route22rival1victorytext) · Duel `OPP_RIVAL1` · To `Route22GetRivalTrainerNoByStarterScript` · Next → `Route22Rival1AfterBattleScript` |
| `Route22Rival1AfterBattleScript` | 150–157 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `Route22SetDefaultScript` · Read `wSpritePlayerStateData1FacingDirection` · If not zero → `.not_facing_down` · Facing `SPRITE_FACING_UP` · To `.set_rival_facing` |
| `Route22Rival1AfterBattleScript.not_facing_down` | 159 | Facing `SPRITE_FACING_RIGHT` |
| `Route22Rival1AfterBattleScript.set_rival_facing` | 161–179 | Set `EVENT_BEAT_ROUTE22_RIVAL_1ST_BATTLE` · Text `Route22Rival1Text` · Compare `wSavedCoordIndex` to `1` → different: `.exit_movement_2` · To `.RivalExit1Script` · To `.next_script` |
| `Route22Rival1AfterBattleScript.exit_movement_2` | 181 | To `.RivalExit2Script` |
| `Route22Rival1AfterBattleScript.next_script` | 183–185 | Next → `Route22Rival1ExitScript` |
| `Route22Rival1AfterBattleScript.RivalExit1Script` | 188–189 | See `Route22Rival1ExitMovementData1` |
| `Route22Rival1AfterBattleScript.RivalExit2Script` | 192 | See `Route22Rival1ExitMovementData2` |
| `Route22MoveRival1` | 194–196 | Move NPC |
| `Route22Rival1ExitMovementData1` | 199–206 | PNJ →×2 ↓×5 |
| `Route22Rival1ExitMovementData2` | 209–219 | PNJ ↑ →×3 ↓×6 |
| `Route22Rival1ExitScript` | 222–234 | Hide `TOGGLE_ROUTE_22_RIVAL_1` · Clear `EVENT_1ST_ROUTE22_RIVAL_BATTLE`, `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` · Next → `Route22DefaultScript` |
| `Route22SecondRivalBattleScript` | 237–247 | If zero → `.walking` |
| `Route22SecondRivalBattleScript.walking` | 249–258 | To `Route22MoveRivalRightScript` · Next → `Route22Rival2StartBattleScript` |
| `Route22Rival2StartBattleScript` | 261–272 | Compare `wSavedCoordIndex` to `1` → different: `.set_player_direction_left` · Facing `PLAYER_DIR_DOWN` · Facing `SPRITE_FACING_UP` · To `.set_rival_facing_direction` |
| `Route22Rival2StartBattleScript.set_player_direction_left` | 274–276 | Facing `PLAYER_DIR_LEFT` · Facing `SPRITE_FACING_RIGHT` |
| `Route22Rival2StartBattleScript.set_rival_facing_direction` | 278–297 | Text `Route22Rival2Text` · Text [`_Route22Rival2DefeatedText`](Route22.md#route22rival2defeatedtext) · Text [`_Route22Rival2VictoryText`](Route22.md#route22rival2victorytext) · Duel `OPP_RIVAL2` · To `Route22GetRivalTrainerNoByStarterScript` · Next → `Route22Rival2AfterBattleScript` |
| `Route22Rival2AfterBattleScript` | 305–316 | Compare `wIsInBattle` to `LOST_BATTLE` → equal: `Route22SetDefaultScript` · Compare `wSavedCoordIndex` to `1` → different: `.set_player_direction_left` · Facing `PLAYER_DIR_DOWN` · Facing `SPRITE_FACING_UP` · To `.set_rival_facing_direction` |
| `Route22Rival2AfterBattleScript.set_player_direction_left` | 318–320 | Facing `PLAYER_DIR_LEFT` · Facing `SPRITE_FACING_RIGHT` |
| `Route22Rival2AfterBattleScript.set_rival_facing_direction` | 322–338 | Set `EVENT_BEAT_ROUTE22_RIVAL_2ND_BATTLE` · Text `Route22Rival2Text` · Compare `wSavedCoordIndex` to `1` → different: `.exit_movement_2` · To `.RivalExit1Script` · To `.next_script` |
| `Route22Rival2AfterBattleScript.exit_movement_2` | 340 | To `.RivalExit2Script` |
| `Route22Rival2AfterBattleScript.next_script` | 342–344 | Next → `Route22Rival2ExitScript` |
| `Route22Rival2AfterBattleScript.RivalExit1Script` | 347–348 | See `Route22Rival2ExitMovementData1` |
| `Route22Rival2AfterBattleScript.RivalExit2Script` | 351 | See `Route22Rival2ExitMovementData2` |
| `Route22MoveRival2` | 353–355 | Move NPC |
| `Route22Rival2ExitMovementData1` | 358 | PNJ ← |
| `Route22Rival2ExitMovementData2` | 360–363 | PNJ ←×3 |
| `Route22Rival2ExitScript` | 366–378 | Hide `TOGGLE_ROUTE_22_RIVAL_2` · Clear `EVENT_2ND_ROUTE22_RIVAL_BATTLE`, `EVENT_ROUTE22_RIVAL_WANTS_BATTLE` · Next → `Route22NoopScript` |
| `Route22Rival1Text` | 387–392 | Check `EVENT_BEAT_ROUTE22_RIVAL_1ST_BATTLE` → initially clear: `.before_battle` · Text [`_Route22RivalAfterBattleText1`](Route22.md#route22rivalafterbattletext1) |
| `Route22Rival1Text.before_battle` | 394–395 | Text [`_Route22RivalBeforeBattleText1`](Route22.md#route22rivalbeforebattletext1) |
| `Route22Rival2Text` | 400–405 | Check `EVENT_BEAT_ROUTE22_RIVAL_2ND_BATTLE` → initially clear: `.before_battle` · Text [`_Route22RivalAfterBattleText2`](Route22.md#route22rivalafterbattletext2) |
| `Route22Rival2Text.before_battle` | 407–408 | Text [`_Route22RivalBeforeBattleText2`](Route22.md#route22rivalbeforebattletext2) |

## English dialogue

### Route22RivalBeforeBattleText1

`_Route22RivalBeforeBattleText1` · [text/Route22.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22.asm#L1) · `Route22RivalBeforeBattleText1`

~~~text
<RIVAL>: Hey!
<PLAYER>!

You're going to
POKéMON LEAGUE?

Forget it! You
probably don't
have any BADGEs!

The guard won't
let you through!

By the way, did
your POKéMON
get any stronger?
~~~

### Route22RivalAfterBattleText1

`_Route22RivalAfterBattleText1` · [text/Route22.asm:20](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22.asm#L20) · `Route22RivalAfterBattleText1`

~~~text
I heard POKéMON
LEAGUE has many
tough trainers!

I have to figure
out how to get
past them!

You should quit
dawdling and get
a move on!
~~~

### Route22Rival1DefeatedText

`_Route22Rival1DefeatedText` · [text/Route22.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22.asm#L34) · `Route22Rival1DefeatedText`

~~~text
Awww!
You just lucked
out!
~~~

### Route22Rival1VictoryText

`_Route22Rival1VictoryText` · [text/Route22.asm:40](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22.asm#L40) · `Route22Rival1VictoryText`

~~~text
<RIVAL>: What?
Why do I have 2
POKéMON?

You should catch
some more too!
~~~

### Route22RivalBeforeBattleText2

`_Route22RivalBeforeBattleText2` · [text/Route22.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22.asm#L49) · `Route22RivalBeforeBattleText2`

~~~text
<RIVAL>: What?
<PLAYER>! What a
surprise to see
you here!

So you're going to
POKéMON LEAGUE?

You collected all
the BADGEs too?
That's cool!

Then I'll whip you
<PLAYER> as a
warm up for
POKéMON LEAGUE!

Come on!
~~~

### Route22RivalAfterBattleText2

`_Route22RivalAfterBattleText2` · [text/Route22.asm:70](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22.asm#L70) · `Route22RivalAfterBattleText2`

~~~text
That loosened me
up! I'm ready for
POKéMON LEAGUE!

<PLAYER>, you need
more practice!

But hey, you know
that! I'm out of
here. Smell ya!
~~~

### Route22Rival2DefeatedText

`_Route22Rival2DefeatedText` · [text/Route22.asm:83](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22.asm#L83) · `Route22Rival2DefeatedText`

~~~text
What!?

I was just
careless!
~~~

### Route22Rival2VictoryText

`_Route22Rival2VictoryText` · [text/Route22.asm:90](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22.asm#L90) · `Route22Rival2VictoryText`

~~~text
<RIVAL>: Hahaha!
<PLAYER>! That's
your best? You're
nowhere near as
good as me, pal!

Go train some
more! You loser!
~~~

### Route22PokemonLeagueSignText

`_Route22PokemonLeagueSignText` · [text/Route22.asm:101](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22.asm#L101) · `Route22PokemonLeagueSignText`

~~~text
POKéMON LEAGUE
Front Gate
~~~

## Exits and connections

Sources · `data/maps/objects/Route22.asm` and `data/maps/headers/Route22.asm`

North → [Route23](Route23.md) · East → [ViridianCity](ViridianCity.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 8, 5 | [Route22Gate](Route22Gate.md) | 1 |
