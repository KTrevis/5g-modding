# FuchsiaBillsGrandpasHouse

[Fuchsia City](../fuchsia.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 3 | `FUCHSIABILLSGRANDPASHOUSE_MIDDLE_AGED_WOMAN` | Stationary, facing east | `TEXT_FUCHSIABILLSGRANDPASHOUSE_MIDDLE_AGED_WOMAN` | [`FuchsiaBillsGrandpasHouseMiddleAgedWomanText`](FuchsiaBillsGrandpasHouse.md#fuchsiabillsgrandpashousemiddleagedwomantext) |
| 7, 2 | `FUCHSIABILLSGRANDPASHOUSE_BILLS_GRANDPA` | Stationary, facing north | `TEXT_FUCHSIABILLSGRANDPASHOUSE_BILLS_GRANDPA` | [`FuchsiaBillsGrandpasHouseBillsGrandpaText`](FuchsiaBillsGrandpasHouse.md#fuchsiabillsgrandpashousebillsgrandpatext) |
| 5, 5 | `FUCHSIABILLSGRANDPASHOUSE_YOUNGSTER` | Stationary, any direction | `TEXT_FUCHSIABILLSGRANDPASHOUSE_YOUNGSTER` | [`FuchsiaBillsGrandpasHouseYoungsterText`](FuchsiaBillsGrandpasHouse.md#fuchsiabillsgrandpashouseyoungstertext) |

## Conditions and sequence

The local script has no special state changes or movements. See shared interactions and services.

## English dialogue

### FuchsiaBillsGrandpasHouseMiddleAgedWomanText

`_FuchsiaBillsGrandpasHouseMiddleAgedWomanText` · [text/FuchsiaBillsGrandpasHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaBillsGrandpasHouse.asm#L1) · `FuchsiaBillsGrandpasHouseMiddleAgedWomanText`

~~~text
SAFARI ZONE's
WARDEN is old,
but still active!

All his teeth are
false, though.
~~~

### FuchsiaBillsGrandpasHouseBillsGrandpaText

`_FuchsiaBillsGrandpasHouseBillsGrandpaText` · [text/FuchsiaBillsGrandpasHouse.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaBillsGrandpasHouse.asm#L10) · `FuchsiaBillsGrandpasHouseBillsGrandpaText`

~~~text
Hmm? You've met
BILL?

He's my grandson!

He always liked
collecting things
even as a child!
~~~

### FuchsiaBillsGrandpasHouseYoungsterText

`_FuchsiaBillsGrandpasHouseYoungsterText` · [text/FuchsiaBillsGrandpasHouse.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaBillsGrandpasHouse.asm#L21) · `FuchsiaBillsGrandpasHouseYoungsterText`

~~~text
BILL files his
own POKéMON data
on his PC!

Did he show you?
~~~

## Exits and connections

Sources · `data/maps/objects/FuchsiaBillsGrandpasHouse.asm` and `data/maps/headers/FuchsiaBillsGrandpasHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 2 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 2 |
