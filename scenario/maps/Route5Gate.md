# Route5Gate

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [Guards](SaffronGates.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 3 | `ROUTE5GATE_GUARD` | Stationary, facing east | `TEXT_ROUTE5GATE_GUARD` | `SaffronGateGuardText` |

## Conditions and sequence

### `scripts/Route5Gate.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route5GateMovePlayerUpScript` | 13–17 | Directorate `PAD_UP` · Impaired procedure |
| `Route5GateDefaultScript` | 20–40 | Check `BIT_GAVE_SAFFRON_GUARDS_DRINK` → active: return · See `.PlayerInCoordsArray` · Test Position → off zone: back · Facing `PLAYER_DIR_LEFT` · Consumption of drink · If not zero → `.have_drink` |
| `Route5GateDefaultScript` | 20–40 | Text [`_SaffronGateGuardGeeImThirstyText`](SaffronGates.md#saffrongateguardgeeimthirstytext) · To `Route5GateMovePlayerUpScript` · Next → `Route5GatePlayerMovingScript` |
| `Route5GateDefaultScript.have_drink` | 42–47 | Text [`_SaffronGateGuardImParchedText`](SaffronGates.md#saffrongateguardimparchedtext) + [`_SaffronGateGuardYouCanGoOnThroughText`](SaffronGates.md#saffrongateguardyoucangoonthroughtext) · Set `BIT_GAVE_SAFFRON_GUARDS_DRINK` |
| `Route5GateDefaultScript.PlayerInCoordsArray` | 50–52 | Boxes (3, 3), (4, 3) |
| `SaffronGateGuardText` | 71–84 | Check `BIT_GAVE_SAFFRON_GUARDS_DRINK` → active: `.thanks_for_drink` · Consumption of drink · If not zero → `.have_drink` · Text [`_SaffronGateGuardGeeImThirstyText`](SaffronGates.md#saffrongateguardgeeimthirstytext) · To `Route5GateMovePlayerUpScript` · Next → `Route5GatePlayerMovingScript` |
| `SaffronGateGuardText.have_drink` | 87–91 | Text [`_SaffronGateGuardImParchedText`](SaffronGates.md#saffrongateguardimparchedtext) + [`_SaffronGateGuardYouCanGoOnThroughText`](SaffronGates.md#saffrongateguardyoucangoonthroughtext) · Set `BIT_GAVE_SAFFRON_GUARDS_DRINK` |
| `SaffronGateGuardText.thanks_for_drink` | 94–96 | Text [`_SaffronGateGuardThanksForTheDrinkText`](SaffronGates.md#saffrongateguardthanksforthedrinktext) |

## References to other texts

[`_SaffronGateGuardGeeImThirstyText`](SaffronGates.md#saffrongateguardgeeimthirstytext) · [`_SaffronGateGuardImParchedText`](SaffronGates.md#saffrongateguardimparchedtext) · [`_SaffronGateGuardYouCanGoOnThroughText`](SaffronGates.md#saffrongateguardyoucangoonthroughtext) · [`_SaffronGateGuardThanksForTheDrinkText`](SaffronGates.md#saffrongateguardthanksforthedrinktext)

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/Route5Gate.asm` and `data/maps/headers/Route5Gate.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 5 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 4, 5 | Dynamic return (`LAST_MAP`) | 3 |
| 3 | 3, 0 | Dynamic return (`LAST_MAP`) | 2 |
| 4 | 4, 0 | Dynamic return (`LAST_MAP`) | 1 |
