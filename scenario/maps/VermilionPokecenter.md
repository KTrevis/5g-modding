# VermilionPokecenter

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `VERMILIONPOKECENTER_NURSE` | Stationary, facing south | `TEXT_VERMILIONPOKECENTER_NURSE` | `VermilionPokecenterNurseText` |
| 10, 5 | `VERMILIONPOKECENTER_FISHING_GURU` | Stationary, any direction | `TEXT_VERMILIONPOKECENTER_FISHING_GURU` | [`VermilionPokecenterFishingGuruText`](VermilionPokecenter.md#vermilionpokecenterfishinggurutext) |
| 5, 4 | `VERMILIONPOKECENTER_SAILOR` | Stationary, any direction | `TEXT_VERMILIONPOKECENTER_SAILOR` | [`VermilionPokecenterSailorText`](VermilionPokecenter.md#vermilionpokecentersailortext) |
| 11, 2 | `VERMILIONPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_VERMILIONPOKECENTER_LINK_RECEPTIONIST` | `VermilionPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/VermilionPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `VermilionPokecenterNurseText` | 13 | Shared service `script_pokecenter_nurse` |
| `VermilionPokecenterLinkReceptionistText` | 24 | Shared service `script_cable_club_receptionist` |

## English dialogue

### VermilionPokecenterFishingGuruText

`_VermilionPokecenterFishingGuruText` · [text/VermilionPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPokecenter.asm#L1) · `VermilionPokecenterFishingGuruText`

~~~text
Even if they are
the same level,
POKéMON can have
very different
abilities.

A POKéMON raised
by a trainer is
stronger than one
in the wild.
~~~

### VermilionPokecenterSailorText

`_VermilionPokecenterSailorText` · [text/VermilionPokecenter.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/VermilionPokecenter.asm#L14) · `VermilionPokecenterSailorText`

~~~text
My POKéMON was
poisoned! It
fainted while we
were walking!
~~~

## Exits and connections

Sources · `data/maps/objects/VermilionPokecenter.asm` and `data/maps/headers/VermilionPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 1 |
