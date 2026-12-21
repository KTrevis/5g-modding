# Sprites de terrain de Noir

[Inventaire général](README.md) · [799 codes de terrain](bw.csv) · [Affectations du mod](cartes-bw.csv) · [Équivalents HGSS](hgss.md)

**Les 151 espèces de Kanto ont une représentation de terrain dans Noir.** Le cas des personnages est différent. Les classes de dresseurs permettent de reconnaître de nombreux métiers, mais plusieurs personnages partagent un même sprite 1G. Une classe de combat ne suffit pas pour identifier un personnage sur la carte.

## Couverture vérifiée

- Extraction locale de Pokémon Noir anglais, code `IRBO`. Aucune extraction de Blanc n’a été contrôlée.
- Les 799 enregistrements se répartissent en 759 codes de sprites 2D, 10 codes de modèles 3D et 30 codes sans dessin direct. Plusieurs codes partagent un même fichier. Les 764 membres de l’archive des ressources sont référencés.
- Les codes 0 à 222 regroupent notamment les humains, les objets et certains Pokémon. Les codes 4096 à 4661 couvrent les 493 premières espèces et leurs variantes. Les codes 8192 à 8201 référencent six modèles 3D. Les 16 codes 162 à 177 sont des variables d’événement. Ne pas considérer les 30 entrées sans dessin comme libres.
- Les 428 fichiers d’événements de Noir déclarent 2 257 emplacements. Les 201 zones compilées de Kanto déclarent 156 emplacements répartis sur 44 zones. Ces comptes incluent les objets et les personnages conditionnels. Ils excluent les créations dynamiques de Lua.
- Les six modifications de la table de terrain sont Major Bob (145, membre 764), Pierre (146, membre 765), Ondine (194, membre 766), le vélo (196, membre 767), Blue (202, membre 768) et Chen (203, membre 769). Les six textures sont présentes dans le mod. Le [compilateur](../../kenon/core/src/bin/kenon-map/packs.rs) les construit à partir des planches de carte.

## Vérification des codes déjà employés

| Code | Placements Kanto | Lecture du sprite | Point à vérifier |
| ---: | ---: | --- | --- |
| 35 | 23 | Éleveuse en chapeau vert | Réutilisée dans le laboratoire et des arènes. |
| 48 | 28 | Backpacker ♂ au sac bleu | Le Montagnard de Noir est le 64. |
| 70 | 10 | Livreur | Centre Pokémon. |
| 73 | 7 | Scientifique ♂ en blouse | Vérifier le rôle du PNJ avant de réutiliser ce code. |
| 77 | 20 | Vendeur au tablier bleu | Deux comptoirs par Centre. |
| 78 | 10 | Infirmière de Centre | Distincte du code de dresseuse 51. |
| 79, 81, 82 | 10 chacun | Hôtesse et personnel des services réseau | Étages des Centres. |
| 147 | 14 | Mère du héros de Noir | Placée chez le joueur et réutilisée ailleurs. |
| 145 | 1 | Major Bob du mod | [Arène de Carmin](../../maps/plans/carmin-arene.json). |
| 194 | 1 | Ondine du mod | [Arène d’Azuria](../../maps/plans/azuria-arene.json). |
| 196 | 10 | Vélo du mod | Objet animé comme un acteur. |
| 200, 201 | 1 chacun | Cadres rouge et bleu | Sur le mobilier du [laboratoire](../../maps/plans/laboratoire-chen.json). |
| 202, 203 | 1 chacun | Blue et Chen du mod | Chen est également créé par le [script d’introduction](../../mods/kanto/intro.lua). |

## Correspondance des 66 sprites placés dans Rouge et Bleu

Lire le [placement 1G](gen1.csv) avant de choisir un équivalent. Par exemple, `SPRITE_HIKER` désigne aussi des karatékas. Les cas nommés de Pierre, Ondine, Lt. Surge, Erika, Sabrina et Blaine nécessitent une décision par personnage. Leur sprite source peut aussi désigner un figurant.

- **mod** indique une utilisation déjà constatée. Elle ne garantit pas la ressemblance.
- **classe** indique une profession ou un archétype recoupé avec les données de dresseur de Noir. **service** désigne un rôle ou objet du terrain.
- **espèce** identifie les Pokémon visibles, avec une réserve sur la posture et les accessoires.
- **analogie** indique une ressemblance partielle. **absent** indique qu’aucun équivalent suffisamment précis n’a été identifié parmi les sprites de terrain de Noir.
- Le classement porte sur la famille de sprites. Un candidat ne convient pas automatiquement à tous ses placements.

