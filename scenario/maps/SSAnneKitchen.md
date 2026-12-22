# SSAnneKitchen

[Vermilion City](../vermilion.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 1, 8 | `SSANNEKITCHEN_COOK1` | Walks north–south | `TEXT_SSANNEKITCHEN_COOK1` | [`SSAnneKitchenCook1Text`](SSAnneKitchen.md#ssannekitchencook1text) |
| 5, 8 | `SSANNEKITCHEN_COOK2` | Walks north–south | `TEXT_SSANNEKITCHEN_COOK2` | [`SSAnneKitchenCook2Text`](SSAnneKitchen.md#ssannekitchencook2text) |
| 9, 7 | `SSANNEKITCHEN_COOK3` | Walks north–south | `TEXT_SSANNEKITCHEN_COOK3` | [`SSAnneKitchenCook3Text`](SSAnneKitchen.md#ssannekitchencook3text) |
| 13, 6 | `SSANNEKITCHEN_COOK4` | Stationary, any direction | `TEXT_SSANNEKITCHEN_COOK4` | [`SSAnneKitchenCook4Text`](SSAnneKitchen.md#ssannekitchencook4text) |
| 13, 8 | `SSANNEKITCHEN_COOK5` | Stationary, any direction | `TEXT_SSANNEKITCHEN_COOK5` | [`SSAnneKitchenCook5Text`](SSAnneKitchen.md#ssannekitchencook5text) |
| 13, 10 | `SSANNEKITCHEN_COOK6` | Stationary, any direction | `TEXT_SSANNEKITCHEN_COOK6` | [`SSAnneKitchenCook6Text`](SSAnneKitchen.md#ssannekitchencook6text) |
| 11, 13 | `SSANNEKITCHEN_COOK7` | Stationary, facing north | `TEXT_SSANNEKITCHEN_COOK7` | [`SSAnneKitchenCook7Text`](SSAnneKitchen.md#ssannekitchencook7maincourseistext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 13, 5 | `PrintTrashText` | `SPRITE_FACING_DOWN` |
| 13, 7 | `PrintTrashText` | `SPRITE_FACING_DOWN` |
| 13, 9 | `HiddenItems` | `GREAT_BALL` |

## Conditions and sequence

### `scripts/SSAnneKitchen.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| [`SSAnneKitchenCook7Text`](SSAnneKitchen.md#ssannekitchencook7maincourseistext) | 40–47 | Text [`_SSAnneKitchenCook7MainCourseIsText`](SSAnneKitchen.md#ssannekitchencook7maincourseistext) · Text [`SSAnneKitchenCook7SalmonDuSaladText`](SSAnneKitchen.md#ssannekitchencook7salmondusaladtext) |
| `SSAnneKitchenCook7Text.not_dialog_1` | 49–52 | Text [`SSAnneKitchenCook7EelsAuBarbecueText`](SSAnneKitchen.md#ssannekitchencook7eelsaubarbecuetext) |
| `SSAnneKitchenCook7Text.not_dialog_2` | 54 | Text [`SSAnneKitchenCook7PrimeBeefSteakText`](SSAnneKitchen.md#ssannekitchencook7primebeefsteaktext) |

## English dialogue

### SSAnneKitchenCook1Text

`_SSAnneKitchenCook1Text` · [text/SSAnneKitchen.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L1) · `SSAnneKitchenCook1Text`

~~~text
You, mon petit!
We're busy here!
Out of the way!
~~~

### SSAnneKitchenCook2Text

`_SSAnneKitchenCook2Text` · [text/SSAnneKitchen.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L7) · `SSAnneKitchenCook2Text`

~~~text
I saw an odd ball
in the trash.
~~~

### SSAnneKitchenCook3Text

`_SSAnneKitchenCook3Text` · [text/SSAnneKitchen.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L12) · `SSAnneKitchenCook3Text`

~~~text
I'm so busy I'm
getting dizzy!
~~~

### SSAnneKitchenCook4Text

`_SSAnneKitchenCook4Text` · [text/SSAnneKitchen.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L17) · `SSAnneKitchenCook4Text`

~~~text
Hum-de-hum-de-
ho...

I peel spuds
every day!
Hum-hum...
~~~

### SSAnneKitchenCook5Text

`_SSAnneKitchenCook5Text` · [text/SSAnneKitchen.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L26) · `SSAnneKitchenCook5Text`

~~~text
Did you hear about
SNORLAX?

All it does is
eat and sleep!
~~~

### SSAnneKitchenCook6Text

`_SSAnneKitchenCook6Text` · [text/SSAnneKitchen.asm:34](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L34) · `SSAnneKitchenCook6Text`

~~~text
Snivel...Sniff...

I only get to
peel onions...
Snivel...
~~~

### SSAnneKitchenCook7MainCourseIsText

`_SSAnneKitchenCook7MainCourseIsText` · [text/SSAnneKitchen.asm:42](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L42) · `SSAnneKitchenCook7Text.MainCourseIsText`

~~~text
Er-hem! Indeed I
am le CHEF!

Le main course is
~~~

### SSAnneKitchenCook7SalmonDuSaladText

`SSAnneKitchenCook7SalmonDuSaladText` · [text/SSAnneKitchen.asm:49](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L49) · `SSAnneKitchenCook7Text.SalmonDuSaladText`

~~~text
Salmon du Salad!

Les guests may
gripe it's fish
again, however!
~~~

### SSAnneKitchenCook7EelsAuBarbecueText

`SSAnneKitchenCook7EelsAuBarbecueText` · [text/SSAnneKitchen.asm:57](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L57) · `SSAnneKitchenCook7Text.EelsAuBarbecueText`

~~~text
Eels au Barbecue!

Les guests will
mutiny, I fear.
~~~

### SSAnneKitchenCook7PrimeBeefSteakText

`SSAnneKitchenCook7PrimeBeefSteakText` · [text/SSAnneKitchen.asm:64](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnneKitchen.asm#L64) · `SSAnneKitchenCook7Text.PrimeBeefSteakText`

~~~text
Prime Beef Steak!

But, have I enough
fillets du beef?
~~~

## Exits and connections

Sources · `data/maps/objects/SSAnneKitchen.asm` and `data/maps/headers/SSAnneKitchen.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 6, 0 | [SSAnne1F](SSAnne1F.md) | 11 |
