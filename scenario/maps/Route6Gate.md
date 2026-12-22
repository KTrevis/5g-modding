# Route6Gate

[Routes 5 to 8](../passages.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [Guards](SaffronGates.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 6, 2 | `ROUTE6GATE_GUARD` | Stationary, facing west | `TEXT_ROUTE6GATE_GUARD` | `SaffronGateGuardText` |

## Conditions and sequence

### `scripts/Route6Gate.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `Route6GateDefaultScript` | 14–34 | Check `BIT_GAVE_SAFFRON_GUARDS_DRINK` → active: return · See `.PlayerInCoordsArray` · Test Position → off zone: back · Facing `PLAYER_DIR_RIGHT` · Consumption of drink · If not zero → `.have_drink` |
| `Route6GateDefaultScript` | 14–34 | Text `SaffronGateGuardGeeImThirstyText` · To `Route6GateMovePlayerDownScript` · Next → `Route6GatePlayerMovingScript` |
| `Route6GateDefaultScript.have_drink` | 36–40 | Set `BIT_GAVE_SAFFRON_GUARDS_DRINK` · Text `SaffronGateGuardGiveDrinkText` |
| `Route6GateDefaultScript.PlayerInCoordsArray` | 43–45 | Boxes (3, 2), (4, 2) |
| `Route6GateMovePlayerDownScript` | 58–67 | Set `BIT_SCRIPTED_MOVEMENT_STATE` · Directorate `PAD_DOWN` |

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/Route6Gate.asm` and `data/maps/headers/Route6Gate.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 5 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 4, 5 | Dynamic return (`LAST_MAP`) | 3 |
| 3 | 3, 0 | Dynamic return (`LAST_MAP`) | 2 |
| 4 | 4, 0 | Dynamic return (`LAST_MAP`) | 2 |
