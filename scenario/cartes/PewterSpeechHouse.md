# PewterSpeechHouse

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 3 | `PEWTERSPEECHHOUSE_GAMBLER` | Fixe, est | `TEXT_PEWTERSPEECHHOUSE_GAMBLER` | [`PewterSpeechHouseGamblerText`](PewterSpeechHouse.md#pewterspeechhousegamblertext) |
| 4, 5 | `PEWTERSPEECHHOUSE_YOUNGSTER` | Fixe, sans direction imposée | `TEXT_PEWTERSPEECHHOUSE_YOUNGSTER` | [`PewterSpeechHouseYoungsterText`](PewterSpeechHouse.md#pewterspeechhouseyoungstertext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### PewterSpeechHouseGamblerText

`_PewterSpeechHouseGamblerText` · [text/PewterSpeechHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterSpeechHouse.asm#L1) · `PewterSpeechHouseGamblerText`

~~~text
POKéMON learn new
techniques as
they grow!

But, some moves
must be taught by
the trainer!
~~~

### PewterSpeechHouseYoungsterText

`_PewterSpeechHouseYoungsterText` · [text/PewterSpeechHouse.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/PewterSpeechHouse.asm#L11) · `PewterSpeechHouseYoungsterText`

~~~text
POKéMON become
easier to catch
when they are
hurt or asleep!

But, it's not a
sure thing!
~~~

## Accès et passages

Sources · `data/maps/objects/PewterSpeechHouse.asm` et `data/maps/headers/PewterSpeechHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 6 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 6 |
