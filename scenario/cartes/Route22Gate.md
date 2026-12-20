# Route22Gate

[Retour à Jadielle et Route Victoire](../route-victoire.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 6, 2 | `ROUTE22GATE_GUARD` | Fixe, ouest | `TEXT_ROUTE22GATE_GUARD` | `Route22GateGuardText` |

## Conditions et déroulement

### `scripts/Route22Gate.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route22GateDefaultScript` | 22–29 | Voir `Route22GateScriptCoords` · Tester la position → hors zone : retour · Texte `Route22GateGuardText` |
| `Route22GateScriptCoords` | 32–34 | Cases (4, 2), (5, 2) |
| `Route22GateMovePlayerDownScript` | 37–43 | Direction `PAD_DOWN` · Marche imposée |
| `Route22GatePlayerMovingScript` | 46–53 | Suite → `Route22GateDefaultScript` |
| `Route22GateGuardText` | 62–70 | Tester `BIT_BOULDERBADGE` → actif : `.has_boulderbadge` · Texte [`_Route22GateGuardNoBoulderbadgeText`](Route22Gate.md#route22gateguardnoboulderbadgetext) · Vers `Route22GateMovePlayerDownScript` · Suite → `Route22GatePlayerMovingScript` · Vers `.set_current_script` |
| `Route22GateGuardText.has_boulderbadge` | 72–74 | Texte [`_Route22GateGuardGoRightAheadText`](Route22Gate.md#route22gateguardgorightaheadtext) · Suite → `Route22GateNoopScript` |
| [`Route22GateGuardNoBoulderbadgeText`](Route22Gate.md#route22gateguardnoboulderbadgetext) | 80–86 | Texte [`_Route22GateGuardICantLetYouPassText`](Route22Gate.md#route22gateguardicantletyoupasstext) |

## Dialogues anglais

### Route22GateGuardNoBoulderbadgeText

`_Route22GateGuardNoBoulderbadgeText` · [text/Route22Gate.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22Gate.asm#L1) · `Route22GateGuardNoBoulderbadgeText`

~~~text
Only truly skilled
trainers are
allowed through.

You don't have the
BOULDERBADGE yet!
~~~

### Route22GateGuardICantLetYouPassText

`_Route22GateGuardICantLetYouPassText` · [text/Route22Gate.asm:10](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22Gate.asm#L10) · `Route22GateGuardICantLetYouPassText`

~~~text
The rules are
rules. I can't
let you pass.
~~~

### Route22GateGuardGoRightAheadText

`_Route22GateGuardGoRightAheadText` · [text/Route22Gate.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route22Gate.asm#L18) · `Route22GateGuardGoRightAheadText`

~~~text
Oh! That is the
BOULDERBADGE!
Go right ahead!
~~~

## Accès et passages

Sources · `data/maps/objects/Route22Gate.asm` et `data/maps/headers/Route22Gate.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 4, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 5, 7 | Retour dynamique (`LAST_MAP`) | 1 |
| 3 | 4, 0 | Retour dynamique (`LAST_MAP`) | 1 |
| 4 | 5, 0 | Retour dynamique (`LAST_MAP`) | 2 |
