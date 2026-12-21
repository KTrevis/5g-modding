# Traversée de la Grotte

Le [parcours de la vague 4](grotte.md) utilise les plans existants du [rez-de-chaussée](../maps/plans/grotte.json) et du [sous-sol](../maps/plans/grotte-ss1.json). Les coordonnées ci-dessous sont locales aux plans, dans l’ordre `x, z`.

## Éclairage

- Entrer depuis la Route 10 avec le badge d’Argenta et un Pokémon qui connaît Flash. La CT70 native permet d’apprendre la capacité 148. Un œuf ne compte pas.
- Accepter la proposition pour éclairer les deux étages. Après un refus, parler au guide en [27, 16] ou lire le panneau en [22, 45] pour choisir à nouveau.
- Traverser dans le noir reste possible. L’éclairage accompagne le joueur pendant les changements d’étage et après une sauvegarde dans la Grotte. Une sortie par la Route 10 ou une défaite avec retour au Centre termine la visite.

## Chemin vers Lavanville

Entrer par la porte nord en [17, 28] sur la Route 10. Les positions du tableau indiquent les cases où se placer avant d’avancer dans la direction indiquée. Pour revenir, utiliser les mêmes passages dans l’ordre inverse, depuis les cases d’arrivée.

| Étage | Départ | Direction | Arrivée | Dresseurs du secteur |
| --- | --- | --- | --- | --- |
| RDC | 52, 14 | Droite | SS1 en 47, 40 | Eli et Flint |
| SS1 | 40, 15 | Droite | RDC en 13, 14 | Reed, Cliff, Ivo, Jules et Wade |
| RDC | 27, 25 | Droite | SS1 en 34, 24 | Cairn et Alden |
| SS1 | 11, 15 | Gauche | RDC en 52, 33 | Bert, Ada et Rory |
| RDC | 26, 49 | Bas | Route 10, porte sud en 6, 79 | Pia, Jill et Bea |

Les quinze dresseurs acceptent un défi au contact ou au passage dans leur champ de vision. Une victoire débloque la réplique de fin. Les défaites permettent de retenter le duel. Les gains sont ceux du combat natif.

## Vérification

Depuis la racine du dépôt, lancer `lua mods/kanto/tests/tunnel.lua`. Le test utilise le SDK de quête avec un terrain simulé. Il vérifie les conditions de Flash, la persistance entre les étages, les deux interactions de rappel, les victoires et la reprise après une défaite. Dans Eidos, vérifier les transitions du tableau dans les deux sens et la sortie sans Flash.
