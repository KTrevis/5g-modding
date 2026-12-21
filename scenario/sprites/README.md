# Inventaire des sprites de Kanto

[Progression](../progression.md) · [Terrain 1G](gen1.md) · [Équivalents HGSS](hgss.md) · [Catalogue Noir](bw.md) · [Portraits de combat](combats.md)

**HGSS donne un identifiant de terrain et une classe de combat pour les huit champions de Kanto.** Les personnages peuvent avoir changé de tenue, d’âge ou de fonction. Koga appartient au Conseil des Quatre dans HGSS. Blue y dirige une arène. Ni Olga ni Agatha n’ont de modèle individuel identifié dans les tables consultées.

## Conseil des Quatre

- [Ultimate Gen 4 Overworlds Pack](Ultimate%20Gen%204%20Overworlds%20Pack.zip) fourni par l’utilisateur. **Crédit obligatoire à PurpleZaffre. Redistribution interdite** selon la notice incluse. Conserver cette archive et les fichiers dérivés en local.
- Dans `Zaffre's Overworlds/`, les fichiers `NPC_Z35_Elite_Four_Lorelei.png` et `NPC_Z36_Elite_Four_Agatha.png` alimentent les codes 113 et 114. Kenon lit directement ces planches de 256 × 256 pixels.
- Les [quatre références VS](conseil-vs/) proviennent du dossier Kanto de l’archive Battle Transitions fournie par l’utilisateur. Cette archive ne précise ni auteur ni licence. Voir les [affectations](../conseil.md).
- Les GIF de **Skidmarc25** fournis par l’utilisateur pour [Olga](conseil-vs/lorelei_generation_4_style_sprite_by_skidmarc25_dmp00lh.gif) et [Agatha](conseil-vs/agatha_generation_4_style_sprite_by_skidmarc25_dmozzmd.gif) fournissent les bustes VS et les poses en pied. Conditions de redistribution non précisées. La dernière image de chaque GIF est utilisée, à l’échelle 1 pour Agatha et après suppression du doublement des pixels pour Olga. Les cellules de combat mesurent 80 × 80 et les bustes 96 × 64.
- Les bustes d’Aldo et Peter viennent directement de la planche HGSS 27185 fournie par l’utilisateur, extraite par MufasaKong. Leurs cellules de 96 × 64 pixels commencent en (195,264) et (389,264). Le jeu les affiche sans agrandissement. Les portraits en pied restent indépendants.

## Ressources HGSS disponibles dans le dépôt

La [bibliothèque fournie](hgss/README.md) contient [80 planches de terrain](hgss/terrain/index.html) et [193 portraits et poses de combat](hgss/combat/index.csv). Les identifiants de son catalogue sont indépendants des correspondances par placement de `hgss.csv`.

## Direction artistique

**Le joueur conserve ses sprites natifs 5G.** Cette règle couvre la marche, la course, le vélo, le Surf et les vues de combat. Le joueur est exclu des recherches de sprites et des remplacements. Les deux lignes `SPRITE_RED` de la 1G concernent les adversaires de liaison du Colisée et du Centre Troc.

- Pour les PNJ, choisir une représentation 4G ou 5G cohérente avec les personnages de Noir. Rouge Feu et Vert Feuille servent uniquement au placement. Exclure leurs sprites, y compris les versions simplement agrandies.
- Si le personnage ou la pose manque, chercher une création de fan au style DS. Relever le lien d’origine, l’auteur, les conditions de réutilisation et le crédit demandé.
- Comparer à l’échelle native la hauteur du personnage, les proportions, les contours, les ombres et la palette. Pour un personnage mobile, vérifier les quatre directions et la marche. Évaluer le portrait de combat séparément.
- Les correspondances de cet inventaire décrivent une identité ou un rôle. La validation graphique exige une comparaison en jeu.

## Comparaison visuelle avant import

Prendre comme repères les PNJ natifs de Noir en situation. Le laboratoire, zone 433, permet de comparer la silhouette de Chen aux scientifiques (73) et à l’éleveuse (35). Pour un personnage âgé, comparer aussi les codes 69 et 187 dans le [catalogue](bw.csv). Conserver le même zoom et une profondeur similaire sur la carte.

1. À taille de jeu, vérifier la tête large, le corps court, les pieds bien visibles et le visage lisible malgré la vue légèrement plongeante. Écarter les vues verticales qui masquent le visage et les silhouettes allongées.
2. À zoom entier sans lissage, comparer la densité des pixels, le contour sombre et les aplats d’ombre. Une taille de fichier similaire ne garantit pas des proportions cohérentes.
3. Vérifier ensuite les [poses et la palette de terrain](compat-terrain.md) et, séparément, les [ressources de combat](compat-combat.md). Comparer la marche et les changements de direction en jeu avant validation.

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

## Créations de fans

**Les quatre portraits de face ont été choisis. Sur le terrain, 15 des 16 apparitions sans équivalent HGSS ont désormais au moins une piste visuelle.** Ces résultats complètent les colonnes HGSS. Le relevé recense les publications et les crédits. Aucun fichier graphique n’a été intégré. Le rendu et les animations dans Noir restent à contrôler.

| Rôle | Terrain envisagé | Portrait de face retenu |
| --- | --- | --- |
| [Olga](fans-conseil.md) | PurpleZaffre, tenue classique et lunettes. | Skidmarc25 |
| [Agatha](fans-conseil.md) | PurpleZaffre, variante Let’s Go. | Skidmarc25 |
| [Cuisiniers](fans-terrain.md) | 8 apparitions. Trois variantes, dont une à toque blanche. | Hors périmètre |
| [Dompteurs](fans-terrain.md) | 5 apparitions. Habit de cirque rouge et cheveux verts. | [Habit de cirque · Kyledove](fans-combat.md) |
| [Vieil homme de Jadielle](fans-terrain.md) | 1 apparition. Pose allongée introuvable dans les sources vérifiées. | Démonstration de capture à traiter séparément |
| Joueur de jeux d’argent | Kimono gris sur [Pokéngine](fans-terrain.md). | [Parieur assis · duncapham](fans-combat.md) |

Le [comparatif des huit planches](fans-terrain.md) distingue les variantes, les hauteurs visibles et les palettes. La seule apparition encore sans piste est le vieil homme allongé de Jadielle. Ces relevés concernent les lacunes HGSS. Ils ne valident pas les 91 analogies ni le rendu dans le moteur.

Pour un même personnage, comparer le costume et les couleurs entre le terrain et le portrait. Les mentions FRLG et Let’s Go peuvent désigner le dessin du personnage. Vérifier séparément le style des pixels et la résolution de la planche. Toute reprise graphique 3G reste exclue.
