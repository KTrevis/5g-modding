# RockTunnelPokecenter

[Route 11, Diglett's Cave and the Rock Tunnel](../rock-tunnel.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `ROCKTUNNELPOKECENTER_NURSE` | Stationary, facing south | `TEXT_ROCKTUNNELPOKECENTER_NURSE` | `RockTunnelPokecenterNurseText` |
| 7, 3 | `ROCKTUNNELPOKECENTER_GENTLEMAN` | Walks east–west | `TEXT_ROCKTUNNELPOKECENTER_GENTLEMAN` | [`RockTunnelPokecenterGentlemanText`](RockTunnelPokecenter.md#rocktunnelpokecentergentlemantext) |
| 2, 5 | `ROCKTUNNELPOKECENTER_FISHER` | Stationary, any direction | `TEXT_ROCKTUNNELPOKECENTER_FISHER` | [`RockTunnelPokecenterFisherText`](RockTunnelPokecenter.md#rocktunnelpokecenterfishertext) |
| 11, 2 | `ROCKTUNNELPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_ROCKTUNNELPOKECENTER_LINK_RECEPTIONIST` | `RockTunnelPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/RockTunnelPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `RockTunnelPokecenterNurseText` | 13 | Shared service `script_pokecenter_nurse` |
| `RockTunnelPokecenterLinkReceptionistText` | 24 | Shared service `script_cable_club_receptionist` |

## English dialogue

### RockTunnelPokecenterGentlemanText

`_RockTunnelPokecenterGentlemanText` · [text/RockTunnelPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelPokecenter.asm#L1) · `RockTunnelPokecenterGentlemanText`

~~~text
The element types
of POKéMON make
them stronger
than some types
and weaker than
others!
~~~

### RockTunnelPokecenterFisherText

`_RockTunnelPokecenterFisherText` · [text/RockTunnelPokecenter.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/RockTunnelPokecenter.asm#L10) · `RockTunnelPokecenterFisherText`

~~~text
I sold a useless
NUGGET for ¥5000!
~~~

## Exits and connections

Sources · `data/maps/objects/RockTunnelPokecenter.asm` and `data/maps/headers/RockTunnelPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 1 |
