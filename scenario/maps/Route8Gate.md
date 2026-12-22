# Route8Gate

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [Guards](SaffronGates.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 1 | `ROUTE8GATE_GUARD` | Stationary, facing south | `TEXT_ROUTE8GATE_GUARD` | `SaffronGateGuardText` |

## Conditions and sequence

### `scripts/Route8Gate.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route8GateMovePlayerRightScript` | 13–22 | Set `BIT_SCRIPTED_MOVEMENT_STATE` · Directorate `PAD_RIGHT` |
| `Route8GateDefaultScript` | 25–45 | Check `BIT_GAVE_SAFFRON_GUARDS_DRINK` → active: return · See `.PlayerInCoordsArray` · Test Position → off zone: back · Facing `PLAYER_DIR_LEFT` · Consumption of drink · If not zero → `.have_drink` |
| `Route8GateDefaultScript` | 25–45 | Text `SaffronGateGuardGeeImThirstyText` · To `Route8GateMovePlayerRightScript` · Next → `Route8GatePlayerMovingScript` |
| `Route8GateDefaultScript.have_drink` | 47–51 | Set `BIT_GAVE_SAFFRON_GUARDS_DRINK` · Text `SaffronGateGuardGiveDrinkText` |
| `Route8GateDefaultScript.PlayerInCoordsArray` | 54–56 | Boxes (2, 3), (2, 4) |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/Route8Gate.asm` and `data/maps/headers/Route8Gate.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 3 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 0, 4 | Dynamic return (`LAST_MAP`) | 2 |
| 3 | 5, 3 | Dynamic return (`LAST_MAP`) | 3 |
| 4 | 5, 4 | Dynamic return (`LAST_MAP`) | 4 |
