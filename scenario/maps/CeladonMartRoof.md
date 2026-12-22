# CeladonMartRoof

[Celadon City](../celadon.md) · [All maps](README.md) · [Walkthrough](../walkthrough.md) · [Shared interactions](../shared-interactions.md)

Shared text · [YES / NO](choices.md)

## Actors and interactions

| X, Y | Actor or scenery | Initial movement | Text ID | Script entry point |
| --- | --- | --- | --- | --- |
| 10, 1 | Scenery | — | `TEXT_CELADONMARTROOF_VENDING_MACHINE1` | `CeladonMartRoofVendingMachineText` |
| 11, 1 | Scenery | — | `TEXT_CELADONMARTROOF_VENDING_MACHINE2` | `CeladonMartRoofVendingMachineText` |
| 12, 2 | Scenery | — | `TEXT_CELADONMARTROOF_VENDING_MACHINE3` | `CeladonMartRoofVendingMachineText` |
| 13, 2 | Scenery | — | `TEXT_CELADONMARTROOF_CURRENT_FLOOR_SIGN` | [`CeladonMartRoofCurrentFloorSignText`](CeladonMartRoof.md#celadonmartroofcurrentfloorsigntext) |
| 10, 4 | `CELADONMARTROOF_SUPER_NERD` | Stationary, facing west | `TEXT_CELADONMARTROOF_SUPER_NERD` | [`CeladonMartRoofSuperNerdText`](CeladonMartRoof.md#celadonmartroofsupernerdtext) |
| 5, 5 | `CELADONMARTROOF_LITTLE_GIRL` | Walk, all directions | `TEXT_CELADONMARTROOF_LITTLE_GIRL` | [`CeladonMartRoofLittleGirlText`](CeladonMartRoof.md#celadonmartrooflittlegirlimthirstytext) |

## Conditions and sequence

### `scripts/CeladonMartRoof.asm`

| Scene or variant | Lines | Script flow |
| --- | --- | --- |
| `CeladonMartRoofScript_GetDrinksInBag.loop` | 11–32 | If zero → `.done` · If zero → `.loop` |
| `CeladonMartRoofScript_GiveDrinkToGirl` | 45–100 | Set `BIT_NO_TEXT_DELAY` · Text [`_CeladonMartRoofLittleGirlGiveHerWhichDrinkText`](CeladonMartRoof.md#celadonmartrooflittlegirlgiveherwhichdrinktext) · Clear `BIT_NO_TEXT_DELAY` · Read `wCurrentMenuItem` · Compare to `FRESH_WATER` → equal: `.gaveFreshWater` · Compare to `SODA_POP` → equal: `.gaveSodaPop` |
| `CeladonMartRoofScript_GiveDrinkToGirl` | 45–100 | Check `EVENT_GOT_TM49` → initially set: `.alreadyGaveDrink` · Text [`_CeladonMartRoofLittleGirlYayLemonadeText`](CeladonMartRoof.md#celadonmartrooflittlegirlyaylemonadetext) · Remove Object · Offer `TM_TRI_ATTACK` × 1 → failure: `.bagFull` · Text [`_CeladonMartRoofLittleGirlReceivedTM49Text`](CeladonMartRoof.md#celadonmartrooflittlegirlreceivedtm49text) + [`_CeladonMartRoofLittleGirlTM49ExplanationText`](CeladonMartRoof.md#celadonmartrooflittlegirltm49explanationtext) · Set `EVENT_GOT_TM49` |
| `CeladonMartRoofScript_GiveDrinkToGirl.gaveSodaPop` | 102–113 | Check `EVENT_GOT_TM48` → initially set: `.alreadyGaveDrink` · Text [`_CeladonMartRoofLittleGirlYaySodaPopText`](CeladonMartRoof.md#celadonmartrooflittlegirlyaysodapoptext) · Remove Object · Offer `TM_ROCK_SLIDE` × 1 → failure: `.bagFull` · Text [`_CeladonMartRoofLittleGirlReceivedTM48Text`](CeladonMartRoof.md#celadonmartrooflittlegirlreceivedtm48text) + [`_CeladonMartRoofLittleGirlTM48ExplanationText`](CeladonMartRoof.md#celadonmartrooflittlegirltm48explanationtext) · Set `EVENT_GOT_TM48` |
| `CeladonMartRoofScript_GiveDrinkToGirl.gaveFreshWater` | 115–126 | Check `EVENT_GOT_TM13` → initially set: `.alreadyGaveDrink` · Text [`_CeladonMartRoofLittleGirlYayFreshWaterText`](CeladonMartRoof.md#celadonmartrooflittlegirlyayfreshwatertext) · Remove Object · Offer `TM_ICE_BEAM` × 1 → failure: `.bagFull` · Text [`_CeladonMartRoofLittleGirlReceivedTM13Text`](CeladonMartRoof.md#celadonmartrooflittlegirlreceivedtm13text) + [`_CeladonMartRoofLittleGirlTM13ExplanationText`](CeladonMartRoof.md#celadonmartrooflittlegirltm13explanationtext) · Set `EVENT_GOT_TM13` |
| `CeladonMartRoofScript_GiveDrinkToGirl.bagFull` | 128–129 | Text [`_CeladonMartRoofLittleGirlNoRoomText`](CeladonMartRoof.md#celadonmartrooflittlegirlnoroomtext) |
| `CeladonMartRoofScript_GiveDrinkToGirl.alreadyGaveDrink` | 131–132 | Text [`_CeladonMartRoofLittleGirlImNotThirstyText`](CeladonMartRoof.md#celadonmartrooflittlegirlimnotthirstytext) |
| `RemoveItemByIDBank12` | 135 | Remove Object |
| `CeladonMartRoofScript_PrintDrinksInBag.loop` | 192–207 | Compare `hli` to `$ff` → equal: return |
| [`CeladonMartRoofLittleGirlText`](CeladonMartRoof.md#celadonmartrooflittlegirlimthirstytext) | 223–237 | If zero → `.noDrinksInBag` · Text [`_CeladonMartRoofLittleGirlGiveHerADrinkText`](CeladonMartRoof.md#celadonmartrooflittlegirlgiveheradrinktext) · Choice yes/no · Read `wCurrentMenuItem` · If not zero → `.done` |
| `CeladonMartRoofLittleGirlText.noDrinksInBag` | 239–240 | Text [`_CeladonMartRoofLittleGirlImThirstyText`](CeladonMartRoof.md#celadonmartrooflittlegirlimthirstytext) |
| `CeladonMartRoofVendingMachineText` | 253 | Shared service `script_vending_machine` |

## English dialogue

### CeladonMartRoofLittleGirlGiveHerWhichDrinkText

`_CeladonMartRoofLittleGirlGiveHerWhichDrinkText` · [text/CeladonMartRoof.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L1) · `CeladonMartRoofLittleGirlGiveHerWhichDrinkText`

~~~text
Give her which
drink?
~~~

### CeladonMartRoofLittleGirlYayFreshWaterText

`_CeladonMartRoofLittleGirlYayFreshWaterText` · [text/CeladonMartRoof.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L6) · `CeladonMartRoofLittleGirlYayFreshWaterText`

~~~text
Yay!

FRESH WATER!

Thank you!

You can have this
from me!
~~~

### CeladonMartRoofLittleGirlReceivedTM13Text

`_CeladonMartRoofLittleGirlReceivedTM13Text` · [text/CeladonMartRoof.asm:17](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L17) · `CeladonMartRoofLittleGirlReceivedTM13Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### CeladonMartRoofLittleGirlTM13ExplanationText

`_CeladonMartRoofLittleGirlTM13ExplanationText` · [text/CeladonMartRoof.asm:24](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L24) · `CeladonMartRoofLittleGirlReceivedTM13Text`

~~~text
<wStringBuffer> contains
ICE BEAM!

It can freeze the
target sometimes!
~~~

### CeladonMartRoofLittleGirlYaySodaPopText

`_CeladonMartRoofLittleGirlYaySodaPopText` · [text/CeladonMartRoof.asm:36](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L36) · `CeladonMartRoofLittleGirlYaySodaPopText`

~~~text
Yay!

SODA POP!

Thank you!

You can have this
from me!
~~~

### CeladonMartRoofLittleGirlReceivedTM48Text

`_CeladonMartRoofLittleGirlReceivedTM48Text` · [text/CeladonMartRoof.asm:47](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L47) · `CeladonMartRoofLittleGirlReceivedTM48Text`

~~~text
<PLAYER> received
<wStringBuffer>!
~~~

### CeladonMartRoofLittleGirlTM48ExplanationText

`_CeladonMartRoofLittleGirlTM48ExplanationText` · [text/CeladonMartRoof.asm:54](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L54) · `CeladonMartRoofLittleGirlReceivedTM48Text`

~~~text
<wStringBuffer> contains
ROCK SLIDE!

It can spook the
target sometimes!
~~~

### CeladonMartRoofLittleGirlYayLemonadeText

`_CeladonMartRoofLittleGirlYayLemonadeText` · [text/CeladonMartRoof.asm:66](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L66) · `CeladonMartRoofLittleGirlYayLemonadeText`

~~~text
Yay!

LEMONADE!

Thank you!

You can have this
from me!
~~~

### CeladonMartRoofLittleGirlReceivedTM49Text

`_CeladonMartRoofLittleGirlReceivedTM49Text` · [text/CeladonMartRoof.asm:77](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L77) · `CeladonMartRoofLittleGirlReceivedTM49Text`

~~~text
<PLAYER> received
TM49!
~~~

### CeladonMartRoofLittleGirlTM49ExplanationText

`_CeladonMartRoofLittleGirlTM49ExplanationText` · [text/CeladonMartRoof.asm:82](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L82) · `CeladonMartRoofLittleGirlReceivedTM49Text`

~~~text
TM49 contains
TRI ATTACK!
~~~

### CeladonMartRoofLittleGirlNoRoomText

`_CeladonMartRoofLittleGirlNoRoomText` · [text/CeladonMartRoof.asm:89](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L89) · `CeladonMartRoofLittleGirlNoRoomText`

~~~text
You don't have
space for this!
~~~

### CeladonMartRoofLittleGirlImNotThirstyText

`_CeladonMartRoofLittleGirlImNotThirstyText` · [text/CeladonMartRoof.asm:94](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L94) · `CeladonMartRoofLittleGirlImNotThirstyText`

~~~text
No thank you!
I'm not thirsty
after all!
~~~

### CeladonMartRoofSuperNerdText

`_CeladonMartRoofSuperNerdText` · [text/CeladonMartRoof.asm:100](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L100) · `CeladonMartRoofSuperNerdText`

~~~text
My sister is a
trainer, believe
it or not.

But, she's so
immature, she
drives me nuts!
~~~

### CeladonMartRoofLittleGirlImThirstyText

`_CeladonMartRoofLittleGirlImThirstyText` · [text/CeladonMartRoof.asm:110](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L110) · `CeladonMartRoofLittleGirlText.ImThirstyText`

~~~text
I'm thirsty!
I want something
to drink!
~~~

### CeladonMartRoofLittleGirlGiveHerADrinkText

`_CeladonMartRoofLittleGirlGiveHerADrinkText` · [text/CeladonMartRoof.asm:116](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L116) · `CeladonMartRoofLittleGirlText.GiveHerADrinkText`

~~~text
I'm thirsty!
I want something
to drink!

Give her a drink?
~~~

### CeladonMartRoofCurrentFloorSignText

`_CeladonMartRoofCurrentFloorSignText` · [text/CeladonMartRoof.asm:124](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L124) · `CeladonMartRoofCurrentFloorSignText`

~~~text
ROOFTOP SQUARE:
VENDING MACHINES
~~~

### VendingMachineText1

`_VendingMachineText1` · [text/CeladonMartRoof.asm:129](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L129)

~~~text
A vending machine!
Here's the menu!
~~~

### VendingMachineText4

`_VendingMachineText4` · [text/CeladonMartRoof.asm:134](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L134)

~~~text
Oops, not enough
money!
~~~

### VendingMachineText5

`_VendingMachineText5` · [text/CeladonMartRoof.asm:139](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L139)

~~~text
<wStringBuffer>
popped out!
~~~

### VendingMachineText6

`_VendingMachineText6` · [text/CeladonMartRoof.asm:145](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L145)

~~~text
There's no more
room for stuff!
~~~

### VendingMachineText7

`_VendingMachineText7` · [text/CeladonMartRoof.asm:150](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMartRoof.asm#L150)

~~~text
Not thirsty!
~~~

## Exits and connections

Sources · `data/maps/objects/CeladonMartRoof.asm` and `data/maps/headers/CeladonMartRoof.asm`

| N° | X, Y | Destination | Target entrance |
| --- | --- | --- | --- |
| 1 | 15, 2 | [CeladonMart5F](CeladonMart5F.md) | 1 |
