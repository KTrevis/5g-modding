# MtMoonPokecenter

[Routes 3 and 4](../mt-moon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [`_PokemonCenterWelcomeText`](text_4.md#pokemoncenterwelcometext) · [`_CableClubNPCWelcomeText`](text_4.md#cableclubnpcwelcometext) · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 3, 1 | `MTMOONPOKECENTER_NURSE` | Stationary, facing south | `TEXT_MTMOONPOKECENTER_NURSE` | `MtMoonPokecenterNurseText` |
| 4, 3 | `MTMOONPOKECENTER_YOUNGSTER` | Stationary, facing north | `TEXT_MTMOONPOKECENTER_YOUNGSTER` | [`MtMoonPokecenterYoungsterText`](MtMoonPokecenter.md#mtmoonpokecenteryoungstertext) |
| 7, 3 | `MTMOONPOKECENTER_GENTLEMAN` | Stationary, facing north | `TEXT_MTMOONPOKECENTER_GENTLEMAN` | [`MtMoonPokecenterGentlemanText`](MtMoonPokecenter.md#mtmoonpokecentergentlemantext) |
| 10, 6 | `MTMOONPOKECENTER_MAGIKARP_SALESMAN` | Walks east–west | `TEXT_MTMOONPOKECENTER_MAGIKARP_SALESMAN` | [`MtMoonPokecenterMagikarpSalesmanText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext) |
| 7, 2 | `MTMOONPOKECENTER_CLIPBOARD` | Stationary, any direction | `TEXT_MTMOONPOKECENTER_CLIPBOARD` | [`MtMoonPokecenterClipboardText`](MtMoonPokecenter.md#mtmoonpokecenterclipboardtext) |
| 11, 2 | `MTMOONPOKECENTER_LINK_RECEPTIONIST` | Stationary, facing south | `TEXT_MTMOONPOKECENTER_LINK_RECEPTIONIST` | `MtMoonPokecenterLinkReceptionistText` |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 4 | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` |
| 13, 3 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/MtMoonPokecenter.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `MtMoonPokecenterNurseText` | 15 | Shared service `script_pokecenter_nurse` |
| [`MtMoonPokecenterMagikarpSalesmanText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext) | 26–45 | Check `EVENT_BOUGHT_MAGIKARP` → selected: `.alreadyBoughtMagikarp` · Text [`_MtMoonPokecenterMagikarpSalesmanIGotADealText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.choseNo` · Check balance |
| [`MtMoonPokecenterMagikarpSalesmanText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmanigotadealtext) | 26–45 | Text [`_MtMoonPokecenterMagikarpSalesmanNoMoneyText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmannomoneytext) · To `.printText` |
| `MtMoonPokecenterMagikarpSalesmanText.enoughMoney` | 47–63 | Offer `MAGIKARP` niv. 5 · Set `EVENT_BOUGHT_MAGIKARP` |
| `MtMoonPokecenterMagikarpSalesmanText.choseNo` | 65–66 | Text [`_MtMoonPokecenterMagikarpSalesmanNoText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmannotext) · To `.printText` |
| `MtMoonPokecenterMagikarpSalesmanText.alreadyBoughtMagikarp` | 68 | Text [`_MtMoonPokecenterMagikarpSalesmanNoRefundsText`](MtMoonPokecenter.md#mtmoonpokecentermagikarpsalesmannorefundstext) |
| `MtMoonPokecenterLinkReceptionistText` | 95 | Shared service `script_cable_club_receptionist` |

## English dialogue

### MtMoonPokecenterYoungsterText

`_MtMoonPokecenterYoungsterText` · [text/MtMoonPokecenter.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L1) · `MtMoonPokecenterYoungsterText`

~~~text
I've 6 POKé BALLs
set in my belt.

At most, you can
carry 6 POKéMON.
~~~

### MtMoonPokecenterGentlemanText

`_MtMoonPokecenterGentlemanText` · [text/MtMoonPokecenter.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L9) · `MtMoonPokecenterGentlemanText`

~~~text
TEAM ROCKET
attacks CERULEAN
citizens...

TEAM ROCKET is
always in the
news!
~~~

### MtMoonPokecenterMagikarpSalesmanIGotADealText

`_MtMoonPokecenterMagikarpSalesmanIGotADealText` · [text/MtMoonPokecenter.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L19) · `MtMoonPokecenterMagikarpSalesmanText.IGotADealText`

~~~text
MAN: Hello, there!
Have I got a deal
just for you!

I'll let you have
a swell MAGIKARP
for just ¥500!
What do you say?
~~~

### MtMoonPokecenterMagikarpSalesmanNoText

`_MtMoonPokecenterMagikarpSalesmanNoText` · [text/MtMoonPokecenter.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L30) · `MtMoonPokecenterMagikarpSalesmanText.NoText`

~~~text
No? I'm only
doing this as a
favor to you!
~~~

### MtMoonPokecenterMagikarpSalesmanNoMoneyText

`_MtMoonPokecenterMagikarpSalesmanNoMoneyText` · [text/MtMoonPokecenter.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L36) · `MtMoonPokecenterMagikarpSalesmanText.NoMoneyText`

~~~text
You'll need more
money than that!
~~~

### MtMoonPokecenterMagikarpSalesmanNoRefundsText

`_MtMoonPokecenterMagikarpSalesmanNoRefundsText` · [text/MtMoonPokecenter.asm:41](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L41) · `MtMoonPokecenterMagikarpSalesmanText.NoRefundsText`

~~~text
MAN: Well, I don't
give refunds!
~~~

### MtMoonPokecenterClipboardText

`_MtMoonPokecenterClipboardText` · [text/MtMoonPokecenter.asm:46](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/MtMoonPokecenter.asm#L46) · `MtMoonPokecenterClipboardText`

*Employed empty in Gen I version.*

## Exits and connections

Sources · `data/maps/objects/MtMoonPokecenter.asm` and `data/maps/headers/MtMoonPokecenter.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 1 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 1 |
