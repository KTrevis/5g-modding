# CeladonMansionRoofHouse

[Céladopole](../celadopole.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 2 | `CELADONMANSION_ROOF_HOUSE_HIKER` | Fixe, sud | `TEXT_CELADONMANSION_ROOF_HOUSE_HIKER` | [`CeladonMansionRoofHouseHikerText`](CeladonMansionRoofHouse.md#celadonmansionroofhousehikertext) |
| 4, 3 | `CELADONMANSION_ROOF_HOUSE_EEVEE_POKEBALL` · visible au départ (`TOGGLE_CELADON_MANSION_EEVEE_GIFT`) | Fixe, sans direction imposée | `TEXT_CELADONMANSION_ROOF_HOUSE_EEVEE_POKEBALL` | `CeladonMansionRoofHouseEeveePokeballText` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 3, 0 | `PrintBlackboardLinkCableText` | `LinkCableHelp` |
| 4, 0 | `PrintBlackboardLinkCableText` | `LinkCableHelp` |
| 3, 4 | `PrintNotebookText` | `TMNotebook` |

## Conditions et déroulement

### `scripts/CeladonMansionRoofHouse.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `CeladonMansionRoofHouseEeveePokeballText` | 14–20 | Proposer `EEVEE` niv. 25 · Masquer `TOGGLE_CELADON_MANSION_EEVEE_GIFT` |

## Dialogues anglais

### CeladonMansionRoofHouseHikerText

`_CeladonMansionRoofHouseHikerText` · [text/CeladonMansionRoofHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/CeladonMansionRoofHouse.asm#L1) · `CeladonMansionRoofHouseHikerText`

~~~text
I know everything
about the world
of POKéMON in
your GAME BOY!

Get together with
your friends and
trade POKéMON!
~~~

## Accès et passages

Sources · `data/maps/objects/CeladonMansionRoofHouse.asm` et `data/maps/headers/CeladonMansionRoofHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | [CeladonMansionRoof](CeladonMansionRoof.md) | 3 |
| 2 | 3, 7 | [CeladonMansionRoof](CeladonMansionRoof.md) | 3 |
