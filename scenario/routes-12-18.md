# Vers Parmanie · Routes 12 à 18

## Deux Ronflex indépendants

La Poké Flûte obtenue chez M. Fuji sert sur les deux routes. Dans `engine/items/item_effects.asm`, `ItemUsePokeFlute` sélectionne le Ronflex voisin. Chaque route possède ses propres états.

| Route | Demande de combat | Rencontre terminée | Texte anglais |
| --- | --- | --- | --- |
| 12 | `EVENT_FIGHT_ROUTE12_SNORLAX` | `EVENT_BEAT_ROUTE12_SNORLAX` | `text/Route12.asm` → `_Route12SnorlaxWokeUpText` |
| 16 | `EVENT_FIGHT_ROUTE16_SNORLAX` | `EVENT_BEAT_ROUTE16_SNORLAX` | `text/Route16.asm` → `_Route16SnorlaxWokeUpText` |

Dans `scripts/Route12.asm` et `scripts/Route16.asm`, le script masque le sprite avant le combat de niveau 30. Le retour après capture évite le message de départ. Le chemin de défaite réinitialise le script avant de poser l'état de fin. Vérifier séparément la visibilité du sprite après défaite et après fuite.

## Est par les pontons

- Rejoindre la Route 12 depuis Lavanville ou la Route 11. Le poste propose la CT39 (`scripts/Route12Gate2F.asm`). La maison du pêcheur propose la Méga Canne (`scripts/Route12SuperRodHouse.asm`).
- Après Ronflex, suivre les pontons puis les Routes 13, 14 et 15 jusqu'à [Parmanie](parmanie.md). Les combats de route sont indépendants du trajet ouest. Voir `scripts/Route13.asm`, `scripts/Route14.asm` et `scripts/Route15.asm`.
- À l'étage du poste de la Route 15, l'assistant vérifie 50 espèces possédées pour le Multi Exp. `scripts/Route15Gate2F.asm` pose `EVENT_GOT_EXP_ALL` après remise.

## Ouest par la Piste Cyclable

- Depuis Céladopole, distinguer la branche nord accessible avec Coupe et la piste au sud. La maison au nord propose Vol, `EVENT_GOT_HM02` dans `scripts/Route16FlyHouse.asm`. Voir `text/Route16FlyHouse.asm` → `_Route16FlyHouseBrunetteGirlReceivedHM02Text`. Hors combat, Vol requiert le Badge Foudre selon `engine/menus/start_sub_menus.asm`.
- Libérer le passage de la Route 16. Les postes des Routes 16 et 18 contrôlent la bicyclette avec `Route16Gate1FIsBicycleInBagScript` dans `scripts/Route16Gate1F.asm` et `scripts/Route18Gate1F.asm`. Descendre la Route 17 puis rejoindre Parmanie à l'est. Les combats de la piste figurent dans `scripts/Route17.asm`.

## Contrôles 5G

Comparer les [accès de la Route 16](../maps/route-16.md) et le [poste de la Route 18](../maps/route-18.md). Tester chaque trajet en laissant l'autre Ronflex intact. Vérifier les deux sens sans bicyclette, la sortie du mode vélo, l'accès indépendant à Vol et le seuil du Multi Exp à 49 puis 50 espèces.
