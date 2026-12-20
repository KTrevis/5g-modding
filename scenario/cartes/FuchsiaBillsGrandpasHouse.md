# FuchsiaBillsGrandpasHouse

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 3 | `FUCHSIABILLSGRANDPASHOUSE_MIDDLE_AGED_WOMAN` | Fixe, est | `TEXT_FUCHSIABILLSGRANDPASHOUSE_MIDDLE_AGED_WOMAN` | [`FuchsiaBillsGrandpasHouseMiddleAgedWomanText`](FuchsiaBillsGrandpasHouse.md#fuchsiabillsgrandpashousemiddleagedwomantext) |
| 7, 2 | `FUCHSIABILLSGRANDPASHOUSE_BILLS_GRANDPA` | Fixe, nord | `TEXT_FUCHSIABILLSGRANDPASHOUSE_BILLS_GRANDPA` | [`FuchsiaBillsGrandpasHouseBillsGrandpaText`](FuchsiaBillsGrandpasHouse.md#fuchsiabillsgrandpashousebillsgrandpatext) |
| 5, 5 | `FUCHSIABILLSGRANDPASHOUSE_YOUNGSTER` | Fixe, sans direction imposée | `TEXT_FUCHSIABILLSGRANDPASHOUSE_YOUNGSTER` | [`FuchsiaBillsGrandpasHouseYoungsterText`](FuchsiaBillsGrandpasHouse.md#fuchsiabillsgrandpashouseyoungstertext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### FuchsiaBillsGrandpasHouseMiddleAgedWomanText

`_FuchsiaBillsGrandpasHouseMiddleAgedWomanText` · [text/FuchsiaBillsGrandpasHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaBillsGrandpasHouse.asm#L1) · `FuchsiaBillsGrandpasHouseMiddleAgedWomanText`

~~~text
SAFARI ZONE's
WARDEN is old,
but still active!

All his teeth are
false, though.
~~~

### FuchsiaBillsGrandpasHouseBillsGrandpaText

`_FuchsiaBillsGrandpasHouseBillsGrandpaText` · [text/FuchsiaBillsGrandpasHouse.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaBillsGrandpasHouse.asm#L10) · `FuchsiaBillsGrandpasHouseBillsGrandpaText`

~~~text
Hmm? You've met
BILL?

He's my grandson!

He always liked
collecting things
even as a child!
~~~

### FuchsiaBillsGrandpasHouseYoungsterText

`_FuchsiaBillsGrandpasHouseYoungsterText` · [text/FuchsiaBillsGrandpasHouse.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaBillsGrandpasHouse.asm#L21) · `FuchsiaBillsGrandpasHouseYoungsterText`

~~~text
BILL files his
own POKéMON data
on his PC!

Did he show you?
~~~

## Accès et passages

Sources · `data/maps/objects/FuchsiaBillsGrandpasHouse.asm` et `data/maps/headers/FuchsiaBillsGrandpasHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 2 |
