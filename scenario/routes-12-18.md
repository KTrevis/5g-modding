# Vers Parmanie · Routes 12 à 18

## Deux Ronflex indépendants

La Poké Flûte obtenue chez M. Fuji sert sur les deux routes. Dans `engine/items/item_effects.asm`, `ItemUsePokeFlute` sélectionne le Ronflex voisin. Chaque route possède ses propres états.

| Route | Demande de combat | Rencontre terminée | Texte anglais |
| --- | --- | --- | --- |
| 12 | `EVENT_FIGHT_ROUTE12_SNORLAX` | `EVENT_BEAT_ROUTE12_SNORLAX` | `text/Route12.asm` → [`_Route12SnorlaxWokeUpText`](cartes/Route12.md#route12snorlaxwokeuptext) |
| 16 | `EVENT_FIGHT_ROUTE16_SNORLAX` | `EVENT_BEAT_ROUTE16_SNORLAX` | `text/Route16.asm` → [`_Route16SnorlaxWokeUpText`](cartes/Route16.md#route16snorlaxwokeuptext) |

Dans `scripts/Route12.asm` et `scripts/Route16.asm`, le script masque le sprite avant le combat de niveau 30. Le retour après capture évite le message de départ. Le chemin de défaite réinitialise le script avant de poser l'état de fin. Vérifier séparément la visibilité du sprite après défaite et après fuite.

### Huitième vague dans Eidos

- [Réveil](../mods/kanto/fuchsia.lua) sur la Route 12 en (268, 258) et sur la Route 16 en (53, 203). Sur le ponton, Ronflex occupe les colonnes 268 et 269 et les rangées 257 et 258. Les quatre cases déclenchent la même interaction et se libèrent ensemble. Sur la Route 16, les buissons limitent le passage à une case. Sans la flûte, sans équipe ou en cas de refus, le passage reste fermé.
- Une victoire, une capture ou une fuite libère seulement la route concernée. Après une défaite, le retour sur la carte rétablit Ronflex. Les deux états persistent séparément. La flûte reste dans le sac.
- [Tests Lua](../mods/kanto/tests/fuchsia.lua) des issues et du rechargement. Les captures Eidos montrent les deux victoires dans des parties de test indépendantes.
- Détails du parcours par les [pontons](pontons.md) ou par la [Piste Cyclable](piste.md).

## Est par les pontons

- Rejoindre la Route 12 depuis Lavanville ou la Route 11. Le poste propose la CT39 (`scripts/Route12Gate2F.asm`). La maison du pêcheur propose la Méga Canne (`scripts/Route12SuperRodHouse.asm`).
- Après Ronflex, suivre les pontons puis les Routes 13, 14 et 15 jusqu'à [Parmanie](parmanie.md). Les combats de route sont indépendants du trajet ouest. Voir `scripts/Route13.asm`, `scripts/Route14.asm` et `scripts/Route15.asm`.
- À l'étage du poste de la Route 15, l'assistant vérifie 50 espèces possédées pour le Multi Exp. `scripts/Route15Gate2F.asm` pose `EVENT_GOT_EXP_ALL` après remise.

## Ouest par la Piste Cyclable

- Depuis Céladopole, distinguer la branche nord accessible avec Coupe et la piste au sud. La maison au nord propose Vol, `EVENT_GOT_HM02` dans `scripts/Route16FlyHouse.asm`. Voir `text/Route16FlyHouse.asm` → [`_Route16FlyHouseBrunetteGirlReceivedHM02Text`](cartes/Route16FlyHouse.md#route16flyhousebrunettegirlreceivedhm02text). Hors combat, Vol requiert le Badge Foudre selon `engine/menus/start_sub_menus.asm`.
- Libérer le passage de la Route 16. Les postes des Routes 16 et 18 contrôlent la bicyclette avec `Route16Gate1FIsBicycleInBagScript` dans `scripts/Route16Gate1F.asm` et `scripts/Route18Gate1F.asm`. Descendre la Route 17 puis rejoindre Parmanie à l'est. Les combats de la piste figurent dans `scripts/Route17.asm`.

## Contrôles 5G

Comparer les [accès de la Route 16](../maps/route-16.md) et le [poste de la Route 18](../maps/route-18.md). Tester chaque trajet en laissant l'autre Ronflex intact. Vérifier les deux sens sans bicyclette, la sortie du mode vélo, l'accès indépendant à Vol et le seuil du Multi Exp à 49 puis 50 espèces.

## Fiches de référence 1G

[Route12](cartes/Route12.md) · [Route12Gate1F](cartes/Route12Gate1F.md) · [Route12Gate2F](cartes/Route12Gate2F.md) · [Route12SuperRodHouse](cartes/Route12SuperRodHouse.md) · [Route13](cartes/Route13.md) · [Route14](cartes/Route14.md) · [Route15](cartes/Route15.md) · [Route15Gate1F](cartes/Route15Gate1F.md) · [Route15Gate2F](cartes/Route15Gate2F.md) · [Route16](cartes/Route16.md) · [Route16FlyHouse](cartes/Route16FlyHouse.md) · [Route16Gate1F](cartes/Route16Gate1F.md) · [Route16Gate2F](cartes/Route16Gate2F.md) · [Route17](cartes/Route17.md) · [Route18](cartes/Route18.md) · [Route18Gate1F](cartes/Route18Gate1F.md) · [Route18Gate2F](cartes/Route18Gate2F.md)
