# Contenu de Noir dans les mods

Le contrôle compare les fichiers montés par Eidos à la copie locale de Noir, y compris les sorties ignorées par Git. Il couvre 24 manifestes, 2 604 membres numérotés, un fichier de secteurs, 709 lignes dans 12 fichiers de messages et les tables des mods. Les 705 fichiers de la sortie locale HeartGold pour Kanto sont identiques aux copies du mod. L’examen des 262 fichiers Lua hors tests distingue les ressources remplacées des changements de sauvegarde ou de présentation.

Depuis la racine du dépôt, exécuter `./game-assets prepare`, puis `python3 -m unittest maps.tests.test_black_content`. Le [contrôle](../tests/test_black_content.py) signale les nouveaux conflits. Les trois tables étendues doivent conserver toutes les lignes natives, octet par octet. Seul le compteur de lignes des sprites change dans la partie initiale. Les contrôles Lua repèrent les appels directs connus. Ils ne prouvent pas le comportement de code construit dynamiquement.

## Correction des combats de Kanto

Les 63 lignes qui masquaient des répliques de la banque 189 sont dans [24 profils](../../mods/kanto/trainer_rows.lua). Les anciennes substitutions des fiches et équipes 13, 21, 25, 91, 131 et 228 à 231 ont été retirées. Ces neuf dresseurs de Noir retrouvent leur équipe et leurs paramètres.

