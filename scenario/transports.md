# Ascenseurs et ferry

[Parcours](walkthrough.md) · [Sylphe SARL](silph.md) · [Repaire Rocket](hideout.md) · [Îles Sevii](sevii.md)

## Cabines

Se placer face aux portes coulissantes et marcher vers le nord. Au centre commercial, parler à l’employée à gauche de l’entrée. Dans les autres cabines, le personnage avance de deux pas et se retourne. Le menu s’ouvre automatiquement. Après annulation, examiner la main courante au centre du mur nord pour choisir à nouveau.

La lumière de la gaine défile derrière la vitre pendant le trajet. Son reflet traverse le sol. Pour sortir, marcher vers le sud au milieu de la cabine. Les portes s’ouvrent sur le palier choisi. Annuler conserve le palier de départ.

| Cabine | Zone | Arrêts |
| --- | --- | --- |
| Centre commercial | 583 | 1F à 5F. Escalier pour le toit. |
| Sylphe SARL | 494 | 1F à 11F. Les contrôles de la Carte Magn. restent actifs. |
| Repaire Rocket | 590 | B1F, B2F, B4F. Le menu vérifie la Clé Asc. dans le sac. |
| Tour Dresseurs | 966 | Descente depuis le toit seulement. Sortie automatique au hall. |

Dans chaque bâtiment, les [plans](../maps/plans) réservent le même indice de porte à tous les étages. Le [script commun](../mods/kanto/elevators.lua) conserve la zone dans `liftFloor`. À la sortie, le gestionnaire `map.warp` remplace uniquement la zone cible. Le moteur garde le seuil et son animation. Le chargement replace le joueur à l’intérieur si une ancienne sauvegarde indique une position hors de la nouvelle cabine.

La [cabine HeartGold](../scenario/models/hgss/README.md#elevators) utilise la matrice 262. Voir [le script du grand magasin](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/script/scr_seq/scr_seq_0795_T07R0107.s), [la cabine sans employée](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/fielddata/script/scr_seq/scr_seq_0801_T07R0206.s) et [la routine de trajet](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/asm/overlay_02_02248728.s#L7340). Les arrêts restent ceux de la campagne Kanto. Le sprite 80 de Noir reprend le rôle de la réceptionniste du magasin.

Références de Rouge et Bleu, dans `pokered/scripts` à la révision `1982c0c` — `CeladonMartElevator.asm`, `RocketHideoutElevator.asm`, `SilphCoElevator.asm`, en particulier `DisplayElevatorFloorMenu` et `ShakeElevator`. Pour la tour, voir `pokefirered/data/maps/TrainerTower_Elevator/scripts.inc`, `TrainerTower_Elevator_EventScript_SelectLobby` et `TrainerTower_Elevator_EventScript_SelectRoof`.

## Traversée

Les dix quais de Cramois’Île et de Sevii sont intégrés à la carte de leur ville ou de leur île, comme celui de Carmin sur Mer. On y marche sans chargement, la cabine du ferry est la seule transition. Les [positions des quais](../mods/kanto/piers.lua) servent à l’embarquement, au débarquement et aux scènes de Léo. Les anciennes cartes 804 et 819 à 827 restent compilées pour les sauvegardes faites sur place. Le script [`old_piers.lua`](../mods/kanto/old_piers.lua) conduit alors le joueur au quai de la ville.

Parler au marin du quai ou rejoindre le bout de la jetée. Après accord, le joueur contourne le marin et marche jusqu’à la passerelle ([script](../mods/kanto/ferry_boarding.lua)). À Carmin sur Mer, le marin de la ville indique le chemin. Celui de la jetée orientale contrôle le passe et fait embarquer. À bord, le [commissaire](../mods/kanto/ferry.lua) propose les destinations accessibles. La ville de départ ne figure pas dans la liste. Annuler ramène au quai de départ. Le tapis rouge permet aussi de quitter la cabine. En cas d’échec de la transition, reparler au commissaire.

- Le Tri-Passe ouvre les trois premières îles. Le retour à Kanto reste fermé pendant la mission de Léo.
- Le Passe Prisme ouvre les quatre îles suivantes après la remise du Rubis. Les deux billets spéciaux permettent de sélectionner le Roc Nombri et l’Île Aurore.
- Le trajet vers Carmin devient disponible après le départ de l’Océane et le retour de Léo. Le mod conserve le quai supplémentaire de Cramois’Île.
- Le commissaire ne retire aucun billet. La sauvegarde conserve le port d’embarquement dans `ferryPort`. Sur une ancienne sauvegarde à bord, le repli est l’Île 1 pendant la mission de Léo et Cramois’Île sinon.

L’Île 6 a un quai plus court, limité au sud par une rangée de récifs. Sur l’Île 7, le bateau pointe vers l’est pour laisser libre le pont voisin.

La [traversée](../mods/kanto/ferry_scene.lua) suit le bateau 3D de Pokémon Noir pendant 180 images. Le [plan de la cabine](../maps/plans/sevii-ferry.json) place la mer animée `sea_mizu1` hors de la zone jouable. Le navire `c03_ship_05` (43680) est celui des onze quais. En mer, le modèle est relevé de 0,55 case pour laisser apparaître l’écume. Les récifs utilisent les modèles 40967 et 40968. Le fondu du jeu mène directement au quai choisi.

[Traversée de l’Île 2 à l’Île 1 dans Eidos](../build-atlas/refonte/ferry/ferry.mp4), à vitesse normale, sans piste audio, avec les passes débloqués sur un profil de test.

Le [script de référence](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/scripts/seagallop.inc) utilise `EventScript_ChooseDestFromOneIsland`, `EventScript_SailToDest` et `EventScript_SetSail`. Pour le premier voyage et son retour, [Léo](sevii.md#premier-voyage) choisit la destination.

## Vérification

Depuis la racine, lancer `lua mods/kanto/tests/transports.lua`. Le test simule la sélection depuis chaque étage, la sauvegarde, une sortie refusée, les restrictions de la tour, les trajets avec ou sans passe et les anciennes sauvegardes. Les tests de Kenon vérifient les 21 portes, les quatre seuils communs et les arrivées du ferry.

[Les quatre trajets dans Eidos](../build-atlas/refonte/ascenseurs.mp4) sont filmés à vitesse normale, sans piste audio. Chaque essai démarre sur le palier avec un profil de test qui possède la Clé Asc.

- [Centre commercial, 1F vers 2F](../build-atlas/refonte/lift-store/lift-store.mp4)
- [Repaire Rocket, B1F vers B4F](../build-atlas/refonte/lift-rocket/lift-rocket.mp4)
- [Sylphe SARL, 1F vers 3F](../build-atlas/refonte/lift-silph/lift-silph.mp4)
- [Tour Dresseurs, toit vers hall](../build-atlas/refonte/lift-tower/lift-tower.mp4)