| Sprite 1G | Placements | Codes de terrain candidats | Motif | Portée |
| --- | ---: | --- | --- | --- |
| `SPRITE_RED` | 2 | 1 | analogie | Adversaire du Colisée et du Centre Troc. Le héros de Noir reste distinct de Red. |
| `SPRITE_BLUE` | 8 | 202 | mod | Rival du laboratoire. Le sprite chargé vient du mod. |
| `SPRITE_OAK` | 5 | 203 | mod | Professeur du laboratoire et guide de l’introduction. |
| `SPRITE_YOUNGSTER` | 51 | 11 | classe | Garçon en orange. Pour un enfant plus jeune, voir 153. |
| `SPRITE_MONSTER` | 15 | 4126, 4129, 4130, 4149, 4151, 4159, 4163, 4164, 4176, 4177, 4201, 4212, 4247 | espèce | Identifier le Pokémon avec la scène. Léo transformé et la peluche de la Copieuse demandent un choix distinct. |
| `SPRITE_COOLTRAINER_F` | 55 | 31, 15, 16 | classe | 31 pour Ace Trainer, 15 pour Lass, 16 pour une écolière. Vérifier les Jr. Trainers. |
| `SPRITE_COOLTRAINER_M` | 44 | 30, 12, 40 | classe | 30 pour Ace Trainer, 12 pour un écolier, 40 pour un nageur dans l’eau. Ne pas révéler le Rocket déguisé. |
| `SPRITE_LITTLE_GIRL` | 11 | 154, 9 | analogie | Enfant ou fillette aux couettes. |
| `SPRITE_BIRD` | 10 | 4112, 4114, 4117, 4118, 4181, 4241, 4242, 4243 | espèce | Distinguer les oiseaux par espèce et les jouets de la Copieuse. |
| `SPRITE_MIDDLE_AGED_MAN` | 12 | 24, 25 | analogie | Hommes adultes. Ni l’un ni l’autre n’identifie Blaine. |
| `SPRITE_GAMBLER` | 20 | 44, 25 | analogie | Costume ou homme ordinaire. Ne couvre pas la pose couchée. |
| `SPRITE_SUPER_NERD` | 50 | 12, 73 | analogie | Écolier ou scientifique. Exclure Pierre et Léo du choix par défaut. |
| `SPRITE_GIRL` | 17 | 15, 14 | analogie | Jeune fille. Traiter Sabrina séparément. |
| `SPRITE_HIKER` | 26 | 64, 46 | classe | 64 pour Hiker, 46 pour Black Belt. Le code 48 est Backpacker. |
| `SPRITE_BEAUTY` | 16 | 22, 17 | analogie | Jeune femme blonde ou en robe blanche. |
| `SPRITE_GENTLEMAN` | 24 | 44 | classe | Gentleman en costume et chapeau. |
| `SPRITE_DAISY` | 2 | 17 | analogie | Robe blanche. Ne confirme pas l’identité de Daisy. |
| `SPRITE_BIKER` | 23 | 62, 61 | classe | 62 pour le motard, 61 pour le voyou chauve. Pas de moto visible. |
| `SPRITE_SAILOR` | 16 | — | absent | Pas de marin confirmé. Le 57 est un joueur de baseball. |
| `SPRITE_COOK` | 8 | 66, 65 | analogie | Boulangère ou femme en tablier. Pas de cuisinier masculin confirmé. |
| `SPRITE_BIKE_SHOP_CLERK` | 2 | 77 | service | Vendeur en tablier. Le second placement est un employé de la Sylphe. |
| `SPRITE_MR_FUJI` | 2 | 28, 69 | analogie | Vieillard chauve ou grisonnant. Conserver une identité distincte. |
| `SPRITE_GIOVANNI` | 3 | — | absent | Aucune identité native confirmée. |
| `SPRITE_ROCKET` | 51 | — | absent | 98 et 99 sont des membres de la Team Plasma. |
| `SPRITE_CHANNELER` | 19 | 184 | analogie | Médium en violet, sans tenue rituelle. |
| `SPRITE_WAITER` | 2 | 42 | classe | Serveur. |
| `SPRITE_SILPH_WORKER_F` | 9 | 53 | classe | Employée de bureau. Exclure Erika. |
| `SPRITE_MIDDLE_AGED_WOMAN` | 6 | 26 | analogie | Femme adulte en mauve. |
| `SPRITE_BRUNETTE_GIRL` | 9 | 14, 15 | analogie | Fille aux cheveux bruns. Exclure Ondine. |
| `SPRITE_LANCE` | 1 | — | absent | Aucune identité native confirmée. |
| `SPRITE_SCIENTIST` | 33 | 73, 74 | classe | Scientifique en blouse selon le personnage. |
| `SPRITE_ROCKER` | 13 | 205, 56 | analogie | Guitare visible. Ne couvre ni Lt. Surge, ni le jongleur, ni le dompteur. |
| `SPRITE_SWIMMER` | 25 | 40, 41 | classe | Nageurs immergés. Vérifier la classe pour les Beauty et Jr. Trainer ♀. |
| `SPRITE_SAFARI_ZONE_WORKER` | 6 | 68, 36 | analogie | Uniforme vert ou Ranger. |
| `SPRITE_GYM_GUIDE` | 10 | 24, 52 | analogie | Adulte ou employé en costume. Pas de guide dédié confirmé. |
| `SPRITE_GRAMPS` | 8 | 28, 69 | analogie | Vieillard chauve ou grisonnant. |
| `SPRITE_CLERK` | 18 | 77 | service | Vendeur de la boutique intégrée au Centre. |
| `SPRITE_FISHING_GURU` | 10 | 63 | analogie | Pêcheur pour les donneurs de canne. Distinguer les autres emplois, dont Mr. Psychic. |
| `SPRITE_GRANNY` | 3 | 29, 45 | analogie | Femme âgée en mauve ou dame élégante. |
| `SPRITE_NURSE` | 13 | 78 | service | Accueil du Centre. Le 51 représente une dresseuse itinérante. |
| `SPRITE_LINK_RECEPTIONIST` | 16 | 79, 82 | service | Comptoirs des services réseau du Centre. |
| `SPRITE_SILPH_PRESIDENT` | 2 | 187, 44 | analogie | Homme âgé en cravate ou gentleman. Le Name Rater emploie la même apparence source. |
| `SPRITE_SILPH_WORKER_M` | 13 | 52 | classe | Employé de bureau. |
| `SPRITE_WARDEN` | 1 | 69 | analogie | Homme âgé en vert. Pas de tenue spécifique confirmée. |
| `SPRITE_CAPTAIN` | 1 | 71 | analogie | Uniforme à casquette. Le 71 est un pilote. |
| `SPRITE_FISHER` | 18 | 63 | classe | Pêcheur. |
| `SPRITE_KOGA` | 1 | — | absent | Le 182 est un ninja masqué de la 5G. |
| `SPRITE_GUARD` | 17 | 72, 68 | classe | Policier ou garde en uniforme vert. |
| `SPRITE_MOM` | 1 | 147 | mod | Mère déjà placée dans la zone 430. Apparence du personnage de Noir. |
| `SPRITE_BALDING_GUY` | 4 | 25, 28 | analogie | Adulte chauve ou artiste âgé. |
| `SPRITE_LITTLE_BOY` | 4 | 8, 153 | analogie | Petit garçon. |
| `SPRITE_GAMEBOY_KID` | 4 | 10, 12 | analogie | Garçon en bleu ou écolier. Console non confirmée. |
| `SPRITE_FAIRY` | 7 | 4121, 4132, 4136, 4137, 4210 | espèce | Choisir par espèce. La peluche de la Copieuse reste à vérifier. |
| `SPRITE_AGATHA` | 1 | — | absent | Aucune identité native confirmée. |
| `SPRITE_BRUNO` | 1 | — | absent | Le 46 est un karatéka générique. |
| `SPRITE_LORELEI` | 1 | — | absent | Aucune identité native confirmée. |
| `SPRITE_SEEL` | 2 | 4183, 4228 | espèce | Seel au Fan Club, Lapras à Parmanie. |
| `SPRITE_POKE_BALL` | 119 | 110, 210, 4197, 4198 | service | 110 ou 210 pour une Ball au sol. Garder le déguisement des rencontres. Distinguer le Voltorb exposé. |
| `SPRITE_FOSSIL` | 3 | — | absent | Le modèle 8198 est un os de dragon, pas une identification des fossiles. |
| `SPRITE_BOULDER` | 25 | 8195, 8197, 206 | analogie | Deux modèles 3D et un rocher 2D. Échelle, emprise et déplacement à vérifier. |
| `SPRITE_PAPER` | 2 | 200, 201 | analogie | Cadres rectangulaires avec texte. Une lettre isolée est différente. |
| `SPRITE_POKEDEX` | 8 | 200, 201 | mod | Les objets du plan du labo sont des cadres. Ni le Pokédex, ni la carte, ni le journal ne sont confirmés graphiquement. |
| `SPRITE_CLIPBOARD` | 5 | 200, 201 | analogie | Cadres pour affiches ou rapports. Pas de pince confirmée. |
| `SPRITE_SNORLAX` | 2 | 4240 | espèce | Espèce reconnue. Pas de pose couchée confirmée pour bloquer la route. |
| `SPRITE_OLD_AMBER` | 1 | — | absent | Aucun échantillon dédié confirmé. |
| `SPRITE_GAMBLER_ASLEEP` | 1 | — | absent | Aucun vieillard allongé confirmé. |

