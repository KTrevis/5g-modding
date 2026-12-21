# Îles Écume · Routes 19 et 20

## Référence 1G · Traversée depuis Parmanie

- Depuis [Parmanie](parmanie.md), utiliser Surf vers le sud sur la Route 19, puis vers l'ouest sur la Route 20. Les combats de nageurs relèvent de `scripts/Route19.asm` et `scripts/Route20.asm`. La [Route 21](cramois-ile.md) offre un autre accès à Cramois'Île.
- Avec Force, faire descendre les deux rochers du rez-de-chaussée par les trous successifs. Les scripts `scripts/SeafoamIslands1F.asm`, `scripts/SeafoamIslandsB1F.asm` et `scripts/SeafoamIslandsB2F.asm` mémorisent chaque chute. À B3F, `scripts/SeafoamIslandsB3F.asm` teste ensemble `EVENT_SEAFOAM3_BOULDER1_DOWN_HOLE` et `EVENT_SEAFOAM3_BOULDER2_DOWN_HOLE`. Une seule chute ne neutralise pas le courant.
- Une seconde paire de rochers de B3F contrôle le courant du niveau inférieur. Dans `scripts/SeafoamIslandsB4F.asm`, suivre `SeafoamIslandsB4FDefaultScript` et les deux états `EVENT_SEAFOAM4_BOULDER1_DOWN_HOLE` et `EVENT_SEAFOAM4_BOULDER2_DOWN_HOLE`. Cette énigme permet d'approcher Artikodin.
- Au retour sur la Route 20, `Route20BoulderScript` traite les paires séparément. Chaque paire incomplète retrouve ses positions de départ. Conserver les paires complètes.

## Rencontre facultative

Le placement de `data/maps/objects/SeafoamIslandsB4F.asm` fixe Artikodin au niveau 50. `ArticunoTrainerHeader` utilise `EVENT_BEAT_ARTICUNO`. La rencontre ne donne aucun badge et ne conditionne pas l'arène de Cramois'Île.

