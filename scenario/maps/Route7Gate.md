# Route7Gate

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [Guards](SaffronGates.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `ROUTE7GATE_GUARD` | Stationary, facing south | `TEXT_ROUTE7GATE_GUARD` | `SaffronGateGuardText` |

## Conditions and sequence

### `scripts/Route7Gate.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route7GateMovePlayerLeftScript` | 14–23 | Set `BIT_SCRIPTED_MOVEMENT_STATE` · Directorate `PAD_LEFT` |
| `Route7DefaultScript` | 26–46 | Check `BIT_GAVE_SAFFRON_GUARDS_DRINK` → active: return · See `.PlayerInCoordsArray` · Test Position → off zone: back · Facing `PLAYER_DIR_UP` · Consumption of drink · If not zero → `.have_drink` |
| `Route7DefaultScript` | 26–46 | Text `SaffronGateGuardGeeImThirstyText` · To `Route7GateMovePlayerLeftScript` · Next → `Route7PlayerMovingScript` |
| `Route7DefaultScript.have_drink` | 48–53 | Text `SaffronGateGuardGiveDrinkText` · Set `BIT_GAVE_SAFFRON_GUARDS_DRINK` |
| `Route7DefaultScript.PlayerInCoordsArray` | 56–58 | Boxes (3, 3), (3, 4) |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/Route7Gate.asm` and `data/maps/headers/Route7Gate.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 0, 3 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 0, 4 | Dynamic return (`LAST_MAP`) | 4 |
| 3 | 5, 3 | Dynamic return (`LAST_MAP`) | 1 |
| 4 | 5, 4 | Dynamic return (`LAST_MAP`) | 2 |
