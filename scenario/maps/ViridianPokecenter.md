# ViridianPokecenter

[Viridian City](../viridian.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `VIRIDIANPOKECENTER_NURSE` | Stationary, facing south | `TEXT_VIRIDIANPOKECENTER_NURSE` | `ViridianPokecenterNurseText` |
| 10, 5 | `VIRIDIANPOKECENTER_GENTLEMAN` | Walks north–south | `TEXT_VIRIDIANPOKECENTER_GENTLEMAN` | [`ViridianPokecenterGentlemanText`](ViridianPokecenter.md#viridianpokecentergentlemantext) |
| 4, 3 | `VIRIDIANPOKECENTER_COOLTRAINER_M` | Stationary, any direction | `TEXT_VIRIDIANPOKECENTER_COOLTRAINER_M` | [`ViridianPokecenterCooltrainerMText`](ViridianPokecenter.md#viridianpokecentercooltrainermtext) |
| 11, 2 | `VIRIDIANPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_VIRIDIANPOKECENTER_LINK_RECEPTIONIST` | `ViridianPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/ViridianPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `ViridianPokecenterNurseText` | 13 | Shared service `script_pokecenter_nurse` |
| `ViridianPokecenterLinkReceptionistText` | 24 | Shared service `script_cable_club_receptionist` |

## English dialogue

### ViridianPokecenterGentlemanText

`_ViridianPokecenterGentlemanText` · [text/ViridianPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianPokecenter.asm#L1) · `ViridianPokecenterGentlemanText`

~~~text
You can use that
PC in the corner.

The receptionist
told me. So kind!
~~~

### ViridianPokecenterCooltrainerMText

`_ViridianPokecenterCooltrainerMText` · [text/ViridianPokecenter.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianPokecenter.asm#L9) · `ViridianPokecenterCooltrainerMText`

~~~text
There's a POKéMON
CENTER in every
town ahead.

They don't charge
any money either!
~~~

## Exits and connections

Sources · `data/maps/objects/ViridianPokecenter.asm` and `data/maps/headers/ViridianPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 1 |
