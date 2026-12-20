# BikeShop

[Azuria](../azuria.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 6, 2 | `BIKESHOP_CLERK` | Fixe, sans direction imposée | `TEXT_BIKESHOP_CLERK` | `BikeShopClerkText` |
| 5, 6 | `BIKESHOP_MIDDLE_AGED_WOMAN` | Marche, axe nord–sud | `TEXT_BIKESHOP_MIDDLE_AGED_WOMAN` | [`BikeShopMiddleAgedWomanText`](BikeShop.md#bikeshopmiddleagedwomantext) |
| 1, 3 | `BIKESHOP_YOUNGSTER` | Fixe, nord | `TEXT_BIKESHOP_YOUNGSTER` | [`BikeShopYoungsterText`](BikeShop.md#bikeshopyoungsterthesebikesareexpensivetext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 1, 0 | `PrintNewBikeText` | `ANY_FACING` |
| 2, 1 | `PrintNewBikeText` | `ANY_FACING` |
| 1, 2 | `PrintNewBikeText` | `ANY_FACING` |
| 3, 2 | `PrintNewBikeText` | `ANY_FACING` |
| 0, 4 | `PrintNewBikeText` | `ANY_FACING` |
| 1, 5 | `PrintNewBikeText` | `ANY_FACING` |

## Conditions et déroulement

### `scripts/BikeShop.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `BikeShopClerkText` | 11–16 | Tester `EVENT_GOT_BICYCLE` → inactif au départ : `.dontHaveBike` · Texte [`_BikeShopClerkHowDoYouLikeYourBicycleText`](BikeShop.md#bikeshopclerkhowdoyoulikeyourbicycletext) |
| `BikeShopClerkText.dontHaveBike` | 18–32 | Vérifier le sac `BIKE_VOUCHER` → absent : `.dontHaveVoucher` · Texte [`_BikeShopClerkOhThatsAVoucherText`](BikeShop.md#bikeshopclerkohthatsavouchertext) · Proposer `BICYCLE` × 1 → échec : `.BagFull` · Retirer un objet · Activer `EVENT_GOT_BICYCLE` · Texte [`_BikeShopExchangedVoucherText`](BikeShop.md#bikeshopexchangedvouchertext) |
| `BikeShopClerkText.BagFull` | 34–36 | Texte [`_BikeShopBagFullText`](BikeShop.md#bikeshopbagfulltext) |
| `BikeShopClerkText.dontHaveVoucher` | 38–75 | Texte [`_BikeShopClerkWelcomeText`](BikeShop.md#bikeshopclerkwelcometext) · Activer `BIT_NO_TEXT_DELAY` · Texte [`_BikeShopClerkDoYouLikeItText`](BikeShop.md#bikeshopclerkdoyoulikeittext) · Effacer `BIT_NO_TEXT_DELAY` · Lire `wCurrentMenuItem` · Si non nul → `.cancel` |
| `BikeShopClerkText.dontHaveVoucher` | 38–75 | Texte [`_BikeShopCantAffordText`](BikeShop.md#bikeshopcantaffordtext) |
| `BikeShopClerkText.cancel` | 77–78 | Texte [`_BikeShopComeAgainText`](BikeShop.md#bikeshopcomeagaintext) |
| [`BikeShopMiddleAgedWomanText`](BikeShop.md#bikeshopmiddleagedwomantext) | 123–126 | Texte [`_BikeShopMiddleAgedWomanText`](BikeShop.md#bikeshopmiddleagedwomantext) |
| [`BikeShopYoungsterText`](BikeShop.md#bikeshopyoungsterthesebikesareexpensivetext) | 133–137 | Tester `EVENT_GOT_BICYCLE` · Texte [`_BikeShopYoungsterCoolBikeText`](BikeShop.md#bikeshopyoungstercoolbiketext) · Texte [`_BikeShopYoungsterTheseBikesAreExpensiveText`](BikeShop.md#bikeshopyoungsterthesebikesareexpensivetext) |

## Dialogues anglais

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

## Accès et passages

Sources · `data/maps/objects/BikeShop.asm` et `data/maps/headers/BikeShop.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
