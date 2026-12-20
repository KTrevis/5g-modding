# Route11Gate1F

[Route 11, Cave Taupiqueur et traversée de la Grotte](../grotte.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 1 | `ROUTE11GATE1F_GUARD` | Fixe, sans direction imposée | `TEXT_ROUTE11GATE1F_GUARD` | [`Route11Gate1FGuardText`](Route11Gate1F.md#route11gate1fguardtext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### Route11Gate1FGuardText

`_Route11Gate1FGuardText` · [text/Route11Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route11Gate1F.asm#L1) · `Route11Gate1FGuardText`

~~~text
When you catch
lots of POKéMON,
isn't it hard to
think up names?

In LAVENDER TOWN,
there's a man who
rates POKéMON
nicknames.

He'll help you
rename them too!
~~~

## Accès et passages

Sources · `data/maps/objects/Route11Gate1F.asm` et `data/maps/headers/Route11Gate1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 0, 4 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 0, 5 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 7, 4 | Retour dynamique (`LAST_MAP`) | 3 |
| 4 | 7, 5 | Retour dynamique (`LAST_MAP`) | 4 |
| 5 | 6, 8 | [Route11Gate2F](Route11Gate2F.md) | 1 |
