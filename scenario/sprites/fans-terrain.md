# Créations de fans pour les PNJ de terrain

[Inventaire](README.md) · [Placements 1G](gen1.csv) · [Équivalents HGSS](hgss.csv) · [Codes de Noir](bw.csv)

## Comparaison des aperçus de terrain

Les huit aperçus WebP publics mesurent 96 × 128 px. Chacun contient douze poses distinctes en trois colonnes et quatre lignes de 32 px. L’ordre observé est face, dos, droite, gauche. Les hauteurs incluent la coiffure et les accessoires. La palette compte les triplets RVB ramenés à cinq bits par composante pour les pixels d’alpha ≥ 128 sur les douze poses.

| Fiche source | Hauteur visible | Couleurs | Critère visuel |
| --- | ---: | ---: | --- |
| [Cuisinier à toque](https://pokengine.org/trainers/01c1tq3y/Cook) | 27–29 px | 14 | Premier choix pour les cuisines. La toque distingue le rôle même de dos. |
| [Chef en veste](https://pokengine.org/trainers/014ftsxl/Chef) | 25–27 px | 19 | Cheveux bleus et veste blanche. Silhouette moins distinctive. |
| [Cuisinier en polo](https://pokengine.org/trainers/01e3wabv/Cook) | 24–26 px | 15 | Variante brune sans toque. |
| [Dompteur](https://pokengine.org/trainers/014esteg/Tamer) | 25–27 px | 18 | Cheveux verts et habit rouge assortis au portrait de Kyledove. |
| [Parieur](https://pokengine.org/trainers/01c2ui0z/Gambler) | 24–26 px | 21 | Barbe blanche et kimono gris assortis au portrait debout. |
| [Agatha grise](https://pokengine.org/trainers/014djy9w/Agatha) | 23–25 px | 17 | Canne et robe violette. Terrain crédité à PurpleZaffre. |
| [Agatha blonde](https://pokengine.org/trainers/019vz4hw/Agatha) | 23–25 px | 22 | Robe rose et canne. Plus proche du portrait classique. |
| [Olga](https://pokengine.org/trainers/01gzwxxd/Lorelei) | 24–27 px | 20 | Lunettes et cheveux roux. Terrain crédité à PurpleZaffre. |

Les [références du mod](compat-terrain.md) mesurent 25 px pour Chen et 27 à 29 px pour Blue. Les variantes à toque et en polo tiennent dans les 15 couleurs visibles de la palette. Aucune des huit planches ne correspond directement au format PNG attendu par Kenon. Aucun essai en jeu n’a été réalisé sur ces candidats.

Les fiches créditent Kyledove pour les portraits de face. Ce crédit ne permet pas de lui attribuer les planches de marche. La fiche du cuisinier en polo mentionne Figyberries pour le contrôle qualité. Les autres crédits de terrain restent à confirmer hors des deux mentions de PurpleZaffre. Consulter les [conditions de Pokéngine](https://pokengine.org/legal/public-use-policy) sur les crédits, l’usage non commercial, les modifications, la redistribution et les restrictions liées à l’IA. Aucun fichier graphique n’est ajouté au dépôt.

## Cuisiniers · 8 apparitions

- **Autre collection à examiner** — [Taiga’s Trainer Collection (X/Y) 1.0](https://www.eeveeexpo.com/resources/1125/), par **Taiga**. L’[annonce de l’artiste](https://www.eeveeexpo.com/threads/5926/) confirme des personnages de Kalos redessinés en sprites de terrain 4G. La [classe Chef de Kalos](https://bulbapedia.bulbagarden.net/wiki/Chef_%28Trainer_class%29) motive cette recherche. La fiche du lot ne nomme pas ce personnage. Son absence de la liste des exceptions ne prouve pas sa présence.
- **Substitut identifié** — [Taiga’s Trainer Collection (Other) 2.0](https://www.eeveeexpo.com/resources/1057/), par **Taiga**. La liste publique cite un gérant de café, `Café Master`. Le métier est proche. Vérifier la tenue, la présence d’un tablier, l’échelle DS et les quatre directions. La page ne confirme pas de toque, de dimensions ni de style 5G.
- **Autre piste** — [Gen 5 Characters in Gen 4 OW style 2.0](https://eeveeexpo.com/resources/370/), par **DiegoWT**. L’auteur annonce les personnages de terrain 5G redessinés en 4G, toutes directions. Cette piste recoupe la boulangère 66 déjà disponible dans Noir. Aucun cuisinier masculin supplémentaire n’est attesté.
- **Critère de marche** — Dans [la cuisine de l’Océane](../cartes/SSAnneKitchen.md), trois acteurs se déplacent verticalement et quatre restent sur place. Au [restaurant de Céladopole](../cartes/CeladonDiner.md), le cuisinier se déplace horizontalement. Une unique pose de face ne couvre donc pas les huit apparitions.

### Crédits et conditions

| Collection | Crédits indiqués sur la publication | Conditions à vérifier |
| --- | --- | --- |
| [Taiga, X/Y](https://www.eeveeexpo.com/resources/1125/) | Taiga, DiegoWT, Neo-Spriteman, Vanilla Sunshine, AtomicReactor. D’autres noms sont associés à des personnages précis dans la fiche. | La page indique les crédits. Elle ne précise pas les conditions de modification et de redistribution. Identifier la contribution exacte et confirmer les conditions avant intégration. |
| [Taiga, Other](https://www.eeveeexpo.com/resources/1057/) | Taiga, DiegoWT, Neo-Spriteman, Vanilla Sunshine, AtomicReactor, PizzaSun et Tebited. | La page ne détaille pas les conditions de modification et de redistribution ni la répartition des crédits par personnage. |
| [DiegoWT](https://eeveeexpo.com/resources/370/) | DiegoWT, y compris si seule une partie est utilisée. | L’auteur interdit la redistribution de la ressource. La publication ne précise pas le cas d’un mod qui inclut les fichiers graphiques. |

## Dompteurs · 5 apparitions

- **La variante de Pokéngine reste à vérifier en jeu.** Le [lot de SoulfulLex](https://www.eeveeexpo.com/resources/823/) distingue bien `Tamer` de `Dragon Tamer` et crédite Kalarie pour les deux. Son style Rouge Feu et Vert Feuille l’exclut. Le [Dragon Tamer Male de PokemonDG](https://www.deviantart.com/pokemondg/art/Dragon-Tamer-Male-616595249) représente une autre classe.
- Filtrer [les placements](gen1.csv) par `argument1 = OPP_TAMER`. Les cinq dresseurs restent sur place. Leurs orientations initiales sont haut et bas à Parmanie, bas et droite à Jadielle, bas sur la Route Victoire. Contrôler aussi les rotations vers le joueur.
- Le graphisme générique 1G change selon la carte. Les équivalents 5G des musiciens portent une guitare. Vérifier la tenue et l’accessoire du dompteur séparément du [portrait de combat](combats.md).

## Vieil homme allongé de Jadielle · 1 apparition

- **Aucune création de fan confirmée pour la pose couchée.** La [collection 4G de PurpleZaffre](https://eeveeexpo.com/resources/609/) inclut des ajouts personnels sans liste détaillée des poses. L’auteur demande le crédit PurpleZaffre et interdit la redistribution du lot. La publication ne permet pas de déduire la présence de cette pose.
- À [Jadielle](../cartes/ViridianCity.md), distinguer l’objet 5, allongé et immobile, de l’objet 7, debout et mobile. Le code HGSS 330 correspond à une piste pour le personnage debout. Il ne valide pas la pose couchée.
- Pour chaque candidat, comparer les cheveux, les vêtements et les proportions dans les deux états. Le dos du personnage pendant la démonstration de capture relève d’un contrôle distinct.