Textes anglais dans `text/SeafoamIslandsB4F.asm` → [`_SeafoamIslandsB4FBouldersSignText`](cartes/SeafoamIslandsB4F.md#seafoamislandsb4fboulderssigntext), [`_SeafoamIslandsB4FDangerSignText`](cartes/SeafoamIslandsB4F.md#seafoamislandsb4fdangersigntext) et [`_SeafoamIslandsB4FArticunoBattleText`](cartes/SeafoamIslandsB4F.md#seafoamislandsb4farticunobattletext).

## Adaptation 5G

Les [scènes](../mods/kanto/seafoam.lua) et les [champs de sauvegarde](../mods/kanto/seafoam_fields.lua) utilisent les plans originaux ci-dessous. Les dialogues anglais sont inédits. Les deux matrices conservent leurs origines. Les coordonnées du tableau sont locales aux plans.

| Plan | Zone | Passage |
| --- | --- | --- |
| [Route 19](../maps/plans/route-19.json) | 740 | Sortie sud de Parmanie, plage puis Surf vers l’ouest aux lignes 43 à 50. |
| [Route 20 est](../maps/plans/route-20-est.json) | 741 | Porte (10,14) côté Parmanie. |
| [RDC](../maps/plans/iles-ecume.json) | 742 | Entrées est (23,27) et ouest (8,27). Puits en (20,11) et (26,11). |
| [SS1](../maps/plans/iles-ecume-ss1.json) | 743 | Puits à la ligne 12. |
| [SS2](../maps/plans/iles-ecume-ss2.json) | 744 | Puits à la ligne 13. |
| [SS3](../maps/plans/iles-ecume-ss3.json) | 745 | Courant vers le sud aux colonnes 15 et 16, lignes 4 à 27. Seconde paire de puits à la ligne 16. Échelle (23,23) vers le SS4. |
| [SS4](../maps/plans/iles-ecume-ss4.json) | 746 | Courant vers l’ouest à la ligne 16, colonnes 3 à 28. Artikodin (16,9) sur la rive nord. |
| [Route 20 ouest](../maps/plans/route-20-ouest.json) | 747 | Porte (52,14) côté Cramois’Île. Surf vers l’ouest aux lignes 13 à 16. |

- Les vingt équipes suivent les espèces et niveaux de `data/trainers/parties.asm` et les indices de `data/maps/objects/Route19.asm` et `Route20.asm`. Chaque victoire a son indicateur `foamTrainer1` à `foamTrainer20`. Les nageurs et nageuses utilisent les codes natifs 40 et 41 et les classes 84 et 85. L’ornithologue se tient sur l’îlot ouest. Les noms, attaques, angles de vue et portées sont adaptés à ces routes.
- Surf utilise le terrain natif des plans `surfable`, le Badge Âme et une équipe qui connaît Surf. Pour Force, se placer au nord du rocher, regarder vers le sud et confirmer. Il faut le Badge Prisme et un Pokémon hors Œuf qui connaît Force. Les poussées sont guidées vers le puits voisin.
- Les niveaux de chute `foamWest` et `foamEast` vont de 0 à 3. Les indicateurs `foamDeepWest` et `foamDeepEast` mémorisent la seconde paire de rochers. Une chute du joueur le laisse sur la rive de départ, à distance du prochain rocher. Les deux sorties de la grotte conservent les paires achevées et réinitialisent chaque paire incomplète.
- Les cinq plans utilisent `ice_cave`. Les cristaux bleus sont fixes et les rochers gris peuvent être poussés avec Force. La glace est décorative et ne fait pas glisser le joueur.
- Les deux rochers du RDC doivent atteindre le SS3 pour ouvrir le passage ouest. La seconde paire, poussée du SS3 au SS4, libère la traversée vers Artikodin. Un seul rocher ne suffit pas. En entrant dans chaque étage, le jeu relit les états de sauvegarde et anime les cases actives avec un motif de vagues en zigzag. La dérive se déclenche sur ces mêmes cases, sans dialogue. Le mouvement des vagues cesse une fois le passage libre et Surf conserve son animation habituelle.
- Les positions de chute sont propres à ces galeries. Les coordonnées de `data/maps/SeafoamIslands_B4F/map.json` ne sont pas transposées. Les quatre séries de puits correspondent à `Seafoam1HolesCoords` jusqu’à `Seafoam4HolesCoords` dans les scripts 1G. Les deux panneaux du SS4 indiquent la traversée vers la rive nord et signalent la présence de l’oiseau.
- Artikodin utilise le sprite natif 4241 et le combat sauvage 144 au niveau 50. La fuite, la capture et la victoire activent `beatArticuno`. Refus et défaite permettent un nouvel essai. Aucun badge ni objet ne dépend du combat.

## Contrôles 5G

- Depuis la racine, lancer `lua mods/kanto/tests/seafoam.lua` et `lua mods/kanto/tests/parcel.lua`. Le premier simule Force, les chutes, la dérive et la traversée après les deux poussées, les deux sorties, la sauvegarde, les vingt combats et les issues de la rencontre.
- Dans Eidos, les captures de développement utilisent des copies de sauvegarde avec CS, badges et Pokémon de test. Vérifications effectuées sur les deux côtes, les quatre descentes par échelle, les huit poussées, la dérive et le franchissement après blocage des rapides et le K.O. d’Artikodin. La [fuite face à Artikodin](../build-atlas/fidelite/artikodin/artikodin.mp4) a été vérifiée séparément. La capture et la défaite restent simulées.
- Les avertissements Kenon des zones 740, 741 et 747 concernent l’eau de décor au-delà des récifs. Les passages jouables restent reliés. Les rochers ne couvrent que le contour des récifs pour limiter la taille des blocs en mémoire.

## Fiches de référence 1G

[Route19](cartes/Route19.md) · [Route20](cartes/Route20.md) · [SeafoamIslands1F](cartes/SeafoamIslands1F.md) · [SeafoamIslandsB1F](cartes/SeafoamIslandsB1F.md) · [SeafoamIslandsB2F](cartes/SeafoamIslandsB2F.md) · [SeafoamIslandsB3F](cartes/SeafoamIslandsB3F.md) · [SeafoamIslandsB4F](cartes/SeafoamIslandsB4F.md)
