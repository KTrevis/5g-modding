# Route7Gate

[Routes 5 à 8](../passages.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

Textes communs · [Gardes](SaffronGates.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 1 | `ROUTE7GATE_GUARD` | Fixe, sud | `TEXT_ROUTE7GATE_GUARD` | `SaffronGateGuardText` |

## Conditions et déroulement

### `scripts/Route7Gate.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route7GateMovePlayerLeftScript` | 14–23 | Activer `BIT_SCRIPTED_MOVEMENT_STATE` · Direction `PAD_LEFT` |
| `Route7DefaultScript` | 26–46 | Tester `BIT_GAVE_SAFFRON_GUARDS_DRINK` → actif : retour · Voir `.PlayerInCoordsArray` · Tester la position → hors zone : retour · Orientation `PLAYER_DIR_UP` · Consommer la boisson · Si non nul → `.have_drink` |
| `Route7DefaultScript` | 26–46 | Texte `SaffronGateGuardGeeImThirstyText` · Vers `Route7GateMovePlayerLeftScript` · Suite → `Route7PlayerMovingScript` |
| `Route7DefaultScript.have_drink` | 48–53 | Texte `SaffronGateGuardGiveDrinkText` · Activer `BIT_GAVE_SAFFRON_GUARDS_DRINK` |
| `Route7DefaultScript.PlayerInCoordsArray` | 56–58 | Cases (3, 3), (3, 4) |

## Dialogues anglais

Aucun bloc de texte propre à cette carte. Consulter les interactions partagées et les renvois éventuels.

## Accès et passages

Sources · `data/maps/objects/Route7Gate.asm` et `data/maps/headers/Route7Gate.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 0, 3 | Retour dynamique (`LAST_MAP`) | 4 |
| 2 | 0, 4 | Retour dynamique (`LAST_MAP`) | 4 |
| 3 | 5, 3 | Retour dynamique (`LAST_MAP`) | 1 |
| 4 | 5, 4 | Retour dynamique (`LAST_MAP`) | 2 |
