# Route23

[Back to Viridian City and Victory Road](../victory-road.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 33 | Scenery | — | `TEXT_ROUTE23_VICTORY_ROAD_GATE_SIGN` | [`Route23VictoryRoadGateSignText`](Route23.md#route23victoryroadgatesigntext) |
| 4, 35 | `ROUTE23_GUARD1` | Stationary, facing south | `TEXT_ROUTE23_GUARD1` | `Route23Guard1Text` |
| 10, 56 | `ROUTE23_GUARD2` | Stationary, facing south | `TEXT_ROUTE23_GUARD2` | `Route23Guard2Text` |
| 8, 85 | `ROUTE23_SWIMMER1` | Stationary, facing south | `TEXT_ROUTE23_SWIMMER1` | `Route23Swimmer1Text` |
| 11, 96 | `ROUTE23_SWIMMER2` | Stationary, facing south | `TEXT_ROUTE23_SWIMMER2` | `Route23Swimmer2Text` |
| 12, 105 | `ROUTE23_GUARD3` | Stationary, facing south | `TEXT_ROUTE23_GUARD3` | `Route23Guard3Text` |
| 8, 119 | `ROUTE23_GUARD4` | Stationary, facing south | `TEXT_ROUTE23_GUARD4` | `Route23Guard4Text` |
| 8, 136 | `ROUTE23_GUARD5` | Stationary, facing south | `TEXT_ROUTE23_GUARD5` | `Route23Guard5Text` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 9, 44 | `HiddenItems` | `FULL_RESTORE` |
| 19, 70 | `HiddenItems` | `ULTRA_BALL` |
| 8, 90 | `HiddenItems` | `MAX_ETHER` |

## Conditions and sequence

### `scripts/Route23.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route23SetVictoryRoadBoulders` | 9–20 | Clear `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH1`, `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH2` · Clear `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH1`, `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH2` · Show `TOGGLE_VICTORY_ROAD_3F_BOULDER` · Hide `TOGGLE_VICTORY_ROAD_2F_BOULDER` |
| `Route23DefaultScript` | 29–33 | See `Route23GuardsYCoords` · Read `wYCoord` |
| `Route23DefaultScript.loop` | 35–46 | Compare `hli` to `-1` → equal: return · Compare to `35` → different: `.not_past_victory_road` · Compare `wXCoord` to `14` → Upper or equal: return |
| `Route23DefaultScript.not_past_victory_road` | 48–62 | To `Route23CopyBadgeTextScript` |
| `Route23CopyBadgeTextScript` | 75–84 | See `BadgeTextPointers` |
| `Route23MovePlayerDownScript` | 124–131 | Directorate `PAD_DOWN` · Impaired procedure |
| `Route23ResetToDefaultScript` | 138–140 | Next → `Route23DefaultScript` |
| `Route23Guard1Text` | 154–157 | To `Route23CheckForBadgeScript` |
| `Route23Guard2Text` | 160–163 | To `Route23CheckForBadgeScript` |
| `Route23Swimmer1Text` | 166–169 | To `Route23CheckForBadgeScript` |
| `Route23Swimmer2Text` | 172–175 | To `Route23CheckForBadgeScript` |
| `Route23Guard3Text` | 178–181 | To `Route23CheckForBadgeScript` |
| `Route23Guard4Text` | 184–187 | To `Route23CheckForBadgeScript` |
| `Route23Guard5Text` | 190–193 | To `Route23CheckForBadgeScript` |
| `Route23CheckForBadgeScript` | 196–212 | To `Route23CopyBadgeTextScript` · If not zero → `.have_badge` · Text [`_Route23YouDontHaveTheBadgeYetText`](Route23.md#route23youdonthavethebadgeyettext) · To `Route23MovePlayerDownScript` · Next → `Route23PlayerMovingScript` |
| `Route23CheckForBadgeScript.have_badge` | 214–223 | Text [`_Route23OhThatIsTheBadgeText`](Route23.md#route23ohthatisthebadgetext) + [`_Route23GoRightAheadText`](Route23.md#route23gorightaheadtext) · Next → `Route23ResetToDefaultScript` |
| `Route23PrintOhThatsTheBadgeTextScript` | 226–227 | Text [`_Route23OhThatIsTheBadgeText`](Route23.md#route23ohthatisthebadgetext) + [`_Route23GoRightAheadText`](Route23.md#route23gorightaheadtext) |

## English dialogue

### Route23YouDontHaveTheBadgeYetText

`_Route23YouDontHaveTheBadgeYetText` · [text/Route23.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route23.asm#L1) · `Route23YouDontHaveTheBadgeYetText`

~~~text
You can pass here
only if you have
the <wNameBuffer>!

You don't have the
<wNameBuffer> yet!

You have to have
it to get to
POKéMON LEAGUE!
~~~

### Route23OhThatIsTheBadgeText

`_Route23OhThatIsTheBadgeText` · [text/Route23.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route23.asm#L18) · `Route23OhThatIsTheBadgeText`

~~~text
You can pass here
only if you have
the <wNameBuffer>!

Oh! That is the
<wNameBuffer>!
~~~

### Route23GoRightAheadText

`_Route23GoRightAheadText` · [text/Route23.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route23.asm#L31) · `Route23OhThatIsTheBadgeText`

~~~text
OK then! Please,
go right ahead!
~~~

### Route23VictoryRoadGateSignText

`_Route23VictoryRoadGateSignText` · [text/Route23.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route23.asm#L38) · `Route23VictoryRoadGateSignText`

~~~text
VICTORY ROAD GATE
- POKéMON LEAGUE
~~~

## Exits and connections

Sources · `data/maps/objects/Route23.asm` and `data/maps/headers/Route23.asm`

North → [IndigoPlateau](IndigoPlateau.md) · South → [Route22](Route22.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 7, 139 | [Route22Gate](Route22Gate.md) | 3 |
| 2 | 8, 139 | [Route22Gate](Route22Gate.md) | 4 |
| 3 | 4, 31 | [VictoryRoad1F](VictoryRoad1F.md) | 1 |
| 4 | 14, 31 | [VictoryRoad2F](VictoryRoad2F.md) | 2 |
