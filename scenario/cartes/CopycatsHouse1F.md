# CopycatsHouse1F

[Safrania](../safrania.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 2 | `COPYCATSHOUSE1F_MIDDLE_AGED_WOMAN` | Fixe, sud | `TEXT_COPYCATSHOUSE1F_MIDDLE_AGED_WOMAN` | [`CopycatsHouse1FMiddleAgedWomanText`](CopycatsHouse1F.md#copycatshouse1fmiddleagedwomantext) |
| 5, 4 | `COPYCATSHOUSE1F_MIDDLE_AGED_MAN` | Fixe, ouest | `TEXT_COPYCATSHOUSE1F_MIDDLE_AGED_MAN` | [`CopycatsHouse1FMiddleAgedManText`](CopycatsHouse1F.md#copycatshouse1fmiddleagedmantext) |
| 1, 4 | `COPYCATSHOUSE1F_CHANSEY` | Marche, axe nord–sud | `TEXT_COPYCATSHOUSE1F_CHANSEY` | [`CopycatsHouse1FChanseyText`](CopycatsHouse1F.md#copycatshouse1fchanseytext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### CopycatsHouse1FMiddleAgedWomanText

`_CopycatsHouse1FMiddleAgedWomanText` · [text/CopycatsHouse1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse1F.asm#L1) · `CopycatsHouse1FMiddleAgedWomanText`

~~~text
My daughter is so
self-centered.
She only has a
few friends.
~~~

### CopycatsHouse1FMiddleAgedManText

`_CopycatsHouse1FMiddleAgedManText` · [text/CopycatsHouse1F.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse1F.asm#L8) · `CopycatsHouse1FMiddleAgedManText`

~~~text
My daughter likes
to mimic people.

Her mimicry has
earned her the
nickname COPYCAT
around here!
~~~

### CopycatsHouse1FChanseyText

`_CopycatsHouse1FChanseyText` · [text/CopycatsHouse1F.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CopycatsHouse1F.asm#L18) · `CopycatsHouse1FChanseyText`

~~~text
CHANSEY: Chaan!
Sii!
~~~

## Accès et passages

Sources · `data/maps/objects/CopycatsHouse1F.asm` et `data/maps/headers/CopycatsHouse1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 3 | 7, 1 | [CopycatsHouse2F](CopycatsHouse2F.md) | 1 |
