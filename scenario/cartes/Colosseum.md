# Colosseum

[Interactions partagées entre les cartes](../interactions-partagees.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 2 | `COLOSSEUM_OPPONENT` | Fixe, toutes directions | `TEXT_COLOSSEUM_OPPONENT` | [`ColosseumOpponentText`](text_3.md#colosseumopponenttext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 5, 4 | `CableClubRightGameboy` | `ANY_FACING` |
| 4, 4 | `CableClubLeftGameboy` | `ANY_FACING` |

## Conditions et déroulement

### `scripts/Colosseum.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Colosseum_Script` | 2–3 | Vers `TradeCenter_Script` |

## Renvois vers d’autres textes

[`_ColosseumOpponentText`](text_3.md#colosseumopponenttext)

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/Colosseum.asm` et `data/maps/headers/Colosseum.asm`
