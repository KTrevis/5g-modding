# CeruleanCaveB1F

[Après la Ligue et objectifs facultatifs](../apres-ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [`_FoundItemText`](text_1.md#founditemtext)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 27, 13 | `CERULEANCAVEB1F_MEWTWO` · visible au départ (`TOGGLE_MEWTWO`) · `MEWTWO` niv. 70 | Fixe, sud | `TEXT_CERULEANCAVEB1F_MEWTWO` | `CeruleanCaveB1FMewtwoText` |
| 16, 9 | `CERULEANCAVEB1F_ULTRA_BALL` · visible au départ (`TOGGLE_CERULEAN_CAVE_B1F_ITEM_1`) · objet `ULTRA_BALL` | Fixe, sans direction imposée | `TEXT_CERULEANCAVEB1F_ULTRA_BALL` | `PickUpItemText` |
| 18, 1 | `CERULEANCAVEB1F_MAX_REVIVE` · visible au départ (`TOGGLE_CERULEAN_CAVE_B1F_ITEM_2`) · objet `MAX_REVIVE` | Fixe, sans direction imposée | `TEXT_CERULEANCAVEB1F_MAX_REVIVE` | `PickUpItemText` |

### Déclenchement des combats

Portée en cases dans la table des rencontres. Une portée nulle ne déclenche pas de combat à distance.

| Acteur | Portée | État | Avant | Fin du combat | Après |
| --- | --- | --- | --- | --- | --- |
| `CERULEANCAVEB1F_MEWTWO` | 0 | `EVENT_BEAT_MEWTWO` | [`MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) | [`MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) | [`MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 27, 3 | `HiddenItems` | `ULTRA_BALL` |

## Conditions et déroulement

### `scripts/CeruleanCaveB1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `MewtwoTrainerHeader` | 25–26 | `EVENT_BEAT_MEWTWO` · portée 0 · ouverture, fin, après combat → [`_MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) / [`_MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) / [`_MewtwoBattleText`](CeruleanCaveB1F.md#mewtwobattletext) |

## Dialogues anglais

### MewtwoBattleText

`_MewtwoBattleText` · [text/CeruleanCaveB1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeruleanCaveB1F.asm#L1) · `MewtwoBattleText`

~~~text
Mew!
~~~

## Accès et passages

Sources · `data/maps/objects/CeruleanCaveB1F.asm` et `data/maps/headers/CeruleanCaveB1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 6 | [CeruleanCave1F](CeruleanCave1F.md) | 9 |
