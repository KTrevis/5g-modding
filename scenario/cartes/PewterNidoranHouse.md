# PewterNidoranHouse

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 5 | `PEWTERNIDORANHOUSE_NIDORAN` | Fixe, ouest | `TEXT_PEWTERNIDORANHOUSE_NIDORAN` | [`PewterNidoranHouseNidoranText`](PewterNidoranHouse.md#pewternidoranhousenidorantext) |
| 3, 5 | `PEWTERNIDORANHOUSE_LITTLE_BOY` | Fixe, est | `TEXT_PEWTERNIDORANHOUSE_LITTLE_BOY` | [`PewterNidoranHouseLittleBoyText`](PewterNidoranHouse.md#pewternidoranhouselittleboytext) |
| 1, 2 | `PEWTERNIDORANHOUSE_MIDDLE_AGED_MAN` | Fixe, sans direction imposée | `TEXT_PEWTERNIDORANHOUSE_MIDDLE_AGED_MAN` | [`PewterNidoranHouseMiddleAgedManText`](PewterNidoranHouse.md#pewternidoranhousemiddleagedmantext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### PewterNidoranHouseNidoranText

`_PewterNidoranHouseNidoranText` · [text/PewterNidoranHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterNidoranHouse.asm#L1) · `PewterNidoranHouseNidoranText`

~~~text
NIDORAN: Bowbow!
~~~

### PewterNidoranHouseLittleBoyText

`_PewterNidoranHouseLittleBoyText` · [text/PewterNidoranHouse.asm:5](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterNidoranHouse.asm#L5) · `PewterNidoranHouseLittleBoyText`

~~~text
NIDORAN sit!
~~~

### PewterNidoranHouseMiddleAgedManText

`_PewterNidoranHouseMiddleAgedManText` · [text/PewterNidoranHouse.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterNidoranHouse.asm#L9) · `PewterNidoranHouseMiddleAgedManText`

~~~text
Our POKéMON's an
outsider, so it's
hard to handle.

An outsider is a
POKéMON that you
get in a trade.

It grows fast, but
it may ignore an
unskilled trainer
in battle!

If only we had
some BADGEs...
~~~

## Accès et passages

Sources · `data/maps/objects/PewterNidoranHouse.asm` et `data/maps/headers/PewterNidoranHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 4 |