[Game.CopyTrainer](../../eidos/docs/game-tables.md#trainer_classestxt) ajoute à la demande une fiche et une équipe après les 616 du jeu, le nom dans la banque 190, puis les répliques après les 1 762 lignes de la banque 189. Le moteur ajoute aussi les couples dresseur-déclencheur et leurs positions. Les quatre déclencheurs sont 17, 19, 20 en combat et 1 à la défaite. La classe d’introduction de Blue reste 37 et sa classe affichée reste 117. Le calcul de personnalité utilise l’ancien numéro, même pour les profils 13 et 131 construits à partir des fiches 24 et 25.

Le [test moteur](../../eidos/sdk/lua/test_domains.c), avec `EIDOS_TEST_BLACK` pointant sur `extract/black/raw`, vérifie les 616 noms et les 1 762 répliques d’origine après deux copies et une création de dresseur. Le [test de profils](../../eidos/tests/kanto_pilot.py) compare les fiches, les emplacements d’équipe, les déclencheurs et les textes au relevé antérieur à la migration. Pour le lancer sans jouer de combat, utiliser la commande suivante.

```sh
PYTHONPATH=eidos/tests python3 -c 'from kanto_pilot import ROOT, check_trainer_text; check_trainer_text(ROOT / "extract/black/raw")'
```

## Remplacements retirés

| Ressource | Collision précédente | Correction vérifiée |
| --- | --- | --- |
| `a/0/4/8/0` | 23 codes sur 799 changeaient de dessin ou de rôle. Giovanni prenait le code 185, une empreinte invisible utilisée 75 fois dans 26 fichiers d’Unys. | [23 codes ajoutés](../../assets/sprites/kanto.csv) de 12544 à 12566. Les graphismes 764 à 786 et les attributs des personnages restent identiques. Les plans et les scripts utilisent les nouveaux codes. |
| `a/0/1/3` et `a/0/1/4` | 12 secteurs et leurs textures saisonnières, indices 94–97, 130–133, 138–141. Aucune des 427 zones natives ne les sélectionnait dans les données examinées. | [Kenon](../../kenon/core/src/bin/kenon-map/packs.rs) ajoute après les 282 secteurs quatre secteurs sans saisons, 282 à 285. Eidos et Kenon lisent la longueur réelle de la table. |
| `a/1/7/6` et `a/2/2/9` | Trois jeux de textures et trois ensembles de bâtiments, indices 23, 32, 34. Aucun usage direct trouvé dans les zones natives. | Les mêmes données occupent les indices 72 à 74, suivant la règle secteur moins 210. Le hall de la Ligue utilise le secteur 285 et les membres 75. |
| `a/0/1/6` | 145 fiches d’espèces ajoutaient des bits de compatibilité sans retirer de capacité. | [extra_tm.txt](../../mods/kanto/extra_tm.txt) contient uniquement les 27 bits des CT96 à CT122, lus lors du contrôle de compatibilité. Il couvre aussi les espèces 152 à 386 pour les quatre CT d’arène, que [gym_tms.py](../../mods/kanto/tools/gym_tms.py) compare à Rouge Feu. |
| `a/0/1/9` | 21 fiches ajoutaient 22 évolutions dans des emplacements vides. | [trade_items.txt](../../mods/kanto/trade_items.txt) déclare le Câble Link 675. Le moteur lit directement les cibles d’échange natives, dont les deux de Coquiperl. [Le script](../../mods/kanto/link_cable.lua) consomme l’objet tenu après l’évolution. |

Les codes qui avaient un dessin sont 106, 107, 113, 114, 123, 129, 151, 205, 207 et 209. Ils incluent Boréas, Fulguris, Meloetta, Chlorobule et Shaymin. Les autres sont 109, 112, 118, 119, 135, 142, 145, 146, 185, 194, 196, 202 et 203. Seul 185 apparaît dans les placements statiques de Noir. Les fichiers concernés de `a/1/2/5` sont 7, 18, 97, 245–247, 289–295, 297, 304 et 306–316. Les scripts dynamiques peuvent avoir d’autres usages de ces codes.

Les 145 fiches couvrent les espèces 1 à 151 sauf 10, 11, 13, 14, 129 et 132. Le Câble Link concerne 61, 64, 67, 75, 79, 93, 95, 112, 117, 123, 125, 126, 137, 233, 349, 356, 366, 525, 533, 588 et 616.

## Vérifications dans Eidos

- Les 390 équipes enregistrées contiennent les mêmes 947 Pokémon que l’instantané, avec leurs niveaux, talents, attaques et objets. Les 1 399 placements Lua gardent leur apparence après conversion des codes.
- La comparaison porte sur les 27 CT ajoutées pour les 151 premières espèces, soit 4 077 couples. Le résultat attendu combine les anciennes compatibilités de Kanto et celles relevées dans Noir seul. Dix compatibilités supplémentaires viennent déjà de Noir. Aucune différence finale.
- Les secteurs 282 à 284 ont été chargés au laboratoire, à Azuria et à Bourg Palette. Le contrôle des 395 zones compilées compare aussi les identifiants des PNJ aux [placements](../../assets/sprites/maps-bw.csv).
- Les deux introductions de Blue ont été lancées sans jouer les combats. Pour enregistrer les dialogues de sortie, les copies de test ont renvoyé une victoire simulée. Les vidéos sont muettes et à vitesse normale.

## Sauvegarde et comportement

Le manifeste de Kanto déclare `"campaign": "kanto"`. Au premier lancement, Eidos crée `saves/campaign-kanto/` à partir des emplacements du profil et de leurs données de mods. Chaque progression évolue ensuite séparément. Désactiver Kanto retrouve les fichiers du profil. Les changements effectués avant cette séparation ne peuvent pas être annulés automatiquement.

| Cas | Protection ou effet volontaire |
| --- | --- |
| Déblocages et Panthéon | Les chaussures (0x963), le menu Équipe (0x961), la communication (0x73), le Pokédex (0x961 et 0x962), le mode national, le Panthéon et la fin du jeu restent dans la copie de campagne. |
| Anciennes cannes | [La migration](../../mods/kanto/rod_migration.lua) rétablit les cadeaux 665 et 666 si nécessaire. Elle conserve tous les exemplaires des objets 445 et 446. |
| Carte, Vol et Pokédex | Kanto publie son seul catalogue régional et choisit la zone de départ 431. Les destinations et le Vol personnalisé sont propres à Kanto. Pour une campagne mixte, publier également Unys. Les badges passent par une banque régionale distincte. |
| Autres changements voulus | Kanto active le rappel de capacités et la proposition de Répousse. La Méga Canne 447 a des poids de pêche dans 33 zones ajoutées. Les raccourcis 26, 27 et 200 ne prennent aucune touche enregistrée de Noir. NavDex adapte les rencontres pendant la chasse. Masuda Ditto ajoute des essais pour les œufs concernés. Cinematics et Quality of Life changent la caméra ou les réglages. Le débogueur peut suspendre les rencontres sur demande. Aucun fichier natif remplacé par ces fonctions. |
| Better Shinies, voulu | Le module WASM change en mémoire 350 palettes chromatiques de combat dans `a/0/0/4`, membre `20 × espèce + 19`. Les 350 diffèrent des palettes locales. Le [test WASM](../../eidos/tests/test_mod_wasm.c) charge le vrai mod puis le décharge. Il vérifie la suppression des 350 modifications en mémoire et compare toute l’archive à l’original. Lancer ce test avec `EIDOS_TEST_BLACK=$PWD/extract/black/raw` et `EIDOS_TEST_SHINIES=$PWD/mods/quality-of-life` depuis la racine. Les 350 recolorations de suiveurs visent les nouveaux codes de Followers. |

## Copies et ajouts sans perte

| Données | Comparaison avec Noir |
| --- | --- |
| Zones | `a/0/1/2/0` passe de 20 496 à 46 464 octets. Les 427 en-têtes natifs restent identiques octet par octet. Aucun autre membre natif complet recopié à l’identique. |
| Cartes et PNJ | 639 blocs à partir de 649, 395 matrices à partir de 255, 395 fichiers d’événements à partir de 428, 790 scripts et initialisations à partir de 899, 121 tables de rencontres à partir de 112. Aucun script natif remplacé. Les restrictions de capture, d’expérience et de gains de Kanto restent limitées aux scènes concernées. Les capacités de terrain sont filtrées par région. Followers ajoute 1 271 codes entre `0x3801` et `0x3E89`. |
| Textes | Dans chacune des banques 53, 54, 279 et 280, Noir a 627 lignes. Kanto en ajoute 47 entre 627 et 675 et NavDex ajoute 676. Dans 89, 176, 185 et 191, les couples « nombre de lignes natives / premier ajout » sont respectivement 117/117, 21/105, 107/428 et 105/105. Bank 44 (the new game's intro) keeps its 33 lines and Kanto adds Professor Oak's from 33 on. |
| Objets et dresseurs | 48 nouveaux objets, 8 membres d’icônes à partir de 1 005. Les références aux images d’objets de Noir les réutilisent sans les changer. Classes 105–121, 136 membres de portraits à partir de 760, dos 49 et 55 après les 48 natifs, 32 membres VS à partir de 44. L’emblème de la Team Rocket (74 à 77) est posé sur une copie en mémoire de `a/1/1/5` : l’archive et le bouclier de la Team Plasma ne changent pas. |
| Son | Dans `wb_sound_data.sdat`, les 81 séquences commencent à 2 076, dont 17 réservées à volume nul. Les 24 banques et 24 archives d’échantillons commencent à 1 986 dans leurs tables respectives. Sur 467 fichiers sonores présents, dont 440 sous `hgss`, les 129 déclarations utilisent 113 fichiers distincts. Les nombres dans les noms importés ne désignent pas les entrées de destination. Eidos peut agrandir les tampons des lecteurs. Aucun son de Noir remplacé. |
