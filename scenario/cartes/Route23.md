# Route23

[Retour à Jadielle et Route Victoire](../route-victoire.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 3, 33 | Décor | — | `TEXT_ROUTE23_VICTORY_ROAD_GATE_SIGN` | [`Route23VictoryRoadGateSignText`](Route23.md#route23victoryroadgatesigntext) |
| 4, 35 | `ROUTE23_GUARD1` | Fixe, sud | `TEXT_ROUTE23_GUARD1` | `Route23Guard1Text` |
| 10, 56 | `ROUTE23_GUARD2` | Fixe, sud | `TEXT_ROUTE23_GUARD2` | `Route23Guard2Text` |
| 8, 85 | `ROUTE23_SWIMMER1` | Fixe, sud | `TEXT_ROUTE23_SWIMMER1` | `Route23Swimmer1Text` |
| 11, 96 | `ROUTE23_SWIMMER2` | Fixe, sud | `TEXT_ROUTE23_SWIMMER2` | `Route23Swimmer2Text` |
| 12, 105 | `ROUTE23_GUARD3` | Fixe, sud | `TEXT_ROUTE23_GUARD3` | `Route23Guard3Text` |
| 8, 119 | `ROUTE23_GUARD4` | Fixe, sud | `TEXT_ROUTE23_GUARD4` | `Route23Guard4Text` |
| 8, 136 | `ROUTE23_GUARD5` | Fixe, sud | `TEXT_ROUTE23_GUARD5` | `Route23Guard5Text` |

### Interactions cachées

Dans `data/events/hidden_events.asm`, les valeurs de direction en argument ne suffisent pas à imposer une orientation au joueur.

| X, Y | Fonction | Argument |
| --- | --- | --- |
| 9, 44 | `HiddenItems` | `FULL_RESTORE` |
| 19, 70 | `HiddenItems` | `ULTRA_BALL` |
| 8, 90 | `HiddenItems` | `MAX_ETHER` |

## Conditions et déroulement

### `scripts/Route23.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route23SetVictoryRoadBoulders` | 9–20 | Effacer `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH1`, `EVENT_VICTORY_ROAD_2_BOULDER_ON_SWITCH2` · Effacer `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH1`, `EVENT_VICTORY_ROAD_3_BOULDER_ON_SWITCH2` · Montrer `TOGGLE_VICTORY_ROAD_3F_BOULDER` · Masquer `TOGGLE_VICTORY_ROAD_2F_BOULDER` |
| `Route23DefaultScript` | 29–33 | Voir `Route23GuardsYCoords` · Lire `wYCoord` |
| `Route23DefaultScript.loop` | 35–46 | Comparer `hli` à `-1` → égal : retour · Comparer à `35` → différent : `.not_past_victory_road` · Comparer `wXCoord` à `14` → supérieur ou égal : retour |
| `Route23DefaultScript.not_past_victory_road` | 48–62 | Vers `Route23CopyBadgeTextScript` |
| `Route23CopyBadgeTextScript` | 75–84 | Voir `BadgeTextPointers` |
| `Route23MovePlayerDownScript` | 124–131 | Direction `PAD_DOWN` · Marche imposée |
| `Route23ResetToDefaultScript` | 138–140 | Suite → `Route23DefaultScript` |
| `Route23Guard1Text` | 154–157 | Vers `Route23CheckForBadgeScript` |
| `Route23Guard2Text` | 160–163 | Vers `Route23CheckForBadgeScript` |
| `Route23Swimmer1Text` | 166–169 | Vers `Route23CheckForBadgeScript` |
| `Route23Swimmer2Text` | 172–175 | Vers `Route23CheckForBadgeScript` |
| `Route23Guard3Text` | 178–181 | Vers `Route23CheckForBadgeScript` |
| `Route23Guard4Text` | 184–187 | Vers `Route23CheckForBadgeScript` |
| `Route23Guard5Text` | 190–193 | Vers `Route23CheckForBadgeScript` |
| `Route23CheckForBadgeScript` | 196–212 | Vers `Route23CopyBadgeTextScript` · Si non nul → `.have_badge` · Texte [`_Route23YouDontHaveTheBadgeYetText`](Route23.md#route23youdonthavethebadgeyettext) · Vers `Route23MovePlayerDownScript` · Suite → `Route23PlayerMovingScript` |
| `Route23CheckForBadgeScript.have_badge` | 214–223 | Texte [`_Route23OhThatIsTheBadgeText`](Route23.md#route23ohthatisthebadgetext) + [`_Route23GoRightAheadText`](Route23.md#route23gorightaheadtext) · Suite → `Route23ResetToDefaultScript` |
| `Route23PrintOhThatsTheBadgeTextScript` | 226–227 | Texte [`_Route23OhThatIsTheBadgeText`](Route23.md#route23ohthatisthebadgetext) + [`_Route23GoRightAheadText`](Route23.md#route23gorightaheadtext) |

## Dialogues anglais

### Route23YouDontHaveTheBadgeYetText

`_Route23YouDontHaveTheBadgeYetText` · [text/Route23.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route23.asm#L1) · `Route23YouDontHaveTheBadgeYetText`

~~~text
You can pass here
only if you have
the <wNameBuffer>!

You don't have the
<wNameBuffer> yet!

You have to have
it to get to
POKéMON LEAGUE!
~~~

### Route23OhThatIsTheBadgeText

`_Route23OhThatIsTheBadgeText` · [text/Route23.asm:18](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route23.asm#L18) · `Route23OhThatIsTheBadgeText`

~~~text
You can pass here
only if you have
the <wNameBuffer>!

Oh! That is the
<wNameBuffer>!
~~~

### Route23GoRightAheadText

`_Route23GoRightAheadText` · [text/Route23.asm:31](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route23.asm#L31) · `Route23OhThatIsTheBadgeText`

~~~text
OK then! Please,
go right ahead!
~~~

### Route23VictoryRoadGateSignText

`_Route23VictoryRoadGateSignText` · [text/Route23.asm:38](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route23.asm#L38) · `Route23VictoryRoadGateSignText`

~~~text
VICTORY ROAD GATE
- POKéMON LEAGUE
~~~

## Accès et passages

Sources · `data/maps/objects/Route23.asm` et `data/maps/headers/Route23.asm`

Nord → [IndigoPlateau](IndigoPlateau.md) · Sud → [Route22](Route22.md)

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 7, 139 | [Route22Gate](Route22Gate.md) | 3 |
| 2 | 8, 139 | [Route22Gate](Route22Gate.md) | 4 |
| 3 | 4, 31 | [VictoryRoad1F](VictoryRoad1F.md) | 1 |
| 4 | 14, 31 | [VictoryRoad2F](VictoryRoad2F.md) | 2 |
