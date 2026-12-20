# FuchsiaMeetingRoom

[Parmanie](../parmanie.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 1 | `FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER1` | Fixe, sud | `TEXT_FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER1` | [`FuchsiaMeetingRoomSafariZoneWorker1`](FuchsiaMeetingRoom.md#fuchsiameetingroomsafarizoneworker1) |
| 0, 2 | `FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER2` | Fixe, nord | `TEXT_FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER2` | [`FuchsiaMeetingRoomSafariZoneWorker2`](FuchsiaMeetingRoom.md#fuchsiameetingroomsafarizoneworker2) |
| 10, 1 | `FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER3` | Fixe, sud | `TEXT_FUCHSIAMEETINGROOM_SAFARI_ZONE_WORKER3` | [`FuchsiaMeetingRoomSafariZoneWorker3`](FuchsiaMeetingRoom.md#fuchsiameetingroomsafarizoneworker3) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### FuchsiaMeetingRoomSafariZoneWorker1

`_FuchsiaMeetingRoomSafariZoneWorker1` · [text/FuchsiaMeetingRoom.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaMeetingRoom.asm#L1) · `FuchsiaMeetingRoomSafariZoneWorker1`

~~~text
We nicknamed the
WARDEN SLOWPOKE.

He and SLOWPOKE
both look vacant!
~~~

### FuchsiaMeetingRoomSafariZoneWorker2

`_FuchsiaMeetingRoomSafariZoneWorker2` · [text/FuchsiaMeetingRoom.asm:9](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaMeetingRoom.asm#L9) · `FuchsiaMeetingRoomSafariZoneWorker2`

~~~text
SLOWPOKE is very
knowledgeable
about POKéMON!

He even has some
fossils of rare,
extinct POKéMON!
~~~

### FuchsiaMeetingRoomSafariZoneWorker3

`_FuchsiaMeetingRoomSafariZoneWorker3` · [text/FuchsiaMeetingRoom.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/FuchsiaMeetingRoom.asm#L19) · `FuchsiaMeetingRoomSafariZoneWorker3`

~~~text
SLOWPOKE came in,
but I couldn't
understand him.

I think he's got
a speech problem!
~~~

## Accès et passages

Sources · `data/maps/objects/FuchsiaMeetingRoom.asm` et `data/maps/headers/FuchsiaMeetingRoom.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 7 | Retour dynamique (`LAST_MAP`) | 7 |
| 2 | 5, 7 | Retour dynamique (`LAST_MAP`) | 7 |
