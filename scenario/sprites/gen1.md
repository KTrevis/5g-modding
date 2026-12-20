# Sprites de terrain de Rouge et Bleu

Les [918 placements](gen1.csv) utilisent **66 graphismes** sur 208 des [223 cartes](../cartes/README.md). Les 15 autres cartes ne déclarent aucun `object_event`. Le relevé inclut les salles de liaison, les variantes masquées et les deux acteurs de [la copie inutilisée du souterrain](../cartes/UndergroundPathRoute7Copy.md). Il mesure les déclarations, sans présumer que toutes apparaissent dans une partie.

| Apparence de terrain | Graphismes | Placements |
| --- | ---: | ---: |
| Humaine, y compris les deux adversaires de liaison et le vieil homme allongé | 54 | 719 |
| Pokémon (`MONSTER`, `BIRD`, `FAIRY`, `SEEL`, `SNORLAX`) | 5 | 36 |
| Objet ou élément du décor | 7 | 163 |
| **Total** | **66** | **918** |

Ce classement suit l’apparence. Les poupées ont des graphismes de Pokémon et plusieurs Pokémon ressemblent à des Poké Balls.

## Lire le relevé

- La paire `map` + `object_id` localise une entrée. L’ordinal 1G commence à 1. `actor` est sa constante exportée, unique dans cette révision. Pour identifier un rôle dans une autre génération, utiliser le personnage et le lieu. Les identifiants locaux changent.
- `sprite` et `sprite_id` donnent la constante 1G et sa valeur décimale. `graphic` donne le pointeur graphique. Pour la [correspondance HGSS](hgss.md), vérifier les exceptions liées au rôle avant de reprendre une correspondance générique.
- `x` et `y` sont les coordonnées locales avant compilation. `movement` et `facing` indiquent le comportement initial ou l’axe de déplacement. Les 820 entrées `STAY` peuvent bouger par script. Les 98 autres déclarent `WALK`.
- `toggle_initial` reprend la [table de visibilité][toggle]. Elle contient 194 états `ON` et 32 états `OFF` associés aux placements. Les 692 cellules vides indiquent une absence dans la table. Le symbole `SILPHCO7F_UNUSED` ne correspond à aucun placement et reste exclu.
- `text`, `argument1` et `argument2` reprennent les paramètres de la [macro][macro]. Le premier argument optionnel peut désigner un objet, une classe `OPP_*` ou une espèce. Le second peut désigner une équipe ou un niveau. Le script peut aussi lancer un combat sans ces arguments. Voir les [portraits de combat](combats.md).
- `source_line` renvoie à la ligne du fichier `data/maps/objects/<map>.asm` dans la [révision de référence][objects]. Les fiches des cartes suivent le même nom, par exemple [OaksLab](../cartes/OaksLab.md).

## Inventaire par apparence

Les [constantes][ids] réservent zéro à `SPRITE_NONE`. Sur les 72 indices suivants, six sont des alias inutilisés. La [table des graphismes][gfx] réutilise les pointeurs de `SCIENTIST`, `GUARD`, `GAMEBOY_KID`, `OLD_AMBER` et deux fois celui de `GAMBLER_ASLEEP`. Les 66 autres indices ont chacun au moins un placement. À partir de l’ID 61, la table décrit une image fixe. Un rocher peut toutefois changer de case.

