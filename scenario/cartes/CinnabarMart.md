# CinnabarMart

[Cramois'Île](../cramois-ile.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 0, 5 | `CINNABARMART_CLERK` | Fixe, est | `TEXT_CINNABARMART_CLERK` | `CinnabarMartClerkText` |
| 6, 2 | `CINNABARMART_SILPH_WORKER_F` | Fixe, sans direction imposée | `TEXT_CINNABARMART_SILPH_WORKER_F` | [`CinnabarMartSilphWorkerFText`](CinnabarMart.md#cinnabarmartsilphworkerftext) |
| 3, 4 | `CINNABARMART_SCIENTIST` | Fixe, sans direction imposée | `TEXT_CINNABARMART_SCIENTIST` | [`CinnabarMartScientistText`](CinnabarMart.md#cinnabarmartscientisttext) |

### Comptoirs

[`_PokemartGreetingText`](text_4.md#pokemartgreetingtext) · [Choix du vendeur](choix.md) · `data/items/marts.asm`

- `CinnabarMartClerkText` · ULTRA BALL, GREAT BALL, HYPER POTION, MAX REPEL, ESCAPE ROPE, FULL HEAL, REVIVE

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### CinnabarMartSilphWorkerFText

`_CinnabarMartSilphWorkerFText` · [text/CinnabarMart.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarMart.asm#L1) · `CinnabarMartSilphWorkerFText`

~~~text
Don't they have X
ATTACK? It's good
for battles!
~~~

### CinnabarMartScientistText

`_CinnabarMartScientistText` · [text/CinnabarMart.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CinnabarMart.asm#L7) · `CinnabarMartScientistText`

~~~text
It never hurts to
have extra items!
~~~

## Accès et passages

Sources · `data/maps/objects/CinnabarMart.asm` et `data/maps/headers/CinnabarMart.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 4, 7 | Retour dynamique (`LAST_MAP`) | 5 |
