# Route16FlyHouse

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 3 | `ROUTE16FLYHOUSE_BRUNETTE_GIRL` | Fixe, est | `TEXT_ROUTE16FLYHOUSE_BRUNETTE_GIRL` | [`Route16FlyHouseBrunetteGirlText`](Route16FlyHouse.md#route16flyhousebrunettegirltext) |
| 6, 4 | `ROUTE16FLYHOUSE_FEAROW` | Marche, toutes directions | `TEXT_ROUTE16FLYHOUSE_FEAROW` | [`Route16FlyHouseFearowText`](Route16FlyHouse.md#route16flyhousefearowtext) |

## Conditions et déroulement

### `scripts/Route16FlyHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| [`Route16FlyHouseBrunetteGirlText`](Route16FlyHouse.md#route16flyhousebrunettegirltext) | 10–21 | Tester `EVENT_GOT_HM02` · Texte [`_Route16FlyHouseBrunetteGirlHM02ExplanationText`](Route16FlyHouse.md#route16flyhousebrunettegirlhm02explanationtext) · Texte [`_Route16FlyHouseBrunetteGirlText`](Route16FlyHouse.md#route16flyhousebrunettegirltext) · Proposer `HM_FLY` × 1 → échec : `.bag_full` · Activer `EVENT_GOT_HM02` · Texte [`_Route16FlyHouseBrunetteGirlReceivedHM02Text`](Route16FlyHouse.md#route16flyhousebrunettegirlreceivedhm02text) |
| [`Route16FlyHouseBrunetteGirlText`](Route16FlyHouse.md#route16flyhousebrunettegirltext) | 10–21 | Vers `.got_item` |
| `Route16FlyHouseBrunetteGirlText.bag_full` | 23 | Texte [`_Route16FlyHouseBrunetteGirlHM02NoRoomText`](Route16FlyHouse.md#route16flyhousebrunettegirlhm02noroomtext) |
| [`Route16FlyHouseFearowText`](Route16FlyHouse.md#route16flyhousefearowtext) | 46–52 | Texte [`_Route16FlyHouseFearowText`](Route16FlyHouse.md#route16flyhousefearowtext) |

## Dialogues anglais

### Route16FlyHouseBrunetteGirlText

`_Route16FlyHouseBrunetteGirlText` · [text/Route16FlyHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16FlyHouse.asm#L1) · `Route16FlyHouseBrunetteGirlText.Text`

~~~text
Oh, you found my
secret retreat!

Please don't tell
anyone I'm here.
I'll make it up
to you with this!
~~~

### Route16FlyHouseBrunetteGirlReceivedHM02Text

`_Route16FlyHouseBrunetteGirlReceivedHM02Text` · [text/Route16FlyHouse.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16FlyHouse.asm#L11) · `Route16FlyHouseBrunetteGirlText.ReceivedHM02Text`

~~~text
<PLAYER> received
HM02!
~~~

### Route16FlyHouseBrunetteGirlHM02ExplanationText

`_Route16FlyHouseBrunetteGirlHM02ExplanationText` · [text/Route16FlyHouse.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16FlyHouse.asm#L16) · `Route16FlyHouseBrunetteGirlText.HM02ExplanationText`

~~~text
HM02 is FLY.
It will take you
back to any town.

Put it to good
use!
~~~

### Route16FlyHouseBrunetteGirlHM02NoRoomText

`_Route16FlyHouseBrunetteGirlHM02NoRoomText` · [text/Route16FlyHouse.asm:25](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16FlyHouse.asm#L25) · `Route16FlyHouseBrunetteGirlText.HM02NoRoomText`

~~~text
You don't have any
room for this.
~~~

### Route16FlyHouseFearowText

`_Route16FlyHouseFearowText` · [text/Route16FlyHouse.asm:30](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16FlyHouse.asm#L30) · `Route16FlyHouseFearowText.Text`

~~~text
FEAROW: Kyueen!
~~~

## Accès et passages

Sources · `data/maps/objects/Route16FlyHouse.asm` et `data/maps/headers/Route16FlyHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 9 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 9 |
