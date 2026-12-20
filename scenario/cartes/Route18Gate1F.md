# Route18Gate1F

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 1 | `ROUTE18GATE1F_GUARD` | Fixe, sud | `TEXT_ROUTE18GATE1F_GUARD` | [`Route18Gate1FGuardText`](Route18Gate1F.md#route18gate1fguardyouneedabicycletext) |

## Conditions et déroulement

### `scripts/Route18Gate1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route18Gate1F_Script` | 2–7 | Effacer `BIT_ALWAYS_ON_BIKE` |
| `Route18Gate1FDefaultScript` | 17–41 | Vers `Route16Gate1FIsBicycleInBagScript` · Voir `.StopsPlayerCoords` · Tester la position → hors zone : retour · Texte [`_Route18Gate1FGuardExcuseMeText`](Route18Gate1F.md#route18gate1fguardexcusemetext) · Comparer `wCoordIndex` à `$1` → égal : `.next_to_counter` · Direction `PAD_UP` |
| `Route18Gate1FDefaultScript` | 17–41 | Marche imposée · Suite → `Route18Gate1FPlayerMovingUpScript` |
| `Route18Gate1FDefaultScript.next_to_counter` | 43–45 | Suite → `Route18Gate1FGuardScript` |
| `Route18Gate1FDefaultScript.StopsPlayerCoords` | 48–52 | Cases (4, 3), (4, 4), (4, 5), (4, 6) |
| `Route18Gate1FGuardScript` | 62–72 | Texte [`Route18Gate1FGuardText`](Route18Gate1F.md#route18gate1fguardyouneedabicycletext) · Direction `PAD_RIGHT` · Marche imposée · Suite → `Route18Gate1FPlayerMovingRightScript` |
| `Route18Gate1FPlayerMovingRightScript` | 75–84 | Effacer `BIT_SCRIPTED_MOVEMENT_STATE` · Suite → `Route18Gate1FDefaultScript` |
| [`Route18Gate1FGuardText`](Route18Gate1F.md#route18gate1fguardyouneedabicycletext) | 92–97 | Vers `Route16Gate1FIsBicycleInBagScript` · Texte [`_Route18Gate1FGuardCyclingRoadUphillText`](Route18Gate1F.md#route18gate1fguardcyclingroaduphilltext) |
| `Route18Gate1FGuardText.no_bike` | 99–100 | Texte [`_Route18Gate1FGuardYouNeedABicycleText`](Route18Gate1F.md#route18gate1fguardyouneedabicycletext) |

## Dialogues anglais

### Route18Gate1FGuardYouNeedABicycleText

`_Route18Gate1FGuardYouNeedABicycleText` · [text/Route18Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18Gate1F.asm#L1) · `Route18Gate1FGuardText.YouNeedABicycleText`

~~~text
You need a BICYCLE
for CYCLING ROAD!
~~~

### Route18Gate1FGuardCyclingRoadUphillText

`_Route18Gate1FGuardCyclingRoadUphillText` · [text/Route18Gate1F.asm:6](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18Gate1F.asm#L6) · `Route18Gate1FGuardText.CyclingRoadUphillText`

~~~text
CYCLING ROAD is
all uphill from
here.
~~~

### Route18Gate1FGuardExcuseMeText

`_Route18Gate1FGuardExcuseMeText` · [text/Route18Gate1F.asm:12](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route18Gate1F.asm#L12) · `Route18Gate1FGuardExcuseMeText`

~~~text
Excuse me!
~~~

## Accès et passages

Sources · `data/maps/objects/Route18Gate1F.asm` et `data/maps/headers/Route18Gate1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 0, 4 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 0, 5 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 7, 4 | Retour dynamique (`LAST_MAP`) | 3 |
| 4 | 7, 5 | Retour dynamique (`LAST_MAP`) | 4 |
| 5 | 6, 8 | [Route18Gate2F](Route18Gate2F.md) | 1 |