| ID | Sprite | Placements | Cartes | Rôles et usages à distinguer |
| ---: | --- | ---: | ---: | --- |
| 1 | `SPRITE_RED` | 2 | 2 | Adversaire de liaison dans Colosseum et TradeCenter. Le joueur se charge séparément. |
| 2 | `SPRITE_BLUE` | 8 | 7 | Rival. Deux placements sur la Route 22, un dans chacune des six autres cartes. |
| 3 | `SPRITE_OAK` | 5 | 4 | Professeur Chen. Deux positions dans le laboratoire, plus Bourg Palette, la salle du Maître et le Panthéon. |
| 4 | `SPRITE_YOUNGSTER` | 51 | 27 | Garçons, scouts et médiums. |
| 5 | `SPRITE_MONSTER` | 15 | 12 | Léo transformé, Mewtwo, diverses espèces et une poupée chez la Copieuse. |
| 6 | `SPRITE_COOLTRAINER_F` | 55 | 29 | Dresseuses de plusieurs classes et habitantes. |
| 7 | `SPRITE_COOLTRAINER_M` | 44 | 26 | Comprend le recruteur Rocket de la Route 24. |
| 8 | `SPRITE_LITTLE_GIRL` | 11 | 11 | Fillettes. |
| 9 | `SPRITE_BIRD` | 10 | 9 | Oiseaux, dont les trois légendaires, et poupée chez la Copieuse. |
| 10 | `SPRITE_MIDDLE_AGED_MAN` | 12 | 12 | Auguste à Cramois’Île et divers habitants. |
| 11 | `SPRITE_GAMBLER` | 20 | 14 | Grand-père de Léo, vieil homme de Jadielle debout et joueurs. |
| 12 | `SPRITE_SUPER_NERD` | 50 | 32 | Pierre à Argenta, deux positions de Léo humain scénariste de Game Freak et de nombreux dresseurs. |
| 13 | `SPRITE_GIRL` | 17 | 16 | Morgane à Safrania, jeune fille au laboratoire et autres habitantes. |
| 14 | `SPRITE_HIKER` | 26 | 11 | Maître du Dojo et ses quatre élèves, montagnards. |
| 15 | `SPRITE_BEAUTY` | 16 | 11 | Dresseuses et habitantes. |
| 16 | `SPRITE_GENTLEMAN` | 24 | 18 | Responsable de la Pension, président du Fan Club et autres hommes. |
| 17 | `SPRITE_DAISY` | 2 | 1 | Sœur du rival assise et en mouvement dans la même maison. |
| 18 | `SPRITE_BIKER` | 23 | 5 | Motards et loubards. |
| 19 | `SPRITE_SAILOR` | 16 | 9 | Marins. |
| 20 | `SPRITE_COOK` | 8 | 2 | Sept cuisiniers de l’Océane et un à Céladopole. |
| 21 | `SPRITE_BIKE_SHOP_CLERK` | 2 | 2 | Vendeur de cycles et programmeur de Game Freak. |
| 22 | `SPRITE_MR_FUJI` | 2 | 2 | M. Fuji chez lui et dans la Tour Pokémon. |
| 23 | `SPRITE_GIOVANNI` | 3 | 3 | Même personnage dans le repaire, à la Sylphe et à l’arène de Jadielle. |
| 24 | `SPRITE_ROCKET` | 51 | 21 | Membres en uniforme, dont des gardes sans combat. |
| 25 | `SPRITE_CHANNELER` | 19 | 7 | Exorcistes. |
| 26 | `SPRITE_WAITER` | 2 | 2 | Personnel des deux premiers étages de l’Océane. |
| 27 | `SPRITE_SILPH_WORKER_F` | 9 | 8 | Erika, employées et autres femmes. Inclut SILPHCO7F_SILPH_WORKER_M4. |
| 28 | `SPRITE_MIDDLE_AGED_WOMAN` | 6 | 6 | Mère de la Copieuse et autres habitantes. |
| 29 | `SPRITE_BRUNETTE_GIRL` | 9 | 9 | Ondine à Azuria, Copieuse et autres habitantes. |
| 30 | `SPRITE_LANCE` | 1 | 1 | Peter. |
| 32 | `SPRITE_SCIENTIST` | 33 | 27 | Assistants de Chen, scientifiques de laboratoires et adversaires. |
| 33 | `SPRITE_ROCKER` | 13 | 7 | Major Bob, jongleurs et dompteurs. |
| 34 | `SPRITE_SWIMMER` | 25 | 5 | Nageurs, autres dresseurs aquatiques et deux contrôleurs de badges de la Route 23. |
| 35 | `SPRITE_SAFARI_ZONE_WORKER` | 6 | 3 | Personnel du Parc Safari. |
| 36 | `SPRITE_GYM_GUIDE` | 10 | 10 | Guides d’arène, casino, restaurant et Ligue. |
| 37 | `SPRITE_GRAMPS` | 8 | 6 | Chef de Céladopole et autres hommes âgés. |
| 38 | `SPRITE_CLERK` | 18 | 15 | Vendeurs, guichetiers du casino et graphiste de Game Freak. |
| 39 | `SPRITE_FISHING_GURU` | 10 | 10 | Donneurs de cannes, M. Psy et plusieurs autres personnages. |
| 40 | `SPRITE_GRANNY` | 3 | 3 | Femmes âgées. |
| 41 | `SPRITE_NURSE` | 13 | 13 | Soins en Centre, à la Ligue et à la Sylphe. |
| 42 | `SPRITE_LINK_RECEPTIONIST` | 16 | 16 | Clubs de liaison, accueil du grand magasin, Fan Club, Tour Pokémon et Sylphe. |
| 43 | `SPRITE_SILPH_PRESIDENT` | 2 | 2 | Président de la Sylphe et spécialiste des surnoms. |
| 44 | `SPRITE_SILPH_WORKER_M` | 13 | 9 | Employés de la Sylphe et concepteur du jeu chez Game Freak. |
| 45 | `SPRITE_WARDEN` | 1 | 1 | Gardien du Parc Safari chez lui. |
| 46 | `SPRITE_CAPTAIN` | 1 | 1 | Capitaine de l’Océane. |
| 47 | `SPRITE_FISHER` | 18 | 11 | Pêcheurs, Erik à Parmanie et admirateur de Pikachu. |
| 48 | `SPRITE_KOGA` | 1 | 1 | Koga. |
| 49 | `SPRITE_GUARD` | 17 | 12 | Contrôleurs de badges à terre, gardes des postes et policiers à Azuria. |
| 51 | `SPRITE_MOM` | 1 | 1 | Mère du joueur. |
| 52 | `SPRITE_BALDING_GUY` | 4 | 4 | Hommes dégarnis. |
| 53 | `SPRITE_LITTLE_BOY` | 4 | 4 | Jeunes garçons. |
| 55 | `SPRITE_GAMEBOY_KID` | 4 | 2 | Enfants avec console. |
| 56 | `SPRITE_FAIRY` | 7 | 7 | Six Pokémon dont Pikachu et une poupée chez la Copieuse. |
| 57 | `SPRITE_AGATHA` | 1 | 1 | Agatha. |
| 58 | `SPRITE_BRUNO` | 1 | 1 | Aldo. |
| 59 | `SPRITE_LORELEI` | 1 | 1 | Olga. |
| 60 | `SPRITE_SEEL` | 2 | 2 | Otaria au Fan Club et Lokhlass à Parmanie. Utilisé aussi pour Surf. |
| 61 | `SPRITE_POKE_BALL` | 119 | 48 | Objets, dons, sélection initiale et Pokémon ressemblant à des objets. |
| 62 | `SPRITE_FOSSIL` | 3 | 2 | Deux fossiles au Mont Sélénite et un à Parmanie. |
| 63 | `SPRITE_BOULDER` | 25 | 9 | Rochers des Îles Écume, de la Route Victoire et de la maison du gardien. |
| 64 | `SPRITE_PAPER` | 2 | 2 | Lettre et papier chez les propriétaires de Roucool. |
| 65 | `SPRITE_POKEDEX` | 8 | 6 | Deux Pokédex, Carte de la sœur du rival, magazine chez M. Fuji et quatre journaux du Manoir. |
| 66 | `SPRITE_CLIPBOARD` | 5 | 3 | Rapports de la Sylphe, pancarte et document du Centre du Mont Sélénite. |
| 67 | `SPRITE_SNORLAX` | 2 | 2 | Ronflex sur les Routes 12 et 16. |
| 69 | `SPRITE_OLD_AMBER` | 1 | 1 | Vieil Ambre du musée. |
| 72 | `SPRITE_GAMBLER_ASLEEP` | 1 | 1 | Vieil homme allongé à Jadielle. |

