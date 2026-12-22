# IndigoPlateau

[Indigo Plateau and Hall of Fame](../league.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 8, 13 | `PrintIndigoPlateauHQText` (inaccessible) | `$ff` |
| 11, 13 | `PrintIndigoPlateauHQText` (inaccessible) | `SPRITE_FACING_DOWN` |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

No text block specific to this map. See shared interactions and possible cross-references.

## Exits and connections

Sources · `data/maps/objects/IndigoPlateau.asm` and `data/maps/headers/IndigoPlateau.asm`

South → [Route23](Route23.md)

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 9, 5 | [IndigoPlateauLobby](IndigoPlateauLobby.md) | 1 |
| 2 | 10, 5 | [IndigoPlateauLobby](IndigoPlateauLobby.md) | 1 |
