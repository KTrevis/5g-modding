# Route12Gate1F

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 3 | `ROUTE12GATE1F_GUARD` | Fixe, sans direction imposée | `TEXT_ROUTE12GATE1F_GUARD` | [`Route12Gate1FGuardText`](Route12Gate1F.md#route12gate1fguardtext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### Route12Gate1FGuardText

`_Route12Gate1FGuardText` · [text/Route12Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route12Gate1F.asm#L1) · `Route12Gate1FGuardText`

~~~text
There's a lookout
spot upstairs.
~~~

## Accès et passages

Sources · `data/maps/objects/Route12Gate1F.asm` et `data/maps/headers/Route12Gate1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 0 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 5, 0 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 4, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 4 | 5, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 5 | 8, 6 | [Route12Gate2F](Route12Gate2F.md) | 1 |