## Correspondances qui demandent le contexte

- [Léo](../cartes/BillsHouse.md) a trois placements. `BILLSHOUSE_BILL_POKEMON` utilise `MONSTER`. `BILLSHOUSE_BILL1` et `BILLSHOUSE_BILL2` utilisent `SUPER_NERD`, comme [Pierre](../cartes/PewterGym.md). Deux formes et deux positions humaines correspondent au même personnage.
- [Ondine](../cartes/CeruleanGym.md) et [la Copieuse](../cartes/CopycatsHouse2F.md) utilisent `BRUNETTE_GIRL`. Chez la Copieuse, distinguer Doduo des trois poupées. Les seuls symboles `BIRD`, `MONSTER` et `FAIRY` ne suffisent pas à identifier une espèce.
- Sur la [Route 24](../cartes/Route24.md), `ROUTE24_COOLTRAINER_M1` utilise `COOLTRAINER_M` et affronte le joueur en tant que `OPP_ROCKET` avec l’équipe 6. Il s’ajoute aux 51 placements du graphisme `ROCKET`.
- Les 119 apparences `POKE_BALL` incluent 104 objets, trois choix au laboratoire, deux dons au Dojo, Évoli à Céladopole, Voltorbe à Parmanie et huit rencontres à la [Centrale](../cartes/PowerPlant.md). L’apparence initiale y masque six Voltorbe et deux Électrode.
- [Jadielle](../cartes/ViridianCity.md) distingue `VIRIDIANCITY_OLD_MAN_SLEEPY` et `VIRIDIANCITY_OLD_MAN`. Le vieil homme passe de `GAMBLER_ASLEEP` à `GAMBLER`. Son dos dans le tutoriel de capture relève du [moteur de combat][back].

