# CeladonMartRoof

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [YES / NO](choix.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 10, 1 | Décor | — | `TEXT_CELADONMARTROOF_VENDING_MACHINE1` | `CeladonMartRoofVendingMachineText` |
| 11, 1 | Décor | — | `TEXT_CELADONMARTROOF_VENDING_MACHINE2` | `CeladonMartRoofVendingMachineText` |
| 12, 2 | Décor | — | `TEXT_CELADONMARTROOF_VENDING_MACHINE3` | `CeladonMartRoofVendingMachineText` |
| 13, 2 | Décor | — | `TEXT_CELADONMARTROOF_CURRENT_FLOOR_SIGN` | [`CeladonMartRoofCurrentFloorSignText`](CeladonMartRoof.md#celadonmartroofcurrentfloorsigntext) |
| 10, 4 | `CELADONMARTROOF_SUPER_NERD` | Fixe, ouest | `TEXT_CELADONMARTROOF_SUPER_NERD` | [`CeladonMartRoofSuperNerdText`](CeladonMartRoof.md#celadonmartroofsupernerdtext) |
| 5, 5 | `CELADONMARTROOF_LITTLE_GIRL` | Marche, toutes directions | `TEXT_CELADONMARTROOF_LITTLE_GIRL` | [`CeladonMartRoofLittleGirlText`](CeladonMartRoof.md#celadonmartrooflittlegirlimthirstytext) |

## Conditions et déroulement

### `scripts/CeladonMartRoof.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeladonMartRoofScript_GetDrinksInBag.loop` | 11–32 | Si zéro → `.done` · Si zéro → `.loop` |
| `CeladonMartRoofScript_GiveDrinkToGirl` | 45–100 | Activer `BIT_NO_TEXT_DELAY` · Texte [`_CeladonMartRoofLittleGirlGiveHerWhichDrinkText`](CeladonMartRoof.md#celadonmartrooflittlegirlgiveherwhichdrinktext) · Effacer `BIT_NO_TEXT_DELAY` · Lire `wCurrentMenuItem` · Comparer à `FRESH_WATER` → égal : `.gaveFreshWater` · Comparer à `SODA_POP` → égal : `.gaveSodaPop` |
| `CeladonMartRoofScript_GiveDrinkToGirl` | 45–100 | Tester `EVENT_GOT_TM49` → actif au départ : `.alreadyGaveDrink` · Texte [`_CeladonMartRoofLittleGirlYayLemonadeText`](CeladonMartRoof.md#celadonmartrooflittlegirlyaylemonadetext) · Retirer un objet · Proposer `TM_TRI_ATTACK` × 1 → échec : `.bagFull` · Texte [`_CeladonMartRoofLittleGirlReceivedTM49Text`](CeladonMartRoof.md#celadonmartrooflittlegirlreceivedtm49text) + [`_CeladonMartRoofLittleGirlTM49ExplanationText`](CeladonMartRoof.md#celadonmartrooflittlegirltm49explanationtext) · Activer `EVENT_GOT_TM49` |
| `CeladonMartRoofScript_GiveDrinkToGirl.gaveSodaPop` | 102–113 | Tester `EVENT_GOT_TM48` → actif au départ : `.alreadyGaveDrink` · Texte [`_CeladonMartRoofLittleGirlYaySodaPopText`](CeladonMartRoof.md#celadonmartrooflittlegirlyaysodapoptext) · Retirer un objet · Proposer `TM_ROCK_SLIDE` × 1 → échec : `.bagFull` · Texte [`_CeladonMartRoofLittleGirlReceivedTM48Text`](CeladonMartRoof.md#celadonmartrooflittlegirlreceivedtm48text) + [`_CeladonMartRoofLittleGirlTM48ExplanationText`](CeladonMartRoof.md#celadonmartrooflittlegirltm48explanationtext) · Activer `EVENT_GOT_TM48` |
| `CeladonMartRoofScript_GiveDrinkToGirl.gaveFreshWater` | 115–126 | Tester `EVENT_GOT_TM13` → actif au départ : `.alreadyGaveDrink` · Texte [`_CeladonMartRoofLittleGirlYayFreshWaterText`](CeladonMartRoof.md#celadonmartrooflittlegirlyayfreshwatertext) · Retirer un objet · Proposer `TM_ICE_BEAM` × 1 → échec : `.bagFull` · Texte [`_CeladonMartRoofLittleGirlReceivedTM13Text`](CeladonMartRoof.md#celadonmartrooflittlegirlreceivedtm13text) + [`_CeladonMartRoofLittleGirlTM13ExplanationText`](CeladonMartRoof.md#celadonmartrooflittlegirltm13explanationtext) · Activer `EVENT_GOT_TM13` |
| `CeladonMartRoofScript_GiveDrinkToGirl.bagFull` | 128–129 | Texte [`_CeladonMartRoofLittleGirlNoRoomText`](CeladonMartRoof.md#celadonmartrooflittlegirlnoroomtext) |
| `CeladonMartRoofScript_GiveDrinkToGirl.alreadyGaveDrink` | 131–132 | Texte [`_CeladonMartRoofLittleGirlImNotThirstyText`](CeladonMartRoof.md#celadonmartrooflittlegirlimnotthirstytext) |
| `RemoveItemByIDBank12` | 135 | Retirer un objet |
| `CeladonMartRoofScript_PrintDrinksInBag.loop` | 192–207 | Comparer `hli` à `$ff` → égal : retour |
| [`CeladonMartRoofLittleGirlText`](CeladonMartRoof.md#celadonmartrooflittlegirlimthirstytext) | 223–237 | Si zéro → `.noDrinksInBag` · Texte [`_CeladonMartRoofLittleGirlGiveHerADrinkText`](CeladonMartRoof.md#celadonmartrooflittlegirlgiveheradrinktext) · Choix oui/non · Lire `wCurrentMenuItem` · Si non nul → `.done` |
| `CeladonMartRoofLittleGirlText.noDrinksInBag` | 239–240 | Texte [`_CeladonMartRoofLittleGirlImThirstyText`](CeladonMartRoof.md#celadonmartrooflittlegirlimthirstytext) |
| `CeladonMartRoofVendingMachineText` | 253 | Service partagé `script_vending_machine` |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/CeladonMartRoof.asm` et `data/maps/headers/CeladonMartRoof.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 15, 2 | [CeladonMart5F](CeladonMart5F.md) | 1 |
