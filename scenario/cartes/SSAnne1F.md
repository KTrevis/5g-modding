# SSAnne1F

[Carmin sur Mer](../carmin.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 12, 6 | `SSANNE1F_WAITER` | Marche, axe est–ouest | `TEXT_SSANNE1F_WAITER` | [`SSAnne1FWaiterText`](SSAnne1F.md#ssanne1fwaitertext) |
| 27, 5 | `SSANNE1F_SAILOR` | Fixe, sans direction imposée | `TEXT_SSANNE1F_SAILOR` | [`SSAnne1FSailorText`](SSAnne1F.md#ssanne1fsailortext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### SSAnne1FWaiterText

`_SSAnne1FWaiterText` · [text/SSAnne1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1F.asm#L1) · `SSAnne1FWaiterText`

~~~text
Bonjour!
I am le waiter on
this ship!

I will be happy
to serve you any-
thing you please!

Ah! Le strong
silent type!
~~~

### SSAnne1FSailorText

`_SSAnne1FSailorText` · [text/SSAnne1F.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/SSAnne1F.asm#L14) · `SSAnne1FSailorText`

~~~text
The passengers
are restless!

You might be
challenged by the
more bored ones!
~~~

## Accès et passages

Sources · `data/maps/objects/SSAnne1F.asm` et `data/maps/headers/SSAnne1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 26, 0 | [VermilionDock](VermilionDock.md) | 2 |
| 2 | 27, 0 | [VermilionDock](VermilionDock.md) | 2 |
| 3 | 31, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 1 |
| 4 | 23, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 2 |
| 5 | 19, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 3 |
| 6 | 15, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 4 |
| 7 | 11, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 5 |
| 8 | 7, 8 | [SSAnne1FRooms](SSAnne1FRooms.md) | 6 |
| 9 | 2, 6 | [SSAnne2F](SSAnne2F.md) | 7 |
| 10 | 37, 15 | [SSAnneB1F](SSAnneB1F.md) | 6 |
| 11 | 3, 16 | [SSAnneKitchen](SSAnneKitchen.md) | 1 |
