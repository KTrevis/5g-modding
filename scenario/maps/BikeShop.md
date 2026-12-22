# BikeShop

[Cerulean City](../cerulean.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 6, 2 | `BIKESHOP_CLERK` | Stationary, any direction | `TEXT_BIKESHOP_CLERK` | `BikeShopClerkText` |
| 5, 6 | `BIKESHOP_MIDDLE_AGED_WOMAN` | Walks north–south | `TEXT_BIKESHOP_MIDDLE_AGED_WOMAN` | [`BikeShopMiddleAgedWomanText`](BikeShop.md#bikeshopmiddleagedwomantext) |
| 1, 3 | `BIKESHOP_YOUNGSTER` | Stationary, facing north | `TEXT_BIKESHOP_YOUNGSTER` | [`BikeShopYoungsterText`](BikeShop.md#bikeshopyoungsterthesebikesareexpensivetext) |

### Hidden interactions

In `data/events/hidden_events.asm`, the management values in argument are not enough to impose an orientation on the player.

| X, Y | Function | Argument |
| --- | --- | --- |
| 1, 0 | `PrintNewBikeText` | `ANY_FACING` |
| 2, 1 | `PrintNewBikeText` | `ANY_FACING` |
| 1, 2 | `PrintNewBikeText` | `ANY_FACING` |
| 3, 2 | `PrintNewBikeText` | `ANY_FACING` |
| 0, 4 | `PrintNewBikeText` | `ANY_FACING` |
| 1, 5 | `PrintNewBikeText` | `ANY_FACING` |

## Conditions and sequence

### `scripts/BikeShop.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `BikeShopClerkText` | 11–16 | Check `EVENT_GOT_BICYCLE` → initially clear: `.dontHaveBike` · Text [`_BikeShopClerkHowDoYouLikeYourBicycleText`](BikeShop.md#bikeshopclerkhowdoyoulikeyourbicycletext) |
| `BikeShopClerkText.dontHaveBike` | 18–32 | Check the Bag `BIKE_VOUCHER` → absent: `.dontHaveVoucher` · Text [`_BikeShopClerkOhThatsAVoucherText`](BikeShop.md#bikeshopclerkohthatsavouchertext) · Offer `BICYCLE` × 1 → failure: `.BagFull` · Remove Object · Set `EVENT_GOT_BICYCLE` · Text [`_BikeShopExchangedVoucherText`](BikeShop.md#bikeshopexchangedvouchertext) |
| `BikeShopClerkText.BagFull` | 34–36 | Text [`_BikeShopBagFullText`](BikeShop.md#bikeshopbagfulltext) |
| `BikeShopClerkText.dontHaveVoucher` | 38–75 | Text [`_BikeShopClerkWelcomeText`](BikeShop.md#bikeshopclerkwelcometext) · Set `BIT_NO_TEXT_DELAY` · Text [`_BikeShopClerkDoYouLikeItText`](BikeShop.md#bikeshopclerkdoyoulikeittext) · Clear `BIT_NO_TEXT_DELAY` · Read `wCurrentMenuItem` · If not zero → `.cancel` |
| `BikeShopClerkText.dontHaveVoucher` | 38–75 | Text [`_BikeShopCantAffordText`](BikeShop.md#bikeshopcantaffordtext) |
| `BikeShopClerkText.cancel` | 77–78 | Text [`_BikeShopComeAgainText`](BikeShop.md#bikeshopcomeagaintext) |
| [`BikeShopMiddleAgedWomanText`](BikeShop.md#bikeshopmiddleagedwomantext) | 123–126 | Text [`_BikeShopMiddleAgedWomanText`](BikeShop.md#bikeshopmiddleagedwomantext) |
| [`BikeShopYoungsterText`](BikeShop.md#bikeshopyoungsterthesebikesareexpensivetext) | 133–137 | Check `EVENT_GOT_BICYCLE` · Text [`_BikeShopYoungsterCoolBikeText`](BikeShop.md#bikeshopyoungstercoolbiketext) · Text [`_BikeShopYoungsterTheseBikesAreExpensiveText`](BikeShop.md#bikeshopyoungsterthesebikesareexpensivetext) |

## English dialogue

### BikeShopClerkWelcomeText

`_BikeShopClerkWelcomeText` · [text/BikeShop.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L1) · `BikeShopClerkWelcomeText`

~~~text
Hi! Welcome to
our BIKE SHOP.

Have we got just
the BIKE for you!
~~~

### BikeShopClerkDoYouLikeItText

`_BikeShopClerkDoYouLikeItText` · [text/BikeShop.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L9) · `BikeShopClerkDoYouLikeItText`

~~~text
It's a cool BIKE!
Do you want it?
~~~

### BikeShopCantAffordText

`_BikeShopCantAffordText` · [text/BikeShop.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L14) · `BikeShopCantAffordText`

~~~text
Sorry! You can't
afford it!
~~~

### BikeShopClerkOhThatsAVoucherText

`_BikeShopClerkOhThatsAVoucherText` · [text/BikeShop.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L19) · `BikeShopClerkOhThatsAVoucherText`

~~~text
Oh, that's...

A BIKE VOUCHER!

OK! Here you go!
~~~

### BikeShopExchangedVoucherText

`_BikeShopExchangedVoucherText` · [text/BikeShop.asm:27](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L27) · `BikeShopExchangedVoucherText`

~~~text
<PLAYER> exchanged
the BIKE VOUCHER
for a BICYCLE.
~~~

### BikeShopComeAgainText

`_BikeShopComeAgainText` · [text/BikeShop.asm:33](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L33) · `BikeShopComeAgainText`

~~~text
Come back again
some time!
~~~

### BikeShopClerkHowDoYouLikeYourBicycleText

`_BikeShopClerkHowDoYouLikeYourBicycleText` · [text/BikeShop.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L38) · `BikeShopClerkHowDoYouLikeYourBicycleText`

~~~text
How do you like
your new BICYCLE?

You can take it
on CYCLING ROAD
and in caves!
~~~

### BikeShopBagFullText

`_BikeShopBagFullText` · [text/BikeShop.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L47) · `BikeShopBagFullText`

~~~text
You better make
room for this!
~~~

### BikeShopMiddleAgedWomanText

`_BikeShopMiddleAgedWomanText` · [text/BikeShop.asm:52](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L52) · `BikeShopMiddleAgedWomanText.Text`

~~~text
A plain city BIKE
is good enough
for me!

You can't put a
shopping basket
on an MTB!
~~~

### BikeShopYoungsterTheseBikesAreExpensiveText

`_BikeShopYoungsterTheseBikesAreExpensiveText` · [text/BikeShop.asm:62](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L62) · `BikeShopYoungsterText.TheseBikesAreExpensiveText`

~~~text
These BIKEs are
cool, but they're
way expensive!
~~~

### BikeShopYoungsterCoolBikeText

`_BikeShopYoungsterCoolBikeText` · [text/BikeShop.asm:68](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/BikeShop.asm#L68) · `BikeShopYoungsterText.CoolBikeText`

~~~text
Wow. Your BIKE is
really cool!
~~~

## Exits and connections

Sources · `data/maps/objects/BikeShop.asm` and `data/maps/headers/BikeShop.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 2, 7 | Dynamic return (`LAST_MAP`) | 5 |
| 2 | 3, 7 | Dynamic return (`LAST_MAP`) | 5 |
