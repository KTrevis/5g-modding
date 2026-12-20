# ViridianForestSouthGate

[Route 2, Forêt de Jade et Argenta](../argenta.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 8, 4 | `VIRIDIANFORESTSOUTHGATE_GIRL` | Fixe, ouest | `TEXT_VIRIDIANFORESTSOUTHGATE_GIRL` | [`ViridianForestSouthGateGirlText`](ViridianForestSouthGate.md#viridianforestsouthgategirltext) |
| 2, 4 | `VIRIDIANFORESTSOUTHGATE_LITTLE_GIRL` | Marche, axe nord–sud | `TEXT_VIRIDIANFORESTSOUTHGATE_LITTLE_GIRL` | [`ViridianForestSouthGateLittleGirlText`](ViridianForestSouthGate.md#viridianforestsouthgatelittlegirltext) |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### ViridianForestSouthGateGirlText

`_ViridianForestSouthGateGirlText` · [text/ViridianForestSouthGate.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForestSouthGate.asm#L1) · `ViridianForestSouthGateGirlText`

~~~text
Are you going to
VIRIDIAN FOREST?
Be careful, it's
a natural maze!
~~~

### ViridianForestSouthGateLittleGirlText

`_ViridianForestSouthGateLittleGirlText` · [text/ViridianForestSouthGate.asm:8](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianForestSouthGate.asm#L8) · `ViridianForestSouthGateLittleGirlText`

~~~text
RATTATA may be
small, but its
bite is wicked!
Did you get one?
~~~

## Accès et passages

Sources · `data/maps/objects/ViridianForestSouthGate.asm` et `data/maps/headers/ViridianForestSouthGate.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 0 | [ViridianForest](ViridianForest.md) | 4 |
| 2 | 5, 0 | [ViridianForest](ViridianForest.md) | 5 |
| 3 | 4, 7 | Retour dynamique (`LAST_MAP`) | 6 |
| 4 | 5, 7 | Retour dynamique (`LAST_MAP`) | 6 |
