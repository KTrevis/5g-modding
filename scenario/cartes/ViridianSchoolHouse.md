# ViridianSchoolHouse

[Jadielle](../jadielle.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 5 | `VIRIDIANSCHOOLHOUSE_BRUNETTE_GIRL` | Fixe, nord | `TEXT_VIRIDIANSCHOOLHOUSE_BRUNETTE_GIRL` | [`ViridianSchoolHouseBrunetteGirlText`](ViridianSchoolHouse.md#viridianschoolhousebrunettegirltext) |
| 4, 1 | `VIRIDIANSCHOOLHOUSE_COOLTRAINER_F` | Fixe, sud | `TEXT_VIRIDIANSCHOOLHOUSE_COOLTRAINER_F` | [`ViridianSchoolHouseCooltrainerFText`](ViridianSchoolHouse.md#viridianschoolhousecooltrainerftext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 3, 4 | `PrintNotebookText` | `ViridianSchoolNotebook` |
| 3, 0 | `PrintBlackboardLinkCableText` | `ViridianSchoolBlackboard` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

### ViridianSchoolHouseBrunetteGirlText

`_ViridianSchoolHouseBrunetteGirlText` · [text/ViridianSchoolHouse.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianSchoolHouse.asm#L1) · `ViridianSchoolHouseBrunetteGirlText`

~~~text
Whew! I'm trying
to memorize all
my notes.
~~~

### ViridianSchoolHouseCooltrainerFText

`_ViridianSchoolHouseCooltrainerFText` · [text/ViridianSchoolHouse.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/ViridianSchoolHouse.asm#L7) · `ViridianSchoolHouseCooltrainerFText`

~~~text
Okay!

Be sure to read
the blackboard
carefully!
~~~

## Accès et passages

Sources · `data/maps/objects/ViridianSchoolHouse.asm` et `data/maps/headers/ViridianSchoolHouse.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 2, 7 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 3, 7 | Retour dynamique (`LAST_MAP`) | 3 |
