# Inventaire des sprites de Kanto

[Progression](../progression.md) · [Terrain 1G](gen1.md) · [Équivalents HGSS](hgss.md) · [Catalogue Noir](bw.md) · [Portraits de combat](combats.md)

**HGSS donne un identifiant de terrain et une classe de combat pour les huit champions de Kanto.** Les personnages peuvent avoir changé de tenue, d’âge ou de fonction. Koga appartient au Conseil des Quatre dans HGSS. Blue y dirige une arène. Ni Olga ni Agatha n’ont de modèle individuel identifié dans les tables consultées.

## Quel fichier consulter ?

| Question | Fichier | Clé |
| --- | --- | --- |
| Quel acteur est placé sur la carte de Rouge/Bleu ? | [918 déclarations](gen1.csv) | `map` et `object_id` à partir de 1 |
| Quel équivalent HGSS a été retenu pour cette apparition ? | [Correspondances par placement](hgss.csv) | Même paire, avec `actor` et `sprite` pour contrôle |
| Quelles ressources existent dans Noir ? | [799 codes de terrain](bw.csv) | `code_bw` propre à la 5G |
| Quels codes sont déjà affectés dans Kanto ? | [201 zones compilées](cartes-bw.csv) | Zone 5G, puis ordre dans le fichier d’événements |
| Quel portrait correspond au combat ? | [47 classes 1G et candidats HGSS](combats.md) · [Table de Noir](combat-bw.csv) | Classe du jeu concerné |

Les numéros de carte, de sprite et de classe sont indépendants. Aucun de ces relevés n’ajoute un fichier graphique au mod. La mention d’un équivalent HGSS n’implique ni disponibilité dans Noir ni compatibilité de ses animations.

## Couverture des personnages sur le terrain

Sur 223 cartes 1G, 208 déclarent des acteurs. Les 918 placements se répartissent en 719 apparences humaines, 36 apparences de Pokémon et 163 apparences d’objets. Les répétitions, états masqués et variantes sont comptés. Le joueur contrôlé se charge séparément.

| Correspondance HGSS des 719 apparences humaines | Placements |
| --- | ---: |
| Même personnage nommé | 30 |
| Même catégorie ou métier | 582 |
| Analogie à examiner | 91 |
| Sans candidat retenu | 16 |

Les 16 cas sans candidat couvrent huit cuisiniers, cinq dompteurs, Olga, Agatha et le vieil homme allongé de Jadielle. Un même sprite 1G peut avoir plusieurs rôles. Par exemple, le graphisme de Pierre est aussi celui de Léo humain. Leurs codes HGSS sont respectivement 373 et 235.

## Principaux personnages

| Personnage | Terrain HGSS | Classe de combat HGSS |
| --- | ---: | ---: |
| Pierre | 373 | 98 |
| Ondine | 370 | 103 |
| Major Bob | 368 | 104 |
| Erika | 371 | 105 |
| Koga | 361 | 89 |
| Morgane | 369 | 107 |
| Auguste | 374 | 108 |
| Giovanni | 385 | 124 |
| Blue | 375 | 110 |
| Aldo | 362 | 112 |
| Peter | 364 | 86 ou 123 |
| Sbire Rocket masculin | 222 | 55 |

Les [événements HGSS témoins](hgss.md) et les [exemples de dresseurs](combats.md) permettent de contrôler ces valeurs. Les 51 placements 1G avec la tenue Rocket partagent un candidat. Le recruteur déguisé de la Route 24 conserve une apparence distincte avant le combat.

## Ressources natives de Noir

Le [catalogue](bw.csv) distingue 759 codes de terrain en 2D, 10 modèles 3D et 30 codes sans dessin direct. Les 151 espèces de Kanto ont une entrée de terrain. Une espèce peut nécessiter une pose particulière, comme Ronflex couché. Les 55 catégories 1G liées à au moins un code dans le CSV comprennent des analogies et des remplacements du mod.

