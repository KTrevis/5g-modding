# ViridianForestNorthGate

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 2 | `VIRIDIANFORESTNORTHGATE_SUPER_NERD` | Fixe, sans direction imposée | `TEXT_VIRIDIANFORESTNORTHGATE_SUPER_NERD` | [`ViridianForestNorthGateSuperNerdText`](ViridianForestNorthGate.md#viridianforestnorthgatesupernerdtext) |
| 2, 5 | `VIRIDIANFORESTNORTHGATE_GRAMPS` | Fixe, sans direction imposée | `TEXT_VIRIDIANFORESTNORTHGATE_GRAMPS` | [`ViridianForestNorthGateGrampsText`](ViridianForestNorthGate.md#viridianforestnorthgategrampstext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### ViridianForestNorthGateSuperNerdText

`_ViridianForestNorthGateSuperNerdText` · [text/ViridianForestNorthGate.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForestNorthGate.asm#L1) · `ViridianForestNorthGateSuperNerdText`

~~~text
Many POKéMON live
only in forests
and caves.

You need to look
everywhere to get
different kinds!
~~~

### ViridianForestNorthGateGrampsText

`_ViridianForestNorthGateGrampsText` · [text/ViridianForestNorthGate.asm:11](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForestNorthGate.asm#L11) · `ViridianForestNorthGateGrampsText`

~~~text
Have you noticed
the bushes on the
roadside?

They can be cut
down by a special
POKéMON move.
~~~

## Accès et passages

Sources · `data/maps/objects/ViridianForestNorthGate.asm` et `data/maps/headers/ViridianForestNorthGate.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 0 | Retour dynamique (`LAST_MAP`) | 2 |
| 2 | 5, 0 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 4, 7 | [ViridianForest](ViridianForest.md) | 1 |
| 4 | 5, 7 | [ViridianForest](ViridianForest.md) | 1 |