## Graphismes hors placements

- Le mod conserve les sprites natifs 5G du joueur. Les références du joueur 1G ci-dessous sont documentaires.
- [Déplacements du joueur][player] — marche avec `RedSprite`, vélo avec `RedBikeSprite`, Surf avec `SeelSprite`. La [liste graphique][list] contient ainsi 67 pointeurs distincts. Seul le vélo s’ajoute aux 66 graphismes du tableau. Les deux placements `SPRITE_RED` concernent des adversaires de liaison.
- [Vol][fly] — l’animation réutilise `BirdSprite`, également présent dans la [carte régionale][town]. Aucune entrée supplémentaire de PNJ.
- [Prologue][intro] — les portraits et les deux images de réduction du joueur précèdent sa représentation de terrain. Le [Panthéon][hall] réutilise des vues du joueur. Ces images, les portraits des dresseurs, les Pokémon en combat, les effets et les éléments du décor restent hors du compte des 918 placements.

[toggle]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/maps/toggleable_objects.asm
[macro]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/macros/scripts/maps.asm#L16-L39
[objects]: https://github.com/pret/pokered/tree/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/maps/objects
[ids]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/constants/sprite_constants.asm
[gfx]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/sprites/sprites.asm
[back]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/battle/core.asm#L6205-L6210
[player]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/home/overworld.asm#L1972-L1985
[list]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/gfx/sprites.asm
[fly]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/overworld/player_animations.asm
[town]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/items/town_map.asm
[intro]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/movie/oak_speech/oak_speech.asm
[hall]: https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/engine/movie/hall_of_fame.asm
