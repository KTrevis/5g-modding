# TradeCenter

[Interactions partagées entre les cartes](../interactions-partagees.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 2 | `TRADECENTER_OPPONENT` | Fixe, toutes directions | `TEXT_TRADECENTER_OPPONENT` | [`TradeCenterOpponentText`](text_3.md#tradecenteropponenttext) |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 5, 4 | `CableClubRightGameboy` | `ANY_FACING` |
| 4, 4 | `CableClubLeftGameboy` | `ANY_FACING` |

## Conditions et déroulement

### `scripts/TradeCenter.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `TradeCenter_Script` | 2–7 | Orientation `SPRITE_FACING_LEFT` · Orientation `SPRITE_FACING_RIGHT` |
| `TradeCenter_Script.next` | 9–31 | Tester `BIT_INIT_TRADE_CENTER_FACING` · Activer `BIT_INIT_TRADE_CENTER_FACING` · Orientation `SPRITE_FACING_LEFT` · Comparer `hSerialConnectionStatus` à `USING_INTERNAL_CLOCK` → égal : retour · Orientation `SPRITE_FACING_RIGHT` |

## Renvois vers d’autres textes

[`_TradeCenterOpponentText`](text_3.md#tradecenteropponenttext)

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/TradeCenter.asm` et `data/maps/headers/TradeCenter.asm`
