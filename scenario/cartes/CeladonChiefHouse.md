# CeladonChiefHouse

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 2 | `CELADONCHIEFHOUSE_CHIEF` | Fixe, sud | `TEXT_CELADONCHIEFHOUSE_CHIEF` | [`CeladonChiefHouseChiefText`](CeladonChiefHouse.md#celadonchiefhousechieftext) |
| 1, 4 | `CELADONCHIEFHOUSE_ROCKET` | Marche, toutes directions | `TEXT_CELADONCHIEFHOUSE_ROCKET` | [`CeladonChiefHouseRocketText`](CeladonChiefHouse.md#celadonchiefhouserockettext) |
| 5, 6 | `CELADONCHIEFHOUSE_SAILOR` | Fixe, ouest | `TEXT_CELADONCHIEFHOUSE_SAILOR` | [`CeladonChiefHouseSailorText`](CeladonChiefHouse.md#celadonchiefhousesailortext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### CeladonChiefHouseChiefText

`_CeladonChiefHouseChiefText` · [text/CeladonChiefHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonChiefHouse.asm#L1) · `CeladonChiefHouseChiefText`

~~~text
Hehehe! The slots
just reel in the
dough, big time!
~~~

### CeladonChiefHouseRocketText

`_CeladonChiefHouseRocketText` · [text/CeladonChiefHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonChiefHouse.asm#L7) · `CeladonChiefHouseRocketText`

~~~text
CHIEF!

We just shipped
2000 POKéMON as
slot prizes!
~~~

### CeladonChiefHouseSailorText

`_CeladonChiefHouseSailorText` · [text/CeladonChiefHouse.asm:15](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonChiefHouse.asm#L15) · `CeladonChiefHouseSailorText`

~~~text
Don't touch the
poster at the
GAME CORNER!

There's no secret
switch behind it!
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonChiefHouse.asm` et `data/maps/headers/CeladonChiefHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 12 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 12 |
