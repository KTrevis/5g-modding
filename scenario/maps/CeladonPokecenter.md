# CeladonPokecenter

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `CELADONPOKECENTER_NURSE` | Stationary, facing south | `TEXT_CELADONPOKECENTER_NURSE` | `CeladonPokecenterNurseText` |
| 7, 3 | `CELADONPOKECENTER_GENTLEMAN` | Walks east–west | `TEXT_CELADONPOKECENTER_GENTLEMAN` | [`CeladonPokecenterGentlemanText`](CeladonPokecenter.md#celadonpokecentergentlemantext) |
| 10, 5 | `CELADONPOKECENTER_BEAUTY` | Walk, all directions | `TEXT_CELADONPOKECENTER_BEAUTY` | [`CeladonPokecenterBeautyText`](CeladonPokecenter.md#celadonpokecenterbeautytext) |
| 11, 2 | `CELADONPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_CELADONPOKECENTER_LINK_RECEPTIONIST` | `CeladonPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/CeladonPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeladonPokecenterLinkReceptionistText` | 13 | Shared service `script_cable_club_receptionist` |
| `CeladonPokecenterNurseText` | 16 | Shared service `script_pokecenter_nurse` |

## English dialogue

### CeladonPokecenterGentlemanText

`_CeladonPokecenterGentlemanText` · [text/CeladonPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonPokecenter.asm#L1) · `CeladonPokecenterGentlemanText`

~~~text
POKé FLUTE awakens
POKéMON with a
sound that only
they can hear!
~~~

### CeladonPokecenterBeautyText

`_CeladonPokecenterBeautyText` · [text/CeladonPokecenter.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonPokecenter.asm#L8) · `CeladonPokecenterBeautyText`

~~~text
I rode uphill on
CYCLING ROAD from
FUCHSIA!
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonPokecenter.asm` and `data/maps/headers/CeladonPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 6 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 6 |