## Lecture et limites du catalogue

- Dans [bw.csv](bw.csv), la clé primaire `code_bw` est décimale. `index_table` est l’indice interne du fichier. `membre_bw` et `membre_mod` identifient les ressources natives et les ajouts du mod. Les dimensions, le nombre de textures et l’animation décrivent la version native. `objets_bw` et `objets_kanto` comptent les occurrences statiques.
- Éclater `sprite_1g` sur `|` pour joindre la colonne `sprite` de [gen1.csv](gen1.csv). Une case vide signale l’absence de proposition. Les cas sans candidat restent dans la table ci-dessus. `zones_kanto` énumère les zones distinctes.
- `origine_nom` distingue les libellés visuels de travail, les classes de dresseurs, les noms de modèles et le Pokédex. Les noms visuels proviennent d’une inspection des textures locales. Ils ne constituent pas une nomenclature officielle. Les identifiants, fichiers et compteurs ont été lus directement dans les archives. Aucun test de rendu en jeu n’a été effectué dans cet inventaire.
- Pour les codes 4096 à 4661, `national` suit l’ordre des espèces identifiées visuellement. `variante` est le rang dans le groupe à partir de 1. Il ne garantit ni sexe, ni indice de forme du moteur. Pour les espèces 1 à 151, le premier code vaut `4095 + n + (n > 3) + (n > 25)`, en comptant chaque condition vraie pour 1. Venusaur et Pikachu ont chacun une seconde variante. Le 111 offre en plus un Pikachu séparé. Snorlax est le 4240, Articuno le 4241, Zapdos le 4242, Moltres le 4243 et Mewtwo le 4247.
- Le contrôle porte sur les ressources de terrain. Les [portraits de combat](combats.md), les décors et les objets de l’inventaire suivent des tables distinctes.

