# Route15Gate1F

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 1 | `ROUTE15GATE1F_GUARD` | Fixe, sans direction imposée | `TEXT_ROUTE15GATE1F_GUARD` | [`Route15Gate1FGuardText`](Route15Gate1F.md#route15gate1fguardtext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### Route15Gate1FGuardText

`_Route15Gate1FGuardText` · [text/Route15Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route15Gate1F.asm#L1) · `Route15Gate1FGuardText`

~~~text
Are you working
on a POKéDEX?

PROF.OAK's AIDE
came by here.
~~~

## Accès et passages

Sources · `data/maps/objects/Route15Gate1F.asm` et `data/maps/headers/Route15Gate1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 0, 4 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 0, 5 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 7, 4 | Retour dynamique (`LAST_MAP`) | 3 |
| 4 | 7, 5 | Retour dynamique (`LAST_MAP`) | 4 |
| 5 | 6, 8 | [Route15Gate2F](Route15Gate2F.md) | 1 |
