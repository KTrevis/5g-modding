# PewterPokecenter

[Route 2, Viridian Forest and Pewter City](../pewter.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `PEWTERPOKECENTER_NURSE` | Stationary, facing south | `TEXT_PEWTERPOKECENTER_NURSE` | `PewterPokecenterNurseText` |
| 11, 7 | `PEWTERPOKECENTER_GENTLEMAN` | Stationary, facing west | `TEXT_PEWTERPOKECENTER_GENTLEMAN` | [`PewterPokecenterGentlemanText`](PewterPokecenter.md#pewterpokecentergentlemantext) |
| 1, 3 | `PEWTERPOKECENTER_JIGGLYPUFF` | Stationary, facing south | `TEXT_PEWTERPOKECENTER_JIGGLYPUFF` | [`PewterPokecenterJigglypuffText`](PewterPokecenter.md#pewterpokecenterjigglypufftext) |
| 11, 2 | `PEWTERPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_PEWTERPOKECENTER_LINK_RECEPTIONIST` | `PewterPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/PewterPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `PewterPokecenterNurseText` | 13 | Shared service `script_pokecenter_nurse` |
| [`PewterPokecenterJigglypuffText`](PewterPokecenter.md#pewterpokecenterjigglypufftext) | 20–37 | Text [`_PewterPokecenterJigglypuffText`](PewterPokecenter.md#pewterpokecenterjigglypufftext) |
| `PewterPokecenterLinkReceptionistText` | 87 | Shared service `script_cable_club_receptionist` |

## English dialogue

### PewterPokecenterGentlemanText

`_PewterPokecenterGentlemanText` · [text/PewterPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterPokecenter.asm#L1) · `PewterPokecenterGentlemanText`

~~~text
What!?

TEAM ROCKET is
at MT.MOON? Huh?
I'm on the phone!

Scram!
~~~

### PewterPokecenterJigglypuffText

`_PewterPokecenterJigglypuffText` · [text/PewterPokecenter.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterPokecenter.asm#L11) · `PewterPokecenterJigglypuffText.Text`

~~~text
JIGGLYPUFF: Puu
pupuu!
~~~

## Exits and connections

Sources · `data/maps/objects/PewterPokecenter.asm` and `data/maps/headers/PewterPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 7 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 7 |
