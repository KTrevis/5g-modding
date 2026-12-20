# Routes 5 à 8 · Souterrains et gardes

## Deux itinéraires indépendants

| Départ | Trajet sans autorisation | Référence des sorties 1G |
| --- | --- | --- |
| Azuria, au sud | Route 5 → souterrain nord–sud → Route 6 → [Carmin](carmin.md) | `data/maps/objects/UndergroundPathNorthSouth.asm` |
| [Lavanville](lavanville.md), à l’ouest | Route 8 → souterrain est–ouest → Route 7 → [Céladopole](celadopole.md) | `data/maps/objects/UndergroundPathWestEast.asm` |

- Les dresseurs des Routes 6 et 8 ont leurs propres états dans `scripts/Route6.asm` et `scripts/Route8.asm`. Leur défaite ne déverrouille aucun poste.
- Sur la Route 5, la Pension accepte un Pokémon si le joueur en garde au moins un. Au retrait, vérifier la place dans l’équipe et le paiement. Voir `scripts/Daycare.asm` et `text/Daycare.asm` → [`_DaycareGentlemanOweMoneyText`](cartes/Daycare.md#daycaregentlemanowemoneytext).
- À l’entrée du souterrain côté Route 5, `scripts/UndergroundPathRoute5.asm` propose l’échange facultatif `TRADE_FOR_SPOT`.

## Une seule boisson pour les quatre postes

1. Dans `scripts/Route5Gate.asm`, `Route5GateDefaultScript` vérifie le passage sur les deux cases surveillées. L’interaction directe avec le garde passe par `SaffronGateGuardText`. Sans boisson, le garde fait reculer le joueur.
2. `engine/events/saffron_guards.asm` → `RemoveGuardDrink` retire la première boisson disponible dans l’ordre de `data/items/guard_drink_items.asm` — `FRESH_WATER`, `SODA_POP`, `LEMONADE`. Le toit du grand magasin en fournit. Le thé de la 3G ne fait pas partie de cette liste.
3. Le poste valide `BIT_GAVE_SAFFRON_GUARDS_DRINK`. Les scripts `scripts/Route6Gate.asm`, `scripts/Route7Gate.asm` et `scripts/Route8Gate.asm` consultent le même bit. Le passage est désormais libre depuis chaque route.
4. Le sauvetage de [M. Fuji](lavanville.md) déplace un autre garde devant la Sylphe. Ces états sont indépendants.

**Anglais** — `text/SaffronGates.asm` → [`_SaffronGateGuardGeeImThirstyText`](cartes/SaffronGates.md#saffrongateguardgeeimthirstytext), [`_SaffronGateGuardYouCanGoOnThroughText`](cartes/SaffronGates.md#saffrongateguardyoucangoonthroughtext), [`_SaffronGateGuardThanksForTheDrinkText`](cartes/SaffronGates.md#saffrongateguardthanksforthedrinktext).

**Contrôles 5G** — Les [plans du projet](../maps/README.md) placent les souterrains en 700–702 et 704–706. Traverser chacun dans les deux sens avant le paiement. Tester les trois cases de largeur du poste est. Entrer avec plusieurs boissons, recharger, puis traverser les trois autres postes sans nouvelle consommation.

## Fiches de référence 1G

[Daycare](cartes/Daycare.md) · [Route5](cartes/Route5.md) · [Route5Gate](cartes/Route5Gate.md) · [Route6](cartes/Route6.md) · [Route6Gate](cartes/Route6Gate.md) · [Route7](cartes/Route7.md) · [Route7Gate](cartes/Route7Gate.md) · [Route8](cartes/Route8.md) · [Route8Gate](cartes/Route8Gate.md) · [UndergroundPathNorthSouth](cartes/UndergroundPathNorthSouth.md) · [UndergroundPathRoute5](cartes/UndergroundPathRoute5.md) · [UndergroundPathRoute6](cartes/UndergroundPathRoute6.md) · [UndergroundPathRoute7](cartes/UndergroundPathRoute7.md) · [UndergroundPathRoute7Copy](cartes/UndergroundPathRoute7Copy.md) · [UndergroundPathRoute8](cartes/UndergroundPathRoute8.md) · [UndergroundPathWestEast](cartes/UndergroundPathWestEast.md)
