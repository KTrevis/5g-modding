# FuchsiaPokecenter

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `FUCHSIAPOKECENTER_NURSE` | Stationary, facing south | `TEXT_FUCHSIAPOKECENTER_NURSE` | `FuchsiaPokecenterNurseText` |
| 2, 3 | `FUCHSIAPOKECENTER_ROCKER` | Stationary, any direction | `TEXT_FUCHSIAPOKECENTER_ROCKER` | [`FuchsiaPokecenterRockerText`](FuchsiaPokecenter.md#fuchsiapokecenterrockertext) |
| 6, 5 | `FUCHSIAPOKECENTER_COOLTRAINER_F` | Walks east–west | `TEXT_FUCHSIAPOKECENTER_COOLTRAINER_F` | [`FuchsiaPokecenterCooltrainerFText`](FuchsiaPokecenter.md#fuchsiapokecentercooltrainerftext) |
| 11, 2 | `FUCHSIAPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_FUCHSIAPOKECENTER_LINK_RECEPTIONIST` | `FuchsiaPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/FuchsiaPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `FuchsiaPokecenterNurseText` | 13 | Shared service `script_pokecenter_nurse` |
| `FuchsiaPokecenterLinkReceptionistText` | 24 | Shared service `script_cable_club_receptionist` |

## English dialogue

### FuchsiaPokecenterRockerText

`_FuchsiaPokecenterRockerText` · [text/FuchsiaPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaPokecenter.asm#L1) · `FuchsiaPokecenterRockerText`

~~~text
You can't win
with just one
strong POKéMON.

It's tough, but
you have to raise
them evenly.
~~~

### FuchsiaPokecenterCooltrainerFText

`_FuchsiaPokecenterCooltrainerFText` · [text/FuchsiaPokecenter.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaPokecenter.asm#L11) · `FuchsiaPokecenterCooltrainerFText`

~~~text
There's a narrow
trail west of
VIRIDIAN CITY.

It goes to POKéMON
LEAGUE HQ.
The HQ governs
all trainers.
~~~

## Exits and connections

Sources · `data/maps/objects/FuchsiaPokecenter.asm` and `data/maps/headers/FuchsiaPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 3 |
