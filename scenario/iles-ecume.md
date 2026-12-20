# Îles Écume · Routes 19 et 20

## Traversée depuis Parmanie

- Depuis [Parmanie](parmanie.md), utiliser Surf vers le sud sur la Route 19, puis vers l'ouest sur la Route 20. Les combats de nageurs relèvent de `scripts/Route19.asm` et `scripts/Route20.asm`. La [Route 21](cramois-ile.md) offre un autre accès à Cramois'Île.
- Avec Force, faire descendre les deux rochers du rez-de-chaussée par les trous successifs. Les scripts `scripts/SeafoamIslands1F.asm`, `scripts/SeafoamIslandsB1F.asm` et `scripts/SeafoamIslandsB2F.asm` mémorisent chaque chute. À B3F, `scripts/SeafoamIslandsB3F.asm` teste ensemble `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` et `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE`. Une seule chute ne neutralise pas le courant.
- Une seconde paire de rochers de B3F contrôle le courant du niveau inférieur. Dans `scripts/SeafoamIslandsB4F.asm`, suivre `SeafoamIslandsB4FDefaultScript` et les deux états `EVENT_SEAFOAM4_BOULDER1_DOWN_HOLE` et `EVENT_SEAFOAM4_BOULDER2_DOWN_HOLE`. Cette énigme permet d'approcher Artikodin.
- Au retour sur la Route 20, `Route20BoulderScript` traite les paires séparément. Chaque paire incomplète retrouve ses positions de départ. Conserver les paires complètes.

## Rencontre facultative

Le placement de `data/maps/objects/SeafoamIslandsB4F.asm` fixe Artikodin au niveau 50. `ArticunoTrainerHeader` utilise `EVENT_BEAT_ARTICUNO`. La rencontre ne donne aucun badge et ne conditionne pas l'arène de Cramois'Île.

Textes anglais dans `text/SeafoamIslandsB4F.asm` → [`_SeafoamIslandsB4FBouldersSignText`](cartes/SeafoamIslandsB4F.md#seafoamislandsb4fboulderssigntext), [`_SeafoamIslandsB4FDangerSignText`](cartes/SeafoamIslandsB4F.md#seafoamislandsb4fdangersigntext) et [`_SeafoamIslandsB4FArticunoBattleText`](cartes/SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext).

## Contrôles 5G

Aucun plan dédié identifié dans `maps/plans/`. Comparer les arrivées des trous avec `data/maps/SeafoamIslands_B4F/map.json` côté 3G. Tester les deux entrées, la dérive sans rocher, la sortie après une seule chute et le retour après résolution. Vérifier le sort du sprite après capture, fuite, K.O. ou défaite du joueur.

## Fiches de référence 1G

[Route19](cartes/Route19.md) · [Route20](cartes/Route20.md) · [SeafoamIslands1F](cartes/SeafoamIslands1F.md) · [SeafoamIslandsB1F](cartes/SeafoamIslandsB1F.md) · [SeafoamIslandsB2F](cartes/SeafoamIslandsB2F.md) · [SeafoamIslandsB3F](cartes/SeafoamIslandsB3F.md) · [SeafoamIslandsB4F](cartes/SeafoamIslandsB4F.md)
