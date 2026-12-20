# Route5Gate

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [Gardes](SaffronGates.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 1, 3 | `ROUTE5GATE_GUARD` | Fixe, est | `TEXT_ROUTE5GATE_GUARD` | `SaffronGateGuardText` |

## Conditions et déroulement

### `scripts/Route5Gate.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route5GateMovePlayerUpScript` | 13–17 | Direction `PAD_UP` · Marche imposée |
| `Route5GateDefaultScript` | 20–40 | Tester `BIT_GAVE_SAFFRON_GUARDS_DRINK` → actif : retour · Voir `.PlayerInCoordsArray` · Tester la position → hors zone : retour · Orientation `PLAYER_DIR_LEFT` · Consommer la boisson · Si non nul → `.have_drink` |
| `Route5GateDefaultScript` | 20–40 | Texte [`_SaffronGateGuardGeeImThirstyText`](SaffronGates.md#saffrongateguardgeeimthirstytext) · Vers `Route5GateMovePlayerUpScript` · Suite → `Route5GatePlayerMovingScript` |
| `Route5GateDefaultScript.have_drink` | 42–47 | Texte [`_SaffronGateGuardImParchedText`](SaffronGates.md#saffrongateguardimparchedtext) + [`_SaffronGateGuardYouCanGoOnThroughText`](SaffronGates.md#saffrongateguardyoucangoonthroughtext) · Activer `BIT_GAVE_SAFFRON_GUARDS_DRINK` |
| `Route5GateDefaultScript.PlayerInCoordsArray` | 50–52 | Cases (3, 3), (4, 3) |
| `SaffronGateGuardText` | 71–84 | Tester `BIT_GAVE_SAFFRON_GUARDS_DRINK` → actif : `.thanks_for_drink` · Consommer la boisson · Si non nul → `.have_drink` · Texte [`_SaffronGateGuardGeeImThirstyText`](SaffronGates.md#saffrongateguardgeeimthirstytext) · Vers `Route5GateMovePlayerUpScript` · Suite → `Route5GatePlayerMovingScript` |
| `SaffronGateGuardText.have_drink` | 87–91 | Texte [`_SaffronGateGuardImParchedText`](SaffronGates.md#saffrongateguardimparchedtext) + [`_SaffronGateGuardYouCanGoOnThroughText`](SaffronGates.md#saffrongateguardyoucangoonthroughtext) · Activer `BIT_GAVE_SAFFRON_GUARDS_DRINK` |
| `SaffronGateGuardText.thanks_for_drink` | 94–96 | Texte [`_SaffronGateGuardThanksForTheDrinkText`](SaffronGates.md#saffrongateguardthanksforthedrinktext) |

## Renvois vers d’autres textes

[`_SaffronGateGuardGeeImThirstyText`](SaffronGates.md#saffrongateguardgeeimthirstytext) · [`_SaffronGateGuardImParchedText`](SaffronGates.md#saffrongateguardimparchedtext) · [`_SaffronGateGuardYouCanGoOnThroughText`](SaffronGates.md#saffrongateguardyoucangoonthroughtext) · [`_SaffronGateGuardThanksForTheDrinkText`](SaffronGates.md#saffrongateguardthanksforthedrinktext)

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/Route5Gate.asm` et `data/maps/headers/Route5Gate.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 5 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 4, 5 | Retour dynamique (`LAST_MAP`) | 3 |
| 3 | 3, 0 | Retour dynamique (`LAST_MAP`) | 2 |
| 4 | 4, 0 | Retour dynamique (`LAST_MAP`) | 1 |
