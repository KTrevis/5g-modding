# SaffronPokecenter

[Saffron City](../saffron.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `SAFFRONPOKECENTER_NURSE` | Stationary, facing south | `TEXT_SAFFRONPOKECENTER_NURSE` | `SaffronPokecenterNurseText` |
| 5, 5 | `SAFFRONPOKECENTER_BEAUTY` | Stationary, any direction | `TEXT_SAFFRONPOKECENTER_BEAUTY` | [`SaffronPokecenterBeautyText`](SaffronPokecenter.md#saffronpokecenterbeautytext) |
| 8, 3 | `SAFFRONPOKECENTER_GENTLEMAN` | Stationary, facing south | `TEXT_SAFFRONPOKECENTER_GENTLEMAN` | [`SaffronPokecenterGentlemanText`](SaffronPokecenter.md#saffronpokecentergentlemantext) |
| 11, 2 | `SAFFRONPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_SAFFRONPOKECENTER_LINK_RECEPTIONIST` | `SaffronPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_UP` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/SaffronPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `SaffronPokecenterNurseText` | 13 | Shared service `script_pokecenter_nurse` |
| `SaffronPokecenterLinkReceptionistText` | 24 | Shared service `script_cable_club_receptionist` |

## English dialogue

### SaffronPokecenterBeautyText

`_SaffronPokecenterBeautyText` · [text/SaffronPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPokecenter.asm#L1) · `SaffronPokecenterBeautyText`

~~~text
POKéMON growth
rates differ from
specie to specie.
~~~

### SaffronPokecenterGentlemanText

`_SaffronPokecenterGentlemanText` · [text/SaffronPokecenter.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SaffronPokecenter.asm#L7) · `SaffronPokecenterGentlemanText`

~~~text
SILPH CO. is very
famous. That's
why it attracted
TEAM ROCKET!
~~~

## Exits and connections

Sources · `data/maps/objects/SaffronPokecenter.asm` and `data/maps/headers/SaffronPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 7 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 7 |