## Reproduire les mesures sur les données locales

1. Lire le membre 0 de `a/0/4/8`. Après le compteur de quatre octets, parcourir les enregistrements de 28 octets. Vérifier les indices avec [FLDMMDL_ObjCodeToTableIndex](../../aletheia/src/game/arm9/fldmmdl_save.c). Pour les types 1 et 2, lire le membre de `a/0/4/9` à l’offset 16. Distinguer les textures BTX0 des modèles BMD0.
2. Lire les enregistrements de 36 octets à partir de `8 + 20 × nombre de décors` dans chaque membre de `a/1/2/5`. Compter le code à l’offset 2. Pour les dresseurs ordinaires, croiser l’événement avec `a/0/9/2` comme dans [bmap_npc.c](../../eidos/engine/world/bmap_npc.c). `classe_observee` contient les classes et leurs fréquences pour chaque code. Cette colonne ne reprend pas les affectations manuelles de ce fichier.
3. Lire les noms anglais des espèces et des classes dans les banques 70 et 191 de `a/0/0/2`. Contrôler les silhouettes et les variantes dans les textures natives. Comparer les tables avec [le mod](../../mods/kanto/a/0/4/8/0) et ses fichiers de zone. Le catalogue ne contient ni image, ni donnée binaire du jeu.
