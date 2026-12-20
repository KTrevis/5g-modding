# Route16Gate1F

[Vers Parmanie](../routes-12-18.md) · [Toutes les cartes](README.md) · [Parcours](../progression.md) · [Interactions partagées](../interactions-partagees.md)

## Acteurs et interactions

| X, Y | Acteur ou décor | Mouvement initial | Identifiant du texte | Entrée du script |
| --- | --- | --- | --- | --- |
| 4, 5 | `ROUTE16GATE1F_GUARD` | Fixe, sud | `TEXT_ROUTE16GATE1F_GUARD` | [`Route16Gate1FGuardText`](Route16Gate1F.md#route16gate1fguardnopedestriansallowedtext) |
| 4, 3 | `ROUTE16GATE1F_GAMBLER` | Fixe, sans direction imposée | `TEXT_ROUTE16GATE1F_GAMBLER` | [`Route16Gate1FGamblerText`](Route16Gate1F.md#route16gate1fgamblertext) |

## Conditions et déroulement

### `scripts/Route16Gate1F.asm`

| Scène ou variante | Lignes | Repères de lecture |
| --- | --- | --- |
| `Route16Gate1F_Script` | 2–7 | Effacer `BIT_ALWAYS_ON_BIKE` |
| `Route16Gate1FDefaultScript` | 17–41 | Vers `Route16Gate1FIsBicycleInBagScript` · Voir `.StopsPlayerCoords` · Tester la position → hors zone : retour · Texte [`_Route16Gate1FGuardWaitUpText`](Route16Gate1F.md#route16gate1fguardwaituptext) · Comparer `wCoordIndex` à `$1` → égal : `.next_to_counter` · Direction `PAD_UP` |
| `Route16Gate1FDefaultScript` | 17–41 | Marche imposée · Suite → `Route16Gate1FPlayerMovingUpScript` |
| `Route16Gate1FDefaultScript.next_to_counter` | 43–45 | Suite → `Route16Gate1FGuardScript` |
| `Route16Gate1FDefaultScript.StopsPlayerCoords` | 48–52 | Cases (4, 7), (4, 8), (4, 9), (4, 10) |
| `Route16Gate1FGuardScript` | 62–72 | Texte [`Route16Gate1FGuardText`](Route16Gate1F.md#route16gate1fguardnopedestriansallowedtext) · Direction `PAD_RIGHT` · Marche imposée · Suite → `Route16Gate1FPlayerMovingRightScript` |
| `Route16Gate1FPlayerMovingRightScript` | 75–84 | Effacer `BIT_SCRIPTED_MOVEMENT_STATE` · Suite → `Route16Gate1FDefaultScript` |
| `Route16Gate1FIsBicycleInBagScript` | 87–88 | Vérifier le sac `BICYCLE` |
| [`Route16Gate1FGuardText`](Route16Gate1F.md#route16gate1fguardnopedestriansallowedtext) | 97–102 | Vers `Route16Gate1FIsBicycleInBagScript` · Texte [`_Route16Gate1FGuardCyclingRoadExplanationText`](Route16Gate1F.md#route16gate1fguardcyclingroadexplanationtext) |
| `Route16Gate1FGuardText.no_bike` | 104–105 | Texte [`_Route16Gate1FGuardNoPedestriansAllowedText`](Route16Gate1F.md#route16gate1fguardnopedestriansallowedtext) |

## Dialogues anglais

### Route16Gate1FGuardNoPedestriansAllowedText

`_Route16Gate1FGuardNoPedestriansAllowedText` · [text/Route16Gate1F.asm:1](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate1F.asm#L1) · `Route16Gate1FGuardText.NoPedestriansAllowedText`

~~~text
No pedestrians
are allowed on
CYCLING ROAD!
~~~

### Route16Gate1FGuardCyclingRoadExplanationText

`_Route16Gate1FGuardCyclingRoadExplanationText` · [text/Route16Gate1F.asm:7](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate1F.asm#L7) · `Route16Gate1FGuardText.CyclingRoadExplanationText`

~~~text
CYCLING ROAD is a
downhill course
by the sea. It's
a great ride.
~~~

### Route16Gate1FGuardWaitUpText

`_Route16Gate1FGuardWaitUpText` · [text/Route16Gate1F.asm:14](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate1F.asm#L14) · `Route16Gate1FGuardWaitUpText`

~~~text
Excuse me! Wait
up please!
~~~

### Route16Gate1FGamblerText

`_Route16Gate1FGamblerText` · [text/Route16Gate1F.asm:19](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/text/Route16Gate1F.asm#L19) · `Route16Gate1FGamblerText`

~~~text
How'd you get in?
Good effort!
~~~

## Accès et passages

Sources · `data/maps/objects/Route16Gate1F.asm` et `data/maps/headers/Route16Gate1F.asm`

| N° | X, Y | Destination | Entrée cible |
| --- | --- | --- | --- |
| 1 | 0, 8 | Retour dynamique (`LAST_MAP`) | 1 |
| 2 | 0, 9 | Retour dynamique (`LAST_MAP`) | 2 |
| 3 | 7, 8 | Retour dynamique (`LAST_MAP`) | 3 |
| 4 | 7, 9 | Retour dynamique (`LAST_MAP`) | 3 |
| 5 | 0, 2 | Retour dynamique (`LAST_MAP`) | 5 |
| 6 | 0, 3 | Retour dynamique (`LAST_MAP`) | 6 |
| 7 | 7, 2 | Retour dynamique (`LAST_MAP`) | 7 |
| 8 | 7, 3 | Retour dynamique (`LAST_MAP`) | 8 |
| 9 | 6, 12 | [Route16Gate2F](Route16Gate2F.md) | 1 |