Pour un personnage nommé, consulter d’abord le rôle dans [le relevé par apparition](hgss.csv). La colonne `sprite_1g` du catalogue Noir relie les apparences génériques, parfois à plusieurs candidats séparés par `|`. Elle ne suffit pas pour choisir une identité. Le scientifique 73 convient par exemple à un employé de laboratoire, mais son association à `SPRITE_SUPER_NERD` ne permet pas de reconnaître Pierre.

## État du mod

- Les fichiers d’événements contiennent 156 placements statiques dans 44 zones, dont 80 dans dix Centres Pokémon. Ce décompte inclut les objets et exclut les acteurs créés à l’exécution. Il ne donne pas un taux d’avancement sur les 918 placements 1G.
- Le [laboratoire](../../maps/plans/laboratoire-chen.json) utilise déjà des planches propres à Chen (203) et Blue (202). Le [duel](../../mods/kanto/blue.lua) référence séparément la classe 103 de Noir. Le même numéro dans HGSS désigne Ondine.
- Les emplacements centraux d’[Argenta](../../maps/plans/argenta-arene.json) et d’[Azuria](../../maps/plans/azuria-arene.json) utilisent tous deux le scientifique 73. Les quatre sous-sols du repaire Rocket ne contiennent encore aucun placement statique.
- Priorité de contrôle visuel pour les personnages nommés, les poses spéciales et les 91 analogies. Vérifier séparément les directions de marche, l’échelle, les couleurs et les portraits en combat.

## Vérifier les relevés

Depuis la racine du dépôt, exécuter `python3 scenario/sprites/verifier.py`. Avec une copie locale de [pokeheartgold à la révision auditée](https://github.com/pret/pokeheartgold/tree/da82c9d3c31ead534cc587721d8ab383fc608006), ajouter `--hgss /chemin/vers/pokeheartgold` pour contrôler aussi les constantes et les 76 fichiers témoins. Ces contrôles portent sur les données et les références. Ils ne testent pas le rendu dans le jeu.

## Les 16 apparitions humaines sans équivalent HGSS retenu

Rouge Feu et Vert Feuille fournissent des références complémentaires dans leurs [constantes de terrain](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/include/constants/event_objects.h) et [constantes de combat](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/include/constants/trainers.h). Les numéros du tableau sont propres à cette version 3G. Le style et les dimensions restent à examiner.

| Rôle 1G | Placements | Terrain 3G | Portrait 3G | Preuve |
| --- | ---: | --- | --- | --- |
| Olga | 1 | 77 `LORELEI` | 112 | [Salle d’Olga](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PokemonLeague_LoreleisRoom/map.json) |
| Agatha | 1 | 75 `AGATHA` | 114 | [Salle d’Agatha](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/PokemonLeague_AgathasRoom/map.json) |
| Cuisiniers | 8 | 59 `CHEF` | — | [Sept dans la cuisine](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/SSAnne_Kitchen/map.json) et [un au restaurant](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/CeladonCity_Restaurant/map.json) |
| Dompteurs | 5 | 25 `MAN`, apparence générique | 103 | [Parmanie](https://github.com/pret/pokefirered/tree/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/FuchsiaCity_Gym), [Jadielle](https://github.com/pret/pokefirered/tree/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ViridianCity_Gym) et [Route Victoire](https://github.com/pret/pokefirered/tree/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/VictoryRoad_2F), en croisant chaque `map.json` avec `scripts.inc` |
| Vieil homme allongé | 1 | 34 `OLD_MAN_LYING_DOWN` | — | [Changement de pose à Jadielle](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/maps/ViridianCity/scripts.inc#L24) |

Le quatrième portrait de combat manquant dans HGSS a aussi une piste en 3G. Le joueur de jeux d’argent correspond à la classe `GAMER` et au portrait 97, par exemple [Hugo](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/src/data/trainers.h#L2575-L2579).
