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

## Vague 3 dans Eidos

Le [script des passages](../mods/kanto/passages.lua) et ses [champs persistants](../mods/kanto/passages_fields.lua) utilisent les coordonnées de la matrice 281 en extérieur. La Route 5 commence en (160, 96), la Route 6 en (128, 192). Les dialogues anglais sont propres au mod.

- **Route 5** — La Pension (472) utilise le service natif de garde. Le joueur choisit un partenaire, puis confirme le dépôt. Le retrait coûte 100 plus 100 par niveau gagné. Eidos vérifie l’identité, la place dans l’équipe et le paiement lors du transfert. La sauvegarde du jeu conserve le pensionnaire.
- **Souterrain** — Les panneaux en (183, 130) et (153, 229) indiquent le détour. Dans l’entrée nord (700), Lina échange SPOT contre un Nidoran♂ de même niveau. Seul un échange réussi valide `tradedSpot`. Dans le couloir (701), examiner (14, 5) pour une Guérison et (16, 48) pour un Spécial +. Les [deux objets cachés](cartes/UndergroundPathNorthSouth.md) restent disponibles si le sac est plein. Une habitante indique la direction du port à la sortie sud (702).
- **Route 6** — Les [six équipes](cartes/Route6.md) ont des indicateurs de victoire indépendants. Finn et Mia attendent une interaction au virage. Roy surveille quatre cases devant les herbes. Nico surveille le bord de l’étang. Tess et Max surveillent chacun trois cases sur le chemin de Carmin. Une défaite permet de réessayer.
- **Safrania** — Les accès nord (471) et est (495) utilisent les sorties extérieures. Les accès sud (710) et ouest (712) utilisent les postes intérieurs. Le garde refuse le passage et fait reculer le joueur sans boisson. Le retrait réussi d’une seule boisson native (30, 31 ou 32, par priorité croissante d’identifiant) valide `gaveSaffronDrink`. Les autres postes appliquent cette autorisation à l’entrée. La pièce de la Sylphe reste indépendante.

### Vérifications

- [Tests Lua](../mods/kanto/tests/passages.lua) — Largeur de chaque accès, priorité des boissons, refus du sac, rechargement, échecs de dépôt et de retrait, refus de l’échange, dons uniques et reprise après défaite.
- Eidos — Des départs de test séparés couvrent la Pension, SPOT, les panneaux, les deux objets cachés, la traversée nord–sud dans les deux sens, les six victoires et les quatre postes. Le passage ouest utilise une autorisation de test déjà acquise. Le trajet complet de la Route 5 à la Route 6 et le gain de niveau à la Pension restent à vérifier. La [cinquième vague](routes-8-7.md) couvre le souterrain est–ouest dans les deux sens. La remise d’une bouteille achetée à Céladopole a été vérifiée au poste ouest sur le même profil temporaire.

## Fiches de référence 1G

[Daycare](cartes/Daycare.md) · [Route5](cartes/Route5.md) · [Route5Gate](cartes/Route5Gate.md) · [Route6](cartes/Route6.md) · [Route6Gate](cartes/Route6Gate.md) · [Route7](cartes/Route7.md) · [Route7Gate](cartes/Route7Gate.md) · [Route8](cartes/Route8.md) · [Route8Gate](cartes/Route8Gate.md) · [UndergroundPathNorthSouth](cartes/UndergroundPathNorthSouth.md) · [UndergroundPathRoute5](cartes/UndergroundPathRoute5.md) · [UndergroundPathRoute6](cartes/UndergroundPathRoute6.md) · [UndergroundPathRoute7](cartes/UndergroundPathRoute7.md) · [UndergroundPathRoute7Copy](cartes/UndergroundPathRoute7Copy.md) · [UndergroundPathRoute8](cartes/UndergroundPathRoute8.md) · [UndergroundPathWestEast](cartes/UndergroundPathWestEast.md)
