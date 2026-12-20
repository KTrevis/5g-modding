# CeladonMansion2F

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 9 | Décor | — | `TEXT_CELADONMANSION2F_MEETING_ROOM_SIGN` | [`CeladonMansion2FMeetingRoomSignText`](CeladonMansion2F.md#celadonmansion2fmeetingroomsigntext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 0, 5 | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### CeladonMansion2FMeetingRoomSignText

`_CeladonMansion2FMeetingRoomSignText` · [text/CeladonMansion2F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansion2F.asm#L1) · `CeladonMansion2FMeetingRoomSignText`

~~~text
GAME FREAK
Meeting Room
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonMansion2F.asm` et `data/maps/headers/CeladonMansion2F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 6, 1 | [CeladonMansion3F](CeladonMansion3F.md) | 1 |
| 2 | 7, 1 | [CeladonMansion1F](CeladonMansion1F.md) | 4 |
| 3 | 2, 1 | [CeladonMansion1F](CeladonMansion1F.md) | 5 |
| 4 | 4, 1 | [CeladonMansion3F](CeladonMansion3F.md) | 4 |
