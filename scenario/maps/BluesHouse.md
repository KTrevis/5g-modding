# BluesHouse

[Pallet Town](../pallet-town.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 2, 3 | `BLUESHOUSE_DAISY1` · initially visible (`TOGGLE_DAISY_SITTING`) | Stationary, facing east | `TEXT_BLUESHOUSE_DAISY_SITTING` | `BluesHouseDaisySittingText` |
| 6, 4 | `BLUESHOUSE_DAISY2` · initially hidden (`TOGGLE_DAISY_WALKING`) · item `0` | Walks north–south | `TEXT_BLUESHOUSE_DAISY_WALKING` | [`BluesHouseDaisyWalkingText`](BluesHouse.md#blueshousedaisywalkingtext) |
| 3, 3 | `BLUESHOUSE_TOWN_MAP` · initially visible (`TOGGLE_TOWN_MAP`) · item `0` | Stationary, any direction | `TEXT_BLUESHOUSE_TOWN_MAP` | [`BluesHouseTownMapText`](BluesHouse.md#blueshousetownmaptext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 0, 1 | `PrintBookcaseText` | `SPRITE_FACING_UP` |
| 1, 1 | `PrintBookcaseText` | `SPRITE_FACING_UP` |
| 7, 1 | `PrintBookcaseText` | `SPRITE_FACING_UP` |

## Conditions and sequence

### `scripts/BluesHouse.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `BluesHouseDefaultScript` | 13–16 | Set `EVENT_ENTERED_BLUES_HOUSE` · Next → `BluesHouseNoopScript` |
| `BluesHouseDaisySittingText` | 28–35 | Check `EVENT_GOT_TOWN_MAP` → initially set: `.got_town_map` · Check `EVENT_GOT_POKEDEX` → initially set: `.give_town_map` · Text [`_BluesHouseDaisyRivalAtLabText`](BluesHouse.md#blueshousedaisyrivalatlabtext) |
| `BluesHouseDaisySittingText.give_town_map` | 38–49 | Text [`_BluesHouseDaisyOfferMapText`](BluesHouse.md#blueshousedaisyoffermaptext) · Offer `TOWN_MAP` × 1 → failure: `.bag_full` · Hide `TOGGLE_TOWN_MAP` · Text [`_GotMapText`](BluesHouse.md#gotmaptext) · Set `EVENT_GOT_TOWN_MAP` |
| `BluesHouseDaisySittingText.got_town_map` | 52–54 | Text [`_BluesHouseDaisyUseMapText`](BluesHouse.md#blueshousedaisyusemaptext) |
| `BluesHouseDaisySittingText.bag_full` | 57–58 | Text [`_BluesHouseDaisyBagFullText`](BluesHouse.md#blueshousedaisybagfulltext) |

## English dialogue

### BluesHouseDaisyRivalAtLabText

`_BluesHouseDaisyRivalAtLabText` · [text/BluesHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L1) · `BluesHouseDaisyRivalAtLabText`

~~~text
Hi <PLAYER>!
<RIVAL> is out at
Grandpa's lab.
~~~

### BluesHouseDaisyOfferMapText

`_BluesHouseDaisyOfferMapText` · [text/BluesHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L7) · `BluesHouseDaisyOfferMapText`

~~~text
Grandpa asked you
to run an errand?
Here, this will
help you!
~~~

### GotMapText

`_GotMapText` · [text/BluesHouse.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L14) · `GotMapText`

~~~text
<PLAYER> got a
<wStringBuffer>!
~~~

### BluesHouseDaisyBagFullText

`_BluesHouseDaisyBagFullText` · [text/BluesHouse.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L21) · `BluesHouseDaisyBagFullText`

~~~text
You have too much
stuff with you.
~~~

### BluesHouseDaisyUseMapText

`_BluesHouseDaisyUseMapText` · [text/BluesHouse.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L26) · `BluesHouseDaisyUseMapText`

~~~text
Use the TOWN MAP
to find out where
you are.
~~~

### BluesHouseDaisyWalkingText

`_BluesHouseDaisyWalkingText` · [text/BluesHouse.asm:32](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L32) · `BluesHouseDaisyWalkingText`

~~~text
POKéMON are living
things! If they
get tired, give
them a rest!
~~~

### BluesHouseTownMapText

`_BluesHouseTownMapText` · [text/BluesHouse.asm:39](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BluesHouse.asm#L39) · `BluesHouseTownMapText`

~~~text
It's a big map!
This is useful!
~~~

## Exits and connections

Sources · `data/maps/objects/BluesHouse.asm` and `data/maps/headers/BluesHouse.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 2 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 2 |
