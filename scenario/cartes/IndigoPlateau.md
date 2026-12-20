# IndigoPlateau

[Plateau Indigo et Panthéon](../ligue.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 8, 13 | `PrintIndigoPlateauHQText` (inaccessible) | `$ff` |
| 11, 13 | `PrintIndigoPlateauHQText` (inaccessible) | `SPRITE_FACING_DOWN` |

## Conditions et déroulement

Aucun changement d’état ni déplacement particulier repéré dans le script local. Consulter les interactions et services partagés.

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/IndigoPlateau.asm` et `data/maps/headers/IndigoPlateau.asm`

Sud → [Route23](Route23.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 9, 5 | [IndigoPlateauLobby](IndigoPlateauLobby.md) | 1 |
| 2 | 10, 5 | [IndigoPlateauLobby](IndigoPlateauLobby.md) | 1 |
