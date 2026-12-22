# CeruleanPokecenter

[Cerulean City](../cerulean.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `CERULEANPOKECENTER_NURSE` | Stationary, facing south | `TEXT_CERULEANPOKECENTER_NURSE` | `CeruleanPokecenterNurseText` |
| 10, 5 | `CERULEANPOKECENTER_SUPER_NERD` | Walk, all directions | `TEXT_CERULEANPOKECENTER_SUPER_NERD` | [`CeruleanPokecenterSuperNerdText`](CeruleanPokecenter.md#ceruleanpokecentersupernerdtext) |
| 4, 3 | `CERULEANPOKECENTER_GENTLEMAN` | Stationary, facing south | `TEXT_CERULEANPOKECENTER_GENTLEMAN` | [`CeruleanPokecenterGentlemanText`](CeruleanPokecenter.md#ceruleanpokecentergentlemantext) |
| 11, 2 | `CERULEANPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_CERULEANPOKECENTER_LINK_RECEPTIONIST` | `CeruleanPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/CeruleanPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeruleanPokecenterLinkReceptionistText` | 13 | Shared service `script_cable_club_receptionist` |
| `CeruleanPokecenterNurseText` | 16 | Shared service `script_pokecenter_nurse` |

## English dialogue

### CeruleanPokecenterSuperNerdText

`_CeruleanPokecenterSuperNerdText` · [text/CeruleanPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanPokecenter.asm#L1) · `CeruleanPokecenterSuperNerdText`

~~~text
That BILL!

I heard that
he'll do whatever
it takes to get
rare POKéMON!
~~~

### CeruleanPokecenterGentlemanText

`_CeruleanPokecenterGentlemanText` · [text/CeruleanPokecenter.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanPokecenter.asm#L10) · `CeruleanPokecenterGentlemanText`

~~~text
Have you heard
about BILL?

Everyone calls
him a POKéMANIAC!

I think people
are just jealous
of BILL, though.

Who wouldn't want
to boast about
their POKéMON?
~~~

## Exits and connections

Sources · `data/maps/objects/CeruleanPokecenter.asm` and `data/maps/headers/CeruleanPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 3 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 3 |
