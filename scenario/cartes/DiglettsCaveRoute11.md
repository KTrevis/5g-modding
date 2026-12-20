# DiglettsCaveRoute11

[Route 11, Cave Taupiqueur et traversée de la Grotte](../grotte.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 3 | `DIGLETTSCAVEROUTE11_GAMBLER` | Fixe, sans direction imposée | `TEXT_DIGLETTSCAVEROUTE11_GAMBLER` | [`DiglettsCaveRoute11GamblerText`](DiglettsCaveRoute11.md#diglettscaveroute11gamblertext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### DiglettsCaveRoute11GamblerText

`_DiglettsCaveRoute11GamblerText` · [text/DiglettsCaveRoute11.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/DiglettsCaveRoute11.asm#L1) · `DiglettsCaveRoute11GamblerText`

~~~text
What a surprise!
DIGLETTs dug this
long tunnel!

It goes right to
VIRIDIAN CITY!
~~~

## Accès et passages

Sources · `data/maps/objects/DiglettsCaveRoute11.asm` et `data/maps/headers/DiglettsCaveRoute11.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 5 |
| 3 | 4, 4 | [DiglettsCave](DiglettsCave.md) | 2 |
