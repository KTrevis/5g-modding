# Route8Gate

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [Gardes](SaffronGates.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 2, 1 | `ROUTE8GATE_GUARD` | Fixe, sud | `TEXT_ROUTE8GATE_GUARD` | `SaffronGateGuardText` |

## Conditions et déroulement

### `scripts/Route8Gate.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route8GateMovePlayerRightScript` | 13–22 | Activer `BIT_SCRIPTED_MOVEMENT_STATE` · Direction `PAD_RIGHT` |
| `Route8GateDefaultScript` | 25–45 | Tester `BIT_GAVE_SAFFRON_GUARDS_DRINK` → actif : retour · Voir `.PlayerInCoordsArray` · Tester la position → hors zone : retour · Orientation `PLAYER_DIR_LEFT` · Consommer la boisson · Si non nul → `.have_drink` |
| `Route8GateDefaultScript` | 25–45 | Texte `SaffronGateGuardGeeImThirstyText` · Vers `Route8GateMovePlayerRightScript` · Suite → `Route8GatePlayerMovingScript` |
| `Route8GateDefaultScript.have_drink` | 47–51 | Activer `BIT_GAVE_SAFFRON_GUARDS_DRINK` · Texte `SaffronGateGuardGiveDrinkText` |
| `Route8GateDefaultScript.PlayerInCoordsArray` | 54–56 | Cases (2, 3), (2, 4) |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/Route8Gate.asm` et `data/maps/headers/Route8Gate.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 0, 3 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 0, 4 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 5, 3 | Retour dynamique (`LAST_MAP`) | 3 |
| 4 | 5, 4 | Retour dynamique (`LAST_MAP`) | 4 |
