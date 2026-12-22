# CinnabarPokecenter

[Cinnabar Island](../cinnabar-island.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `CINNABARPOKECENTER_NURSE` | Stationary, facing south | `TEXT_CINNABARPOKECENTER_NURSE` | `CinnabarPokecenterNurseText` |
| 9, 4 | `CINNABARPOKECENTER_COOLTRAINER_F` | Walk, all directions | `TEXT_CINNABARPOKECENTER_COOLTRAINER_F` | [`CinnabarPokecenterCooltrainerFText`](CinnabarPokecenter.md#cinnabarpokecentercooltrainerftext) |
| 2, 6 | `CINNABARPOKECENTER_GENTLEMAN` | Stationary, any direction | `TEXT_CINNABARPOKECENTER_GENTLEMAN` | [`CinnabarPokecenterGentlemanText`](CinnabarPokecenter.md#cinnabarpokecentergentlemantext) |
| 11, 2 | `CINNABARPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_CINNABARPOKECENTER_LINK_RECEPTIONIST` | `CinnabarPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_UP` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/CinnabarPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CinnabarPokecenterNurseText` | 13 | Shared service `script_pokecenter_nurse` |
| `CinnabarPokecenterLinkReceptionistText` | 24 | Shared service `script_cable_club_receptionist` |

## English dialogue

### CinnabarPokecenterCooltrainerFText

`_CinnabarPokecenterCooltrainerFText` · [text/CinnabarPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarPokecenter.asm#L1) · `CinnabarPokecenterCooltrainerFText`

~~~text
You can cancel
evolution.

When a POKéMON is
evolving, you can
stop it and leave
it the way it is.
~~~

### CinnabarPokecenterGentlemanText

`_CinnabarPokecenterGentlemanText` · [text/CinnabarPokecenter.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarPokecenter.asm#L11) · `CinnabarPokecenterGentlemanText`

~~~text
Do you have any
friends?

POKéMON you get
in trades grow
very quickly.

I think it's
worth a try!
~~~

## Exits and connections

Sources · `data/maps/objects/CinnabarPokecenter.asm` and `data/maps/headers/CinnabarPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 4 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 4 |
