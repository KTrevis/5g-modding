# Route6Gate

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [Gardes](SaffronGates.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 6, 2 | `ROUTE6GATE_GUARD` | Fixe, ouest | `TEXT_ROUTE6GATE_GUARD` | `SaffronGateGuardText` |

## Conditions et déroulement

### `scripts/Route6Gate.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route6GateDefaultScript` | 14–34 | Tester `BIT_GAVE_SAFFRON_GUARDS_DRINK` → actif : retour · Voir `.PlayerInCoordsArray` · Tester la position → hors zone : retour · Orientation `PLAYER_DIR_RIGHT` · Consommer la boisson · Si non nul → `.have_drink` |
| `Route6GateDefaultScript` | 14–34 | Texte `SaffronGateGuardGeeImThirstyText` · Vers `Route6GateMovePlayerDownScript` · Suite → `Route6GatePlayerMovingScript` |
| `Route6GateDefaultScript.have_drink` | 36–40 | Activer `BIT_GAVE_SAFFRON_GUARDS_DRINK` · Texte `SaffronGateGuardGiveDrinkText` |
| `Route6GateDefaultScript.PlayerInCoordsArray` | 43–45 | Cases (3, 2), (4, 2) |
| `Route6GateMovePlayerDownScript` | 58–67 | Activer `BIT_SCRIPTED_MOVEMENT_STATE` · Direction `PAD_DOWN` |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/Route6Gate.asm` et `data/maps/headers/Route6Gate.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 3, 5 | Retour dynamique (`LAST_MAP`) | 3 |
| 2 | 4, 5 | Retour dynamique (`LAST_MAP`) | 3 |
| 3 | 3, 0 | Retour dynamique (`LAST_MAP`) | 2 |
| 4 | 4, 0 | Retour dynamique (`LAST_MAP`) | 2 |
