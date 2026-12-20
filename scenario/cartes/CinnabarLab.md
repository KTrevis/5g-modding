# CinnabarLab

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 2 | Décor | — | `TEXT_CINNABARLAB_PHOTO` | [`CinnabarLabPhotoText`](CinnabarLab.md#cinnabarlabphototext) |
| 9, 4 | Décor | — | `TEXT_CINNABARLAB_MEETING_ROOM_SIGN` | [`CinnabarLabMeetingRoomSignText`](CinnabarLab.md#cinnabarlabmeetingroomsigntext) |
| 13, 4 | Décor | — | `TEXT_CINNABARLAB_R_AND_D_SIGN` | [`CinnabarLabRAndDSignText`](CinnabarLab.md#cinnabarlabranddsigntext) |
| 17, 4 | Décor | — | `TEXT_CINNABARLAB_TESTING_ROOM_SIGN` | [`CinnabarLabTestingRoomSignText`](CinnabarLab.md#cinnabarlabtestingroomsigntext) |
| 1, 3 | `CINNABARLAB_FISHING_GURU` | Fixe, sans direction imposée | `TEXT_CINNABARLAB_FISHING_GURU` | [`CinnabarLabFishingGuruText`](CinnabarLab.md#cinnabarlabfishinggurutext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### CinnabarLabFishingGuruText

`_CinnabarLabFishingGuruText` · [text/CinnabarLab.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLab.asm#L1) · `CinnabarLabFishingGuruText`

~~~text
We study POKéMON
extensively here.

People often bring
us rare POKéMON
for examination.
~~~

### CinnabarLabPhotoText

`_CinnabarLabPhotoText` · [text/CinnabarLab.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLab.asm#L10) · `CinnabarLabPhotoText`

~~~text
A photo of the
LAB's founder,
DR.FUJI!
~~~

### CinnabarLabMeetingRoomSignText

`_CinnabarLabMeetingRoomSignText` · [text/CinnabarLab.asm:16](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLab.asm#L16) · `CinnabarLabMeetingRoomSignText`

~~~text
POKéMON LAB
Meeting Room
~~~

### CinnabarLabRAndDSignText

`_CinnabarLabRAndDSignText` · [text/CinnabarLab.asm:21](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLab.asm#L21) · `CinnabarLabRAndDSignText`

~~~text
POKéMON LAB
R-and-D Room
~~~

### CinnabarLabTestingRoomSignText

`_CinnabarLabTestingRoomSignText` · [text/CinnabarLab.asm:26](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarLab.asm#L26) · `CinnabarLabTestingRoomSignText`

~~~text
POKéMON LAB
Testing Room
~~~

## Accès et passages

Sources · `data/maps/objects/CinnabarLab.asm` et `data/maps/headers/CinnabarLab.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 3 | 8, 4 | [CinnabarLabTradeRoom](CinnabarLabTradeRoom.md) | 1 |
| 4 | 12, 4 | [CinnabarLabMetronomeRoom](CinnabarLabMetronomeRoom.md) | 1 |
| 5 | 16, 4 | [CinnabarLabFossilRoom](CinnabarLabFossilRoom.md) | 1 |
