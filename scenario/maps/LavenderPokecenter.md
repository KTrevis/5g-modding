# LavenderPokecenter

[Lavender Town](../lavender.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `LAVENDERPOKECENTER_NURSE` | Stationary, facing south | `TEXT_LAVENDERPOKECENTER_NURSE` | `LavenderPokecenterNurseText` |
| 5, 3 | `LAVENDERPOKECENTER_GENTLEMAN` | Stationary, any direction | `TEXT_LAVENDERPOKECENTER_GENTLEMAN` | [`LavenderPokecenterGentlemanText`](LavenderPokecenter.md#lavenderpokecentergentlemantext) |
| 2, 6 | `LAVENDERPOKECENTER_LITTLE_GIRL` | Walks north–south | `TEXT_LAVENDERPOKECENTER_LITTLE_GIRL` | [`LavenderPokecenterLittleGirlText`](LavenderPokecenter.md#lavenderpokecenterlittlegirltext) |
| 11, 2 | `LAVENDERPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_LAVENDERPOKECENTER_LINK_RECEPTIONIST` | `LavenderPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/LavenderPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `LavenderPokecenterLinkReceptionistText` | 13 | Shared service `script_cable_club_receptionist` |
| `LavenderPokecenterNurseText` | 16 | Shared service `script_pokecenter_nurse` |

## English dialogue

### LavenderPokecenterGentlemanText

`_LavenderPokecenterGentlemanText` · [text/LavenderPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderPokecenter.asm#L1) · `LavenderPokecenterGentlemanText`

~~~text
TEAM ROCKET will
do anything for
the sake of gold!
~~~

### LavenderPokecenterLittleGirlText

`_LavenderPokecenterLittleGirlText` · [text/LavenderPokecenter.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/LavenderPokecenter.asm#L7) · `LavenderPokecenterLittleGirlText`

~~~text
I saw CUBONE's
mother die trying
to escape from
TEAM ROCKET!
~~~

## Exits and connections

Sources · `data/maps/objects/LavenderPokecenter.asm` and `data/maps/headers/LavenderPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 1 |
