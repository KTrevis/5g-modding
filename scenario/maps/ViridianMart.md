# ViridianMart

[Viridian City](../viridian.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 0, 5 | `VIRIDIANMART_CLERK` | Stationary, facing east | `TEXT_VIRIDIANMART_CLERK` | [`ViridianMartClerkSayHiToOakText`](ViridianMart.md#viridianmartclerksayhitooaktext) then `ViridianMartClerkText` After delivery |
| 5, 5 | `VIRIDIANMART_YOUNGSTER` | Walks north–south | `TEXT_VIRIDIANMART_YOUNGSTER` | [`ViridianMartYoungsterText`](ViridianMart.md#viridianmartyoungstertext) |
| 3, 3 | `VIRIDIANMART_COOLTRAINER_M` | Stationary, any direction | `TEXT_VIRIDIANMART_COOLTRAINER_M` | [`ViridianMartCooltrainerMText`](ViridianMart.md#viridianmartcooltrainermtext) |

### Countlers

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Selection of seller](choices.md) · `data/items/marts.asm`

- `ViridianMartClerkText` · POKE BALL, ANTIDOTE, PARLYZ HEAL, BURN HEAL

## Conditions and sequence

### `scripts/ViridianMart.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `ViridianMart_Script` | 2–6 | To `ViridianMartCheckParcelDeliveredScript` |
| `ViridianMartCheckParcelDeliveredScript` | 9–12 | Check `EVENT_OAK_GOT_PARCEL` → initially set: `.delivered_parcel` · See `ViridianMart_TextPointers` |
| `ViridianMartCheckParcelDeliveredScript.delivered_parcel` | 14 | See `ViridianMart_TextPointers2` |
| `ViridianMartDefaultScript` | 29–41 | Text [`_ViridianMartClerkYouCameFromPalletTownText`](ViridianMart.md#viridianmartclerkyoucamefrompallettowntext) · See `.PlayerMovement` · Impaired procedure · Next → `ViridianMartOaksParcelScript` |
| `ViridianMartDefaultScript.PlayerMovement` | 44–46 | Player ↑×2 ← |
| `ViridianMartOaksParcelScript` | 49–60 | Text [`_ViridianMartClerkParcelQuestText`](ViridianMart.md#viridianmartclerkparcelquesttext) · Offer `OAKS_PARCEL` × 1 · Set `EVENT_GOT_OAKS_PARCEL` · Next → `ViridianMartNoopScript` |

## English dialogue

### ViridianMartClerkSayHiToOakText

`_ViridianMartClerkSayHiToOakText` · [text/ViridianMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L1) · `ViridianMartClerkSayHiToOakText`

~~~text
Okay! Say hi to
PROF.OAK for me!
~~~

### ViridianMartClerkYouCameFromPalletTownText

`_ViridianMartClerkYouCameFromPalletTownText` · [text/ViridianMart.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L6) · `ViridianMartClerkYouCameFromPalletTownText`

~~~text
Hey! You came from
PALLET TOWN?
~~~

### ViridianMartClerkParcelQuestText

`_ViridianMartClerkParcelQuestText` · [text/ViridianMart.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L11) · `ViridianMartClerkParcelQuestText`

~~~text
You know PROF.
OAK, right?

His order came in.
Will you take it
to him?

<PLAYER> got
OAK's PARCEL!
~~~

### ViridianMartYoungsterText

`_ViridianMartYoungsterText` · [text/ViridianMart.asm:23](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L23) · `ViridianMartYoungsterText`

~~~text
This shop sells
many ANTIDOTEs.
~~~

### ViridianMartCooltrainerMText

`_ViridianMartCooltrainerMText` · [text/ViridianMart.asm:28](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianMart.asm#L28) · `ViridianMartCooltrainerMText`

~~~text
No! POTIONs are
all sold out.
~~~

## Exits and connections

Sources · `data/maps/objects/ViridianMart.asm` and `data/maps/headers/ViridianMart.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 3, 7 | Dynamic return (`LAST_MAP`) | 2 |
| 2 | 4, 7 | Dynamic return (`LAST_MAP`) | 2 |
