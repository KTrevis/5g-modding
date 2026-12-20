# DiglettsCaveRoute2

[Route 11, Cave Taupiqueur et traversée de la Grotte](../grotte.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 3 | `DIGLETTSCAVEROUTE2_FISHING_GURU` | Fixe, sans direction imposée | `TEXT_DIGLETTSCAVEROUTE2_FISHING_GURU` | [`DiglettsCaveRoute2FishingGuruText`](DiglettsCaveRoute2.md#diglettscaveroute2fishinggurutext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### DiglettsCaveRoute2FishingGuruText

`_DiglettsCaveRoute2FishingGuruText` · [text/DiglettsCaveRoute2.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/DiglettsCaveRoute2.asm#L1) · `DiglettsCaveRoute2FishingGuruText`

~~~text
I went to ROCK
TUNNEL, but it's
dark and scary.

If a POKéMON's
FLASH could light
it up...
~~~

## Accès et passages

Sources · `data/maps/objects/DiglettsCaveRoute2.asm` et `data/maps/headers/DiglettsCaveRoute2.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 3 | 4, 4 | [DiglettsCave](DiglettsCave.md) | 1 |
