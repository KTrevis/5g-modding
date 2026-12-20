# Projet Kenon de Kanto

[Inventaire des intérieurs de Rouge Feu](interieurs-rouge-feu.md)

Ouvre [mods/kanto](../mods/kanto) dans Kenon pour accéder à toutes les cartes du projet. Dans **Overworld map**, sélectionne **Kanto** puis clique sur un lieu. Le bouton **Unova** affiche la région d’origine. Le sélecteur de carte permet de passer entre les zones ajoutées dès que le projet en contient plusieurs.

## Jouer à Kanto

- Lance `./play` depuis la racine. Le lanceur compile Eidos si nécessaire. Définis `GAME` pour utiliser directement un autre exécutable compatible.
- Le lanceur utilise un profil séparé dans `profiles/play`. Choisis une nouvelle partie pour survoler Bourg Palette après l’écran de saison et commencer à droite du lit dans la chambre du joueur. **Continuer** conserve la position enregistrée.
- Dans l’interface à un écran, ouvre **Map** sur la barre du haut. Clique sur la région ou utilise les boutons L et R. Les flèches haut et bas déplacent la carte. La carte du sac permet aussi de changer de région. Vol conserve ses destinations d’origine.
- La carte régionale sert à consulter la région. Seules les zones déjà construites sont jouables. Depuis Bourg Palette, marche vers les hautes herbes de la Route 1. Chen te raccompagne au labo. Choisis ton premier Pokémon dans la mallette et affronte Blue. Récupère ensuite le colis au comptoir de la boutique du Centre Pokémon de Jadielle. Au retour, place-toi face à Chen et appuie sur A pour recevoir le Pokédex.

## De Safrania et Lavanville à Parmanie

**Anciennes sauvegardes** — Avant la mise à jour, sauvegarde dans un bâtiment si tu es à Azuria, à Lavanville, sur la Route 4 Est ou sur les Routes 5, 8, 9, 10, 24 ou 25. Dans la matrice 281, ces zones se décalent de 64 cases vers l’est. Les coordonnées locales restent identiques. Pour un départ de test, prends la valeur `debug_warp` dans [zones.json](zones.json).

- Depuis Safrania, passe au sud par la Route 6, Carmin et la [Route 11](route-11.md). À la Route 12, suis les pontons vers le sud, puis les Routes 13, 14 et 15 jusqu’à Parmanie.
- Depuis Lavanville, traverse le poste nord de la Route 12 pour rejoindre les pontons.
- Depuis Safrania, passe à l’ouest par la Route 7, [Céladopole](celadopole.md) et le passage sud du poste de la [Route 16](route-16.md). Descends la Route 17 puis traverse le poste de la [Route 18](route-18.md).
- Les extérieurs partagent la matrice 281. Les postes des Routes 5 à 8 ont un seul niveau. Ceux des Routes 11, 12, 15, 16 et 18 ont un étage.
- Les souterrains 5–6 (700 à 702) et 7–8 (704 à 706) évitent Safrania. Pour remonter au départ de la Route 5, contourne les rebords par Azuria.
- La Cave Taupiqueur (640 à 642) relie les Routes 2 et 11. Le port de Carmin donne accès à l’Océane (650 à 675) et au ferry des Îles Sevii. Le portique de Parmanie donne accès aux quatre secteurs, aux quatre refuges et à la maison secrète du Parc Safari (680 à 688).
- Les 18 Centres Pokémon partagent le bloc 489 au rez-de-chaussée. Chacun possède une salle de communication accessible par les escaliers. Les comptoirs de l’étage sont décoratifs.

## Routes maritimes et Cramois’Île

- Sors de Parmanie au sud. La transition en [27–36, 63] mène à la [Route 19](plans/route-19.json). Le passage de droite permet de remonter les trois rebords. La transition conserve les coordonnées des matrices 281 et 255.
- Avec Surf, descends jusqu’à la [Route 20](plans/route-20.json). Entre dans les [Îles Écume](plans/iles-ecume.json) en [64, 20]. La seconde entrée débouche à l’ouest en [52, 14]. Les cinq niveaux utilisent les zones 743 à 747. Les courants et la poussée des rochers ne sont pas scriptés.
- Continue à l’ouest vers [Cramois’Île](plans/cramois-ile.json) (760). Le [Manoir](plans/cramois-ile-manoir.json) comprend trois niveaux et un sous-sol. Au deuxième étage, le grand saut rejoint le rez-de-chaussée et le petit saut le premier étage. L’arène, les quatre pièces du laboratoire, le Centre et la maison sont ouverts. Les interrupteurs, le quiz et les combats restent à programmer.
- La [Route 21](plans/route-21.json) relie la côte nord de Cramois’Île au chenal de Bourg Palette. Les raccords en mer se font sans transition. Chaque rive du raccord doit activer `surfable_water`. La carte ne donne pas la capacité Surf au joueur.

## Îles Sevii

- Depuis le [port de Carmin](plans/oceane-harbor.json), emprunte la passerelle vers l’est, puis descends au bout du deuxième quai. Depuis Cramois’Île, prends le ponton au sud du Centre. Le [ferry](plans/sevii-ferry.json) est accessible sans billet pour tester les cartes.
- Avance sur la dalle numérotée de la destination. Le 0 mène à Cramois’Île, 1 à 7 aux îles correspondantes, 8 au Roc Nombri, 9 à l’Île Aurore et 10 à Carmin. Dans un port, va au nord pour débarquer ou au sud pour remonter à bord.
- Les zones 810 à 818 regroupent les extérieurs et leurs routes locales. Les zones 819 à 827 sont les quais. Les maisons, Centres, étages, salle de jeux et pension occupent les zones 829 à 869. Les ports utilisent le même modèle de quai. L’archipel apparaît dans le sud-ouest de la carte régionale, à une échelle réduite.
- Les zones 870 à 890 couvrent le Mont Braise, la Grotte de Glace, le Bois Baies, le Forbuissons, la Source Braise et le tunnel de l’Île 3. Le tunnel relie les deux accès de l’atlas. Une partie du relief du Mont Braise est aplatie. La cascade est traversable sur l’eau. Les glissades restent à programmer.
- Les zones 905 à 946 et 948 à 955 couvrent la Grotte Perdue, la Grotte Métamo, le Trou Percé, le Roc Nombri et les ruines Tanoby. Dans la Grotte Perdue, marche sur la dalle claire devant une ouverture. Plusieurs erreurs peuvent ramener au même point de départ. Six cases entre les rochers sont isolées dans les salles 2, 3, 6, 7 et 9. Aucun passage ne dépend de ces cases.
- La Tour Dresseurs (956 à 966) comporte un ascenseur, huit étages et un toit. Dans l’[Entrepôt Rocket](plans/sevii-entrepot-rocket.json) (967), des murets reprennent les emprises des groupes de caisses pour éviter une surcharge au chargement. Les flèches et la Clé Tanoby sont décoratives. Les rencontres, les tickets événementiels et les quêtes des îles restent à programmer.

## Jadielle

La [ville](plans/jadielle.json), zone 434, prolonge la Route 1 vers le nord. L’allée sud longe le Centre Pokémon. À l’ouest, on peut faire le tour du bosquet au nord de l’étang carré. Le chemin nord rejoint la Route 2. Le chemin ouest rejoint la Route 22.

Le raccord sud occupe les colonnes 14 à 17. Le raccord nord occupe les colonnes 10 à 13.

### Route 2

La [Route 2](plans/route-2.json), zone 440, occupe les blocs 661 à 663. Depuis Jadielle, suis le chemin autour du panneau. Passe entre les rebords puis tourne à droite pour rejoindre le passage est. Suis le chemin vers le nord pour atteindre la [maison](plans/route-2-maison.json), zone 441. Le sentier continue au nord vers la Cave Taupiqueur. Le portique à l’ouest mène à la Forêt de Jade. La galerie mène à la Route 11. Le chemin nord rejoint Argenta.

### Argenta

[Argenta](plans/argenta.json), zone 443, prolonge la Route 2. Le musée possède deux entrées indépendantes au rez-de-chaussée (444). L’escalier de la salle des fossiles mène à l’étage (445). L’arène (446) propose un parcours entre les rochers. Les personnages sont décoratifs. Les combats et le badge restent à faire. Le Centre Pokémon (447) regroupe les soins et la boutique. Les maisons nord, est et sud occupent les zones 448 à 450. La sortie est rejoint la Route 3 aux lignes 46 et 47.

La matrice 255 place Argenta en [32, 0], la Route 2 en [64, 64], Jadielle en [64, 160], la Route 1 en [64, 192] et Bourg Palette en [64, 256].

### Route 22

- **Anciennes sauvegardes** — L’ajout de la Route 22 décale de 32 cases vers l’est les anciens extérieurs de la matrice 255, de Bourg Palette à la Route 4 Ouest. Sauvegarde dans un bâtiment avant la mise à jour.
- La [Route 22](plans/route-22.json) occupe les blocs 1373 et 1374 en [0, 160] (zone 725). Sors de Jadielle vers l’ouest. Contourne les arbres par le sud et remonte dans les hautes herbes. Suis le chemin vers l’ouest. Saute le rebord à gauche du bassin. Passe sous la clôture, puis remonte à gauche du panneau et franchis la trouée à droite du rebord.
- Le plan de Rouge Feu et Vert Feuille commence au pixel [0, 2976] de l’atlas local, en [4, 0] dans le plan. Une case mesure 16 pixels. Les quatre colonnes à l’ouest prolongent la falaise hors de l’atlas.
- Le [poste](plans/route-22-poste.json) occupe le bloc 1375 (zone 726). L’atlas ne fournit pas son intérieur. Le mobilier reprend celui du poste de la Route 6. La porte nord donne sur la Route 23.

### Route 23

- La [Route 23](plans/route-23.json) occupe les blocs 1376 à 1380 de la matrice 554 (zone 727). Le départ en [12, 154] se situe devant le poste de la Route 22. Le tracé suit le rectangle [0, 512, 512, 3072] de Rouge Feu et Vert Feuille, avec 16 pixels par case.
- Depuis le poste, suis les allées pavées et passe sous les trois premières arches. La rive sud se trouve en [18, 120]. Les deux arches sur l’eau laissent passer le joueur à droite des nageurs. Sur la rive nord, traverse les hautes herbes pour atteindre la dernière arche et l’entrée de la Route Victoire en [9, 30].
- La sortie de la grotte en [22, 30] mène au labyrinthe de bornes par le couloir est. L’escalier nord rejoint le Plateau Indigo sans transition sur les colonnes 14 à 16. Les gardes et les nageurs sont décoratifs.
- La sortie est de la grotte donne accès aux 230 cases du secteur nord. Les bornes et les rochers isolent encore 11 cases.

### Route Victoire

- Le [rez-de-chaussée](plans/route-victoire.json) occupe le bloc 1381 (zone 728). Depuis la Route 23, entre en [9, 30]. Monte les marches au nord-ouest de l’entrée, puis redescends à gauche pour rejoindre l’échelle en [7, 7].
- Le [1er étage](plans/route-victoire-etage-1.json) occupe les blocs 1382 et 1383 (zone 729). Traverse la plateforme vers l’est et monte en [42, 22].
- Le [2e étage](plans/route-victoire-etage-2.json) occupe les blocs 1384 et 1385 (zone 730). Dans la galerie est, redescends en [46, 15]. La sortie sud en [54, 18] du 1er étage rejoint la Route 23 en [22, 30].
- Le trou en [43, 23] du 2e étage mène en [40, 24] au 1er étage. Le changement de carte est instantané. Les rochers de Force et les dalles sont décoratifs. Le passage reste ouvert sans activer les dalles. Les combats et les objets à ramasser restent à intégrer.
- Les plans suivent les trois vues de l’atlas local Rouge Feu et Vert Feuille. Les origines sont [4, 5], [6, 5] et [9, 5]. Les coordonnées des passages proviennent des données de [VictoryRoad_1F](https://github.com/pret/pokefirered/blob/master/data/maps/VictoryRoad_1F/map.json), [VictoryRoad_2F](https://github.com/pret/pokefirered/blob/master/data/maps/VictoryRoad_2F/map.json) et [VictoryRoad_3F](https://github.com/pret/pokefirered/blob/master/data/maps/VictoryRoad_3F/map.json). La sortie est occupe trois cases sur une même ligne.

### Plateau Indigo

- Le [parvis](plans/plateau-indigo.json) occupe le bloc 1386 (zone 731) au nord de la Route 23. Le raccord conserve les coordonnées locales de la route. Son origine dans la matrice 554 passe de [0, 0] à [0, 32]. Une ancienne sauvegarde sur la Route 23 peut donc placer le joueur 32 cases trop au nord. Sauvegarde dans le poste ou dans la grotte avant la mise à jour.
- Le parvis suit le rectangle [0, 160, 512, 512] de l’atlas local. La façade à fronton reprend le modèle du musée d’Argenta. Les bornes et les statues isolent 31 cases d’herbe sur les côtés. L’entrée en [15, 20] ouvre le [hall de la Ligue](plans/plateau-indigo-hall.json) (732). Le hall en L réunit la boutique et les soins. Une case se trouve derrière le comptoir de vente. L’escalier à l’ouest mène à la [salle de communication](plans/plateau-indigo-communication.json) (733).
- Prends la porte nord du hall, puis traverse les salles d’[Olga](plans/plateau-indigo-olga.json) (734), d’[Aldo](plans/plateau-indigo-aldo.json) (735), d’[Agatha](plans/plateau-indigo-agatha.json) (736) et de [Peter](plans/plateau-indigo-peter.json) (737). Dans chaque salle, avance tout droit vers le nord. Chez Peter, passe sous les crocs du dragon. La [salle du Maître](plans/plateau-indigo-maitre.json) (738) donne sur le [Panthéon](plans/plateau-indigo-pantheon.json) (739).
- Les salles du Conseil utilisent des décors originaux, avec les portes de Noir dans les trois premières salles. Les portes restent ouvertes dans les deux sens. Les services des comptoirs, les combats et l’inscription au Panthéon ne sont pas scriptés.

#### Décors du Conseil des Quatre

- Les [planches de la Ligue](../kenon/core/src/bin/kenon-map/league) sont des PNG indexés de 64 × 64 pixels avec 16 couleurs, 8 bits par indice et sans transparence. Le compilateur les convertit en textures Nitro à 4 bits. Les trois premières salles partagent la disposition des motifs. Les [modèles en relief](../kenon/core/src/bin/kenon-map/mesh/league.rs) utilisent les nuances de la planche pour les facettes.
- La salle d’Olga associe cristaux et flocon (`km_ice`). Celle d’Aldo associe bois, lanternes et poing (`km_dojo`). Les brasiers turquoise d’Agatha encadrent un spectre (`km_ghost`).
- Le [tombeau de Peter](../kenon/core/src/bin/kenon-map/mesh/tomb.rs) conserve les portes alignées des autres salles. La pièce mesure 15 × 13 cases et la plateforme centrale carrée mesure 9 × 9 cases. Le crâne et les côtes (`km_fossil`) encadrent une allée de basalte (`km_basalt`). Dans `room.tomb`, les rectangles de lave (`lava`, texture `km_magma`) et les brasiers (`braziers`) bloquent le passage. Chaque triplet de `ribs` indique les deux colonnes et la ligne des côtes dans la lave. Les flammes et la lave sont fixes.
- Dans les trois premières salles, les régions de sol de la même texture que le sol principal tracent les tapis. La dimension la plus longue détermine leur orientation. Pour afficher une seule image sur toute une région de sol, utilise `"stretch": true` dans son entrée de `floor_regions`. Le décor conserve les collisions du plan.

### Route 3

La [Route 3](plans/route-3.json), zone 451, commence en [96, 32] dans la matrice commune. Les blocs 681 à 683 prolongent Argenta vers l’est. Passe au nord des deux premiers éperons rocheux, puis au sud du troisième. La bifurcation au nord-est rejoint le tronçon ouest de la Route 4.

Les terrains `cliff` et `upper_cliff` bloquent la marche. Trace le premier étage avec `cliff`, puis le second avec `upper_cliff`. Laisse une bande de `cliff` entre le chemin et le second étage pour former un palier. Adapte sa largeur à la référence. Le générateur calcule le relief des sommets et les parois exposées à partir des cases voisines, y compris au bord des blocs. Utilise `ledge` pour un rebord franchissable vers le sud.

### Route 4

- Le [tronçon ouest](plans/route-4.json), zone 452, occupe le bloc 684 en [160, 0] dans la matrice commune. Depuis la Route 3, monte entre les rebords jusqu’au [Centre Pokémon](plans/route-4-centre.json), zone 453. Le passage à droite du Centre mène à l’entrée du Mont Sélénite.
- Le [tronçon est](plans/route-4-est.json), zone 454, occupe les blocs 685 et 686 dans la matrice partagée avec Azuria. Sélectionne « Route 4 - Est » pour partir de la sortie du Mont Sélénite. Longe le chemin, contourne le bosquet par le sud puis traverse les hautes herbes vers Azuria.
- La [Grotte Azurée](plans/grotte-azuree.json) est ouverte en [17, 11] à Azuria. Utilise Surf depuis la rive ouest de la Route 24 pour rejoindre l’entrée. Six échelles relient le rez-de-chaussée à l’étage et une échelle descend au sous-sol. Le garde et la rencontre finale ne sont pas scriptés.

### Azuria

[Azuria](plans/azuria.json), zone 458, commence en [64, 64]. Le bloc 687 contient la fin de la Route 4 et le quartier ouest. Le bloc 700 complète la ville. La limite de zone précède les maisons de 24 cases. La Route 4 Est commence en [0, 64].

- La maison au jardin (459) et la maison cambriolée (461) ont une porte arrière. La seconde donne sur le chemin est vers la Route 9.
- Les maisons nord (460), ouest (462), sud (466) et est (467) ont chacune une entrée. Le Centre Pokémon (463) regroupe les soins et la boutique. La maison est remplace la boutique indépendante.
- Dans [l’arène](plans/azuria-arene.json) (464), les rectangles de `room.pools` indiquent les bassins en [x, z, largeur, profondeur]. Ils bloquent la marche. Avec `km_pool` au sol et sur les murs, l’eau est à ⅜ de case sous les passerelles. Chaque entrée de `room.pool_ladders` désigne une case d’eau [x, z] contre le bord nord ou sud. Les échelles sont décoratives. Les personnages et les vélos du [magasin de cycles](plans/azuria-cycles.json) (465) sont décoratifs. Les combats, le badge et la vente de vélos restent à faire.
- Le plan extérieur suit l’atlas local Rouge Feu et Vert Feuille, avec une case de 16 pixels et une origine à [4016, 720] pour le bloc 687. L’atlas fournit aussi l’arène et le magasin de cycles. Le mobilier des maisons reprend les modèles d’Argenta et de Jadielle.

### Route 5

- Depuis le sud d’Azuria, prends le passage central de la [Route 5](plans/route-5.json) (471). Franchis les quatre premiers rebords pour atteindre la [Pension](plans/route-5-pension.json) (472). Saute le dernier rebord pour rejoindre les allées de retour vers Azuria.
- Le plan suit l’atlas Rouge Feu et Vert Feuille à partir de [4416, 1312], à raison de 16 pixels par case. Les deux premières lignes rejoignent les ouvertures de la clôture d’Azuria. La Pension se visite. Le poste de garde au sud mène à Safrania. Le souterrain mène à la Route 6. La garde de Pokémon reste à faire.

### Route 8

- Depuis Safrania, traverse le poste est pour rejoindre la [Route 8](plans/route-8.json) (495). Le passage fait trois cases de large.
- Le plan suit l’atlas Rouge Feu et Vert Feuille depuis [4704, 2048], à raison de 16 pixels par case. Le chemin contourne les deux rebords et l’enclos de hautes herbes. Les deux ouvertures de l’enclos sont libres.
- Le poste utilise un modèle de la 5G. Le souterrain mène à la Route 7. Les trois cases à l’est rejoignent Lavanville sans transition. La route a été décalée de 16 cases vers l’est dans ses blocs pour conserver les distances. Une ancienne sauvegarde sur la Route 8 peut nécessiter un repositionnement.

### Route 9

- La [Route 9](plans/route-9.json) (514) prolonge Azuria vers l’est. Prends la sortie entre les deux clôtures, saute le rebord après le premier virage, puis contourne les falaises pour rejoindre le Centre Pokémon de la Route 10. Pour le retour, passe par les hautes herbes au nord-ouest.
- Le cadrage PokéMaps de Rouge Feu et Vert Feuille va de [5040, 720] à [6240, 1232], à raison de 16 pixels par case. Les deux blocs 786 et 787 portent les 64 premières colonnes. Les 11 dernières occupent le début du bloc 771 de la Route 10. Les lignes 17 et 18 rejoignent Azuria. Les lignes 18 et 19 traversent le raccord est sur le sentier.
- Les contrôles par zone signalent 19 cases de la Route 9 et 6 de la Route 10 accessibles en passant par la zone voisine. La matrice 281 permet la traversée dans les deux sens sans changement de carte.

### Route 10

- La [Route 10](plans/route-10.json) (509) occupe les blocs 771 à 773. La case [11, 8] correspond au pixel [6240, 848] de l’atlas Rouge Feu et Vert Feuille. Le bord sud rejoint Lavanville sans transition.
- Depuis Lavanville, remonte par la trouée à droite du rebord. Contourne le massif par l’est pour atteindre la sortie de la Grotte. La Grotte rejoint le tronçon nord, près du Centre Pokémon.
- Le départ Kenon se trouve au nord, devant le [Centre Pokémon](plans/route-10-centre.json) (510). Le chemin ouest rejoint Azuria par la Route 9. Pour rejoindre la Centrale, remonte vers le nord jusqu’à l’ouverture de la clôture à l’est. Utilise Surf, longe la rivière vers le sud puis débarque sur la rive ouest. La porte se trouve en [16, 50].
- La [Centrale](plans/centrale.json) (511) utilise les blocs 774 à 777. Le plan de PokéMaps (`gen3-kanto`, `kanto-power-plant`, étage `area`) commence en [7, 10], à raison de 16 pixels par case. La porte en [16, 50] mène au tapis sud. Le tapis ouest permet aussi de ressortir devant cette porte. Les machines et les fûts sont décoratifs. Des murets remplacent 40 fûts au sud pour éviter un plantage au chargement sans modifier les collisions.
- Depuis le raccord à la Route 9, la Route 8, Lavanville et la Route 10 passent de la matrice 322 à la matrice 281. Les origines avancent de 96 cases vers l’est et de 64 cases vers le sud. Dans le plan de la Route 10, le secteur nord se décale de 11 cases à droite et de 13 cases vers le haut. La zone rocheuse entre les deux tronçons absorbe cet écart. Avant la mise à jour, sauvegarde dans un bâtiment si tu te trouves dans une de ces trois zones.

### Grotte

- Le [rez-de-chaussée](plans/grotte.json) (512, blocs 778 à 781) et le [sous-sol](plans/grotte-ss1.json) (513, blocs 782 à 785) suivent les plans PokéMaps `gen3-kanto`, intérieur `rock-tunnel`, étages `1f` et `b1f`. La case [8, 12] correspond au coin supérieur gauche de chaque image.
- Depuis la Route 10 nord, entre en [17, 28]. Descends à l’échelle nord-est, remonte au nord du sous-sol, puis redescends à l’est de la deuxième galerie. L’échelle nord-ouest du sous-sol mène à la galerie sud. Sors au sud du panneau pour rejoindre la Route 10 en [6, 79].
- Les [passages du RDC](https://github.com/pret/pokefirered/blob/master/data/maps/RockTunnel_1F/map.json) et ceux du [sous-sol](https://github.com/pret/pokefirered/blob/master/data/maps/RockTunnel_B1F/map.json) donnent les quatre paires d’échelles. Cinq cases de sol sont enclavées derrière des rochers. Elles ne coupent aucun passage.

### Lavanville

- [Lavanville](plans/lavanville.json) (496) commence à [6240, 2048] dans l’atlas Rouge Feu et Vert Feuille. Le passage nord rejoint la Route 10. Le passage sud rejoint la Route 12.
- Le Centre Pokémon (497) intègre la boutique. Une maison remplace son ancien bâtiment. Le [refuge](plans/lavanville-refuge.json) (498) reprend le plan de la Maison Pokémon. Les trois autres maisons (499 à 501) utilisent des intérieurs du projet faute de plans dans l’atlas.
- Entre dans la [Tour Pokémon](plans/lavanville-tour-1.json) au nord-est. Depuis le rez-de-chaussée (502), prends les escaliers à droite, à gauche, à droite, à gauche, à droite puis au sud pour atteindre le sommet (508). Les espaces derrière le comptoir et entre certaines tombes sont clos. Les combats, les soins du tapis et le scénario de M. Fuji restent à faire.

### Safrania

- Rejoins [Safrania](plans/safrania.json) (473) par la Route 5. Le poste est mène à la Route 8. Les postes sud et ouest mènent aux Routes 6 et 7. Cette adaptation conserve les lieux de Rouge Feu et Vert Feuille autour d’un boulevard circulaire. La tour de la Sylphe occupe le centre [32, 32].
- Les quatre entrées de la Sylphe donnent sur le même [hall](plans/safrania-sylphe-1.json) (481). Dans Eidos, les deux vitres coulissent à ton approche et se referment quand tu t’éloignes. La vue statique de Kenon montre les portes fermées. Tu peux entrer d’un côté et ressortir de l’autre.
- Avec Eidos recompilé, maintiens gauche ou droite depuis [32, 52] pour suivre le boulevard. Haut rapproche de la tour et bas en éloigne. Les commandes habituelles reviennent à l’intérieur. Dans la vue 3D de Kenon, fais glisser avec le bouton droit pour tourner autour de la tour.
- Au nord, visite la maison de la Copieuse et sa chambre (474 et 475), le dojo (476) et, à l’est, l’arène (477). Les dalles relient les neuf salles de l’arène. Marche vers une dalle depuis le côté libre. Les personnages sont décoratifs. Les combats, les récompenses et le scénario restent à faire.
- Le club et les deux maisons occupent les zones 478 à 480. La maison 479 remplace la boutique. Le Centre Pokémon (492) regroupe soins et achats. La maison de M. Psy (493) se trouve au sud-est.
- La Sylphe (481 à 491) reprend les onze niveaux de Rouge Feu et Vert Feuille. Les neuf premiers occupent chacun deux blocs 5G. Le mobilier et les paliers sont adaptés aux modèles 5G. Les portes à carte magnétique restent ouvertes.
- Au fond de chaque niveau, marche vers la droite pour monter les escaliers et vers la gauche pour descendre. Pour entrer dans [l’ascenseur](plans/safrania-sylphe-ascenseur.json) (494), aborde la dalle bleue par la gauche du rez-de-chaussée au 5e étage et par la droite du 6e au 10e. Dans la cabine, marche vers le numéro voulu. Les niveaux 0 à 5 sont à gauche, de bas en haut, et les niveaux 6 à 10 à droite, de haut en bas.
- Les 17 paires de téléporteurs relient les pièces isolées. Aborde les dalles par le côté libre. Dans l’aile ouest du 6e étage, marche vers le bas pour rejoindre le 10e étage. Marche vers le haut pour revenir.

### Routes 24 et 25

- Depuis Azuria, traverse le pont de la [Route 24](plans/route-24.json) (468) vers le nord. Tourne à droite après la haie. Sur la [Route 25](plans/route-25.json) (469), contourne les buissons pour rejoindre la [maison de Léo](plans/route-25-maison.json) (470). Le terrain `shrub` représente un buisson isolé. Les cases `hedge` forment une haie continue, y compris à la jonction des routes. Les deux terrains bloquent la marche.
- Le terrain `bridge` forme le plancher du pont nord-sud. Les cases `fence` de chaque côté servent de garde-corps. Le pont conserve trois cases praticables entre la Route 24 et Azuria.
- Les plans suivent l’atlas Rouge Feu et Vert Feuille. La ligne 19 correspond au bord nord de l’atlas. Les colonnes de départ correspondent aux pixels 4016 et 5040. La séparation entre les zones suit la limite des blocs Kenon. Les machines de la maison sont décoratives. Chaque entrée de `room.pipes` relie deux machines en hauteur sans modifier les collisions. Indique les colonnes gauche et droite, puis la ligne commune, comme dans `[5, 12, 5]`. Les combats et la quête de Léo restent à faire.
- L’ajout de ces routes décale Azuria et la Route 4 Est de 64 cases vers le sud dans la matrice 281. Avant de mettre à jour une ancienne partie, sauvegarde dans un intérieur pour éviter de reprendre au mauvais endroit.

### Mont Sélénite

- Depuis le Centre Pokémon de la Route 4, entre dans la grotte à droite. Au [rez-de-chaussée](plans/mont-selenite.json) (455), marche sur l’échelle du nord-ouest depuis n’importe quelle case voisine libre. Les deux autres descentes mènent à des salles annexes.
- Au [premier sous-sol](plans/mont-selenite-ss1.json) (456), suis la galerie vers le sud puis vers l’est. Au [deuxième sous-sol](plans/mont-selenite-ss2.json) (457), contourne le massif central par l’est puis le sud. Remonte au nord-ouest. La dernière galerie du premier sous-sol débouche sur la Route 4 est.
- Les plans de Rouge Feu et Vert Feuille commencent en [8, 12] dans chaque matrice de 64 × 64 cases. Les sept liaisons entre étages suivent les événements de passage de Rouge Feu ([RDC](https://github.com/pret/pokefirered/blob/master/data/maps/MtMoon_1F/map.json), [SS1](https://github.com/pret/pokefirered/blob/master/data/maps/MtMoon_B1F/map.json), [SS2](https://github.com/pret/pokefirered/blob/master/data/maps/MtMoon_B2F/map.json)). Les marches du deuxième sous-sol restent au niveau du sol. Les combats, les objets à ramasser et le choix du fossile restent à faire.
- Pour un bloc de 32 lignes qui commence un niveau au-dessus du voisin sud, indique les lignes de `stairs_north` dans `north_flights` par ordre croissant. Le moteur relève le terrain et les objets d’un niveau par volée vers le nord. Le Plateau Indigo utilise [27, 29, 31]. Un sol `plateau` peut recevoir une texture sur sa face supérieure.
- Dans une pièce, `full_carpet` étire toute la texture sur le tapis. Cette option exclut `tiled_carpet`. L’option `partitions.pillars` double la hauteur des piliers isolés et conserve les murets continus à leur hauteur habituelle.
- Une plateforme de grotte utilise `cave_plateau` à 16 unités de hauteur, `stairs_north` pour les marches et `cave_ladder_up` ou `cave_ladder_down` pour une échelle surélevée. Active `ice_cave` pour remplacer la roche par les matériaux de glace. La dalle `cave_switch` reste praticable. Pour une chute à sens unique, associe `fall` sur `cave_pit` à `landing` sur `cave_floor`. Les deux passages se référencent dans le plan. Le compilateur désactive le trajet retour.
- Utilise `cave_floor` pour un sol de grotte, `cave_rock` pour un rocher bloquant, `cave_wall` pour une paroi et `cave_rim` pour un rebord bas. Les parois et les rebords bloquent la marche. Les terrains `ladder_up` et `ladder_down` indiquent la montée et la descente. Dans `warps`, utilise `ladder` aux deux extrémités pour déclencher le changement d’étage en marchant sur la case depuis n’importe quel côté libre. Pour les passages directionnels, le moteur utilise `up` pour une approche depuis la gauche et `down` pour une approche depuis la droite. Chaque extrémité a son propre sens d’approche. Une échelle montante peut aussi rejoindre une porte de type `cliff_entrance`.

### Forêt de Jade

La [forêt](plans/foret-de-jade.json), zone 442, relie les deux tronçons de la Route 2. Depuis le portique sud, pars à droite et remonte le long des arbres. Passe au sud du bosquet du nord-est, puis contourne la rangée centrale par le nord. Redescends vers le panneau à gauche et traverse les hautes herbes vers le portique nord. Les portiques [sud](plans/foret-de-jade-sud.json) (793) et [nord](plans/foret-de-jade-nord.json) (794) fonctionnent dans les deux sens. Les six panneaux sont décoratifs.

La carte reprend le tracé de Rouge Feu et Vert Feuille. Les 54 × 69 cases de la référence commencent en [5, 12] dans une matrice de 64 × 96 cases. Les marges restent inaccessibles. Les bâtiments utilisent les modèles 5G. Les toits côté arrivée sont décalés vers le sud pour laisser le joueur visible.

### Intérieurs de Jadielle

Les cinq portes ramènent au même bâtiment lorsqu’on sort par le sud.

- La [maison nord](plans/jadielle-maison-nord.json), zone 435, se trouve à gauche de l’arène. L’[école](plans/jadielle-ecole.json), zone 436, occupe le bâtiment juste au sud.
- La [maison est](plans/jadielle-maison-est.json), zone 437, remplace la boutique indépendante. Le comptoir de vente se trouve dans le Centre Pokémon, comme dans la 5G.
- L’[arène](plans/jadielle-arene.json), zone 438, propose un parcours à pied entre les murets jusqu’au tapis au nord-ouest. Les personnages des maisons, de l’école et de l’arène sont décoratifs. Les flèches et les dalles jaunes sont visibles au sol. Le déplacement automatique, les combats et le badge ne sont pas implémentés.
- Le [Centre Pokémon](plans/jadielle-centre.json), zone 439, réutilise le bloc 489 et les scripts de la zone 1 de Noir et Blanc. Le compilateur conserve les événements du Centre et redirige sa sortie vers Jadielle. Pour une autre ville, garde `"pokemon_center": true`, le bloc 489 et la sortie de largeur 3 en [6, 19]. Change la zone, le nom et les deux destinations de passage. Ce bloc est partagé avec le jeu d’origine.

## Intérieurs de Bourg Palette

- La porte de gauche mène à la [maison du joueur](plans/maison-joueur.json), zone 430. Marche vers la droite contre l’escalier du fond pour rejoindre la [chambre](plans/chambre-joueur.json), zone 431. À l’étage, place-toi à droite de l’escalier et marche vers la gauche pour redescendre. La rangée devant les marches reste libre aux deux étages.
- La porte de droite mène à la [maison du rival](plans/maison-rival.json), zone 432. Dans les deux maisons, marche vers le sud au centre du paillasson rouge pour sortir.
- Le bâtiment au toit orange mène au [laboratoire du Prof. Chen](plans/laboratoire-chen.json), zone 433. L’allée centrale relie le paillasson à la table des trois Poké Balls. Les personnages et le matériel sont décoratifs.

### Créer un intérieur

- Pour une pièce à fond en escalier, active `room.stepped_walls` pour relier les pans de mur entre les découpes nord de `room.cutouts`. Chaque entrée de `room.graves` place une stèle sur une case bloquée. Utilise `{"at": [12, 5]}` pour une stèle violette ou ajoute `"gold": true` pour une stèle dorée.

- Pour afficher une dalle dans une pièce, ajoute dans `room.panels` une entrée comme `{"at": [11, 3], "kind": "right"}`. Les motifs disponibles sont `up`, `down`, `left`, `right` et `stop`. Ces motifs laissent la case praticable.
- Pour tracer des murets, ajoute `partitions` dans `room` comme dans [l’arène](plans/jadielle-arene.json). Les rectangles de `bounds` utilisent les coordonnées locales `[x, z, largeur, profondeur]`. Les rectangles peuvent se chevaucher pour former des angles. Le compilateur bloque les cases couvertes et ne dessine que les faces exposées. Les textures `side`, `trim` et `cap` habillent la façade, la bordure et le dessus.

- Pour créer une pièce, utilise `room` à la place de `rows` dans un plan sans raccord extérieur. Les pièces peuvent occuper un bloc, deux blocs côte à côte ou quatre blocs en carré. Chaque paire [x, z] de `room.rubble` place un rocher bloquant. `bounds` et `rug` donnent les rectangles du sol et du tapis au format `[x, z, largeur, profondeur]`. Les murs suivent les bords nord, ouest et est du sol. Le côté sud reste ouvert pour la caméra. Le mur du fond se situe 0,625 case derrière la première rangée pour laisser le personnage visible. Les meubles de cette rangée peuvent occuper cet espace en conservant leurs collisions. Les textures `floor`, `wall` et `carpet` désignent le sol, le mur et le tapis. Pour une pièce sans tapis, omets ensemble `rug` et `carpet`.
- Dans `props`, `"passable": true` conserve les collisions du sol sous un objet. Les entrées de `npcs` indiquent le numéro de sprite et la case locale du personnage immobile. Pour poser un sprite sur un meuble bloquant, renseigne `elevation` en cases. Aucun dialogue n’est associé à ces personnages.
- Le Prof. Chen utilise la [planche fournie](https://img.xooimage.com/files47/7/0/d/prof-chen-1dab414.png), conservée dans [plans/prof-chen.png](plans/prof-chen.png). Le champ `sheet` désigne un PNG placé à côté du plan. Pour Chen, la planche transparente mesure 256 × 256 pixels. Les quatre lignes correspondent aux vues de face, de gauche, de droite et de dos. Le compilateur utilise les colonnes 1, 2 et 4 de chaque ligne et ajoute une texture au jeu. Le code 203 était libre sur la version Noir/Blanc testée.
- Le rival du laboratoire utilise la [planche de Blue extraite par ChrisX698](plans/rival-blue.png), code 202. Le compilateur lit les douze poses en haut à gauche du PNG de 191 × 254 pixels et rend le fond blanc transparent. Le fichier source conserve les illustrations de combat et le crédit.
- Pour une rive accessible indépendamment du départ, `shore_landings` indique les cases libres adjacentes à l’eau depuis lesquelles vérifier les chemins. Cette option ne donne pas Surf au joueur.
- Une sortie secondaire `exit_west` se place juste à gauche du sol de la pièce. Elle cible la même porte que la sortie principale `exit`. Le joueur rentre toujours par la sortie principale.
- Dans une pièce (`room`), les passages `up`, `down`, `stairs_north` et `stairs_south` animent automatiquement le joueur et son ombre, même avec un nouveau modèle. Pour les escaliers latéraux standard, utilise une emprise `bounds` de 2 × 1 cases. Centre le modèle sur la rangée du passage. Place le passage à gauche pour le modèle `32771` (montée) et à droite pour le modèle `32772` (descente). Kenon aligne les pas sur le centre des marches et reconnaît aussi les passages `pad_right` ou `pad_left` qui recouvrent ces modèles. Les autres dalles restent à plat.
- Dans `warps`, `at` donne la case locale et `to` contient le numéro de zone et l’indice du passage de retour, compté depuis zéro. Associe une porte bloquée (`door`) à une sortie libre (`exit`), ou une montée (`up`) à une descente (`down`). Pour une sortie sur plusieurs cases, indique la case de gauche dans `at` et la largeur dans `width`. Les deux escaliers occupent des cases bloquées. Associe une dalle bloquée `pad_right` abordée depuis la gauche à une dalle `pad_left` abordée depuis la droite. Ces passages conservent le sol sous les dalles. Vérifie les deux sens avec `./kenon-map check maps/plans`.

## Modifier la région

- `mods/kanto/new-game.txt` contient le numéro de la zone de départ. Le champ `spawn` de son plan fixe les coordonnées. Supprime ce fichier pour retrouver le départ d’origine.
- `mods/kanto/new-game-flyover.txt` remplace la cinématique de départ. Indique la zone de départ, la zone à survoler, puis trois couples X/Z en cases par rapport au `spawn` extérieur. Ces points définissent le départ, le point de contrôle et l’arrivée de la courbe de Bézier. Chaque décalage doit rester entre −31 et 31. Le survol dure 300 images, hors fondus. Sans ce fichier, le jeu conserve sa cinématique d’origine.
- `mods/kanto/kanto.txt` contient une ligne par repère, au format `zone x y nom`. Les coordonnées sont en pixels depuis le coin supérieur gauche du fond de 256 × 168 pixels.
- `node maps/kanto.mjs` dessine les routes et les repères sur `maps/kanto-terrain.rgba` et génère `mods/kanto/kanto.rgba` et `mods/kanto/kanto.txt`. Kenon et Eidos lisent le même fichier. Rouvre le projet ou relance le jeu après une modification manuelle du fond.
- Le CLI préserve ces quatre fichiers pendant la synchronisation. La commande `build` les inclut dans le mod exporté et crée un aperçu `kanto.png`.

## Travail en direct

Depuis la racine du dépôt, lance `./kenon-map dev`. Kenon ouvre le projet éditable sur la première zone. Le fichier [mod-name](mod-name) désigne le dossier de destination dans `mods/`. Le CLI surveille tous les fichiers JSON de [plans](plans). La fermeture de la fenêtre arrête la surveillance. Pour ouvrir directement la Route 1, lance `./kenon-map dev maps/plans/route-1.json`. Le CLI continue de surveiller toutes les cartes du projet.

- `./kenon-map watch` suit les plans quand Kenon est déjà ouvert. Ctrl+C arrête la commande.
- `./kenon-map sync` applique tous les plans une seule fois.
- [zones.json](zones.json) répertorie les zones, blocs, matrices et points de départ. Conserve [kenon-map.json](../mods/kanto/kenon-map.json) avec le projet. Kenon utilise ce fichier pour recharger la scène après une publication complète. La caméra reste en place et l’historique d’annulation de la carte est réinitialisé.

Le CLI utilise les données extraites par Eidos. Pour choisir une ROM ou une extraction précise, définis `DATA` avec un chemin absolu avant le lancement. Le mode dev utilise Rust, Node.js, npm, Python 3 et lsof sur macOS.

## Ajouter une carte

```sh
./kenon-map new maps/plans/village.json
./kenon-map check maps/plans
./kenon-map sync
```

- `new` attribue le prochain numéro de zone libre après la dernière zone du dossier. Modifie le champ `name` et garde le champ `zone` stable. Tu peux renommer le fichier.
- `check` vérifie les identifiants, les grilles, les modèles, les emprises et les départs. Les cases libres inaccessibles déclenchent un avertissement.
- `./kenon-map catalog` liste les modèles de Bourg Croquis avec leurs dimensions en cases.
- La synchronisation va des plans vers le projet. Les modifications manuelles du mod ne remontent pas dans les plans. Si Kenon et le CLI changent le même fichier, le CLI signale le conflit et suspend la publication. Un plan invalide, une zone en double ou la disparition d’une zone déjà publiée bloque aussi la mise à jour.

## Relier deux zones à pied

Dans le plan de Bourg Palette, `"north": 429` place la Route 1 au nord. Cette seule déclaration permet le passage dans les deux sens. Le compilateur aligne les bords est des plans. Il faut au moins une colonne commune avec une case libre de chaque côté du raccord. Le chemin actuel occupe les colonnes 16 et 17, en comptant depuis zéro.

À Bourg Palette, `forest_edges: true` prolonge le sol et les arbres à l’ouest et à l’est pour masquer le vide dans le champ de la caméra. Cette option exige un extérieur de 32 × 32 cases avec les deux colonnes latérales bloquées et de l’espace vide de chaque côté dans la matrice. Elle ne modifie pas les collisions.

Le champ facultatif `north_approach` de Bourg Palette décrit huit lignes de raccord. À la compilation, elles occupent la marge sud entièrement bloquée de la Route 1. Le CLI refuse de remplacer une case accessible, un objet ou un arbre à cheval sur la limite. Le plan source de la Route 1 reste intact. Ces huit lignes appartiennent au bloc de la Route 1 dans Kenon et dans le jeu.

Le CLI construit une matrice commune et conserve les coordonnées locales pour les objets et le départ de chaque plan. Les coordonnées de jeu tiennent compte de `origin_x` et `origin_z` dans [zones.json](zones.json). Utilise `./kenon-map check maps/plans` pour valider les liaisons. Pour un raccord horizontal, indique `"west": 443` dans le plan à l’est d’Argenta. Le compilateur aligne les bords sud si le plan de droite est plus court, et les bords nord s’il est plus haut. Pour changer cet alignement, `west_offset` indique le décalage du bord nord du plan est par rapport au bord nord du plan ouest, en blocs de 32 cases. Une valeur négative déplace le plan est vers le nord. Dans le plan est, `west_trees` donne les lignes de départ des arbres à cheval sur le raccord. Les quatre cases doivent déjà être bloquées avec `blocked`. Pour prolonger une zone vers le nord, indique son numéro dans `south` sur le nouveau plan. Par exemple, la Route 4 indique `"south": 451`. Un plan peut combiner `west` avec `north` ou `south`. Les cycles et les chevauchements restent interdits.

## Aperçus et export

```sh
./kenon-map render mods/kanto 428 bourg-palette.png
./kenon-map build maps/plans build-kanto
```

`render` produit une vue de dessus de la zone sélectionnée dans le projet existant. `build` compile les plans dans un dossier neuf avec un seul mod et un répertoire d’aperçus par zone. Les vues de Bourg Palette se trouvent dans `build-kanto/428/`. Pour tester une zone dans Eidos, charge le mod avec une sauvegarde de test et utilise son champ `debug_warp` comme variable `EIDOS_DEBUG_WARP`.

## Format du plan

[Bourg Palette](plans/bourg-palette.json) occupe un bloc de 32 × 32 cases. La [Route 1](plans/route-1.json) occupe deux blocs superposés de 32 × 32 cases. La matrice accepte jusqu’à 30 × 30 blocs. Chaque plan reste limité à 30 blocs. La liste `chunks` énumère les blocs de gauche à droite, puis du nord au sud. La Forêt de Jade utilise les blocs 665 et 666 au nord, 667 et 668 au centre, 669 et 670 au sud. Garde ces numéros stables. Chaque bloc correspond à 32 lignes de 32 cases dans `rows`. Les coordonnées commencent à zéro au nord-ouest. X augmente vers la droite et Z vers le bas.

Dans `rows` et `north_approach`, chaque ligne est un tableau JSON. Voici un extrait de quatre cases.

```json
["grass", "path", "michi_isi", {"terrain":"blocked","texture":"michi_isi"}]
```

- Les noms du tableau ci-dessous activent les comportements et bordures automatiques.
- Un identifiant de texture seul couvre une case libre. Pour conserver un comportement précis, indique `terrain` et `texture` ensemble. Les deux dernières cases de l’exemple ont le même sol en pierre. Seule la dernière bloque le joueur.
- Une texture explicite remplace le dessin automatique du sol sur cette case. Elle occupe toute la case. Les zones transparentes laissent voir de l’herbe. Les anciennes lignes de caractères restent lisibles.

### Catalogue de la ROM

Lance `./kenon-map assets build-kenon-assets` depuis la racine dans un dossier neuf. Ouvre ensuite `build-kenon-assets/index.html` hors ligne. La recherche accepte un nom, un identifiant ou un lot. Les filtres affichent les ressources disponibles pour une zone et une catégorie. Le classement par motif ou taille est approximatif.

- `textures/` contient les sols de l’archive 14, variantes saisonnières comprises. Le CLI dédoublonne les images de mêmes dimensions et pixels.
- `models/` regroupe les modèles de décor des archives 229 et 230 avec leurs textures. Les dimensions indiquent la largeur, la profondeur et la hauteur en cases. Le dédoublonnage compare le modèle et les textures qu’il utilise.
- Dans chaque dossier, le numéro N d’une planche correspond à `N.png` et à l’entrée N de `index.json`. Copie son champ `id` dans le plan. Les autres références de la même ressource figurent dans `sources`. Le fichier `zones.json` du catalogue associe les numéros et noms de zones aux lots. La présence dans un lot ne garantit pas que la carte utilise la ressource.
- Les aperçus proviennent de la ROM locale. Le dossier `build-kenon-assets` est ignoré par Git. Utilise la même ROM pour générer le catalogue et compiler les cartes.

Extrait de ligne de terrain et exemple d’objet placé en utilisant deux lots différents.

```json
["grass", "km086_087", {"terrain":"blocked","texture":"km098_104"}]
```

```json
{"model":41248, "at":[12.5, 6], "bounds":[10, 5, 5, 3]}
```

- Les références globales de texture désignent une variante fixe. Les noms locaux comme `michi_isi` gardent leurs variantes saisonnières. La commande `./kenon-map textures` liste les noms locaux. Avec un dossier neuf en argument, elle exporte leur planche. La commande `./kenon-map catalog` liste les modèles locaux.
- Le CLI construit les quatre lots de terrain et la table de modèles au format du jeu. Les zones reliées sans transition partagent ces lots. Les modèles conservent leurs sous-modèles, dont les portes. Les identifiants de modèle visibles dans le projet compilé sont locaux et peuvent changer à la compilation.
- Sur la ROM Noir/Blanc testée, les secteurs saisonniers libres sont 94, 130 et 138. Le CLI vérifie leur disponibilité. Les matrices supplémentaires partagent ces secteurs à tour de rôle. Les lots sont limités à 255 entrées par dictionnaire et 127 modèles, dont 96 emplacements réservés aux imports et à leurs sous-modèles. Les matériaux restent limités par bloc de 32 × 32.
- Lance `./kenon-map check maps/plans` sur le projet complet avant de publier. Vérifie le résultat dans Kenon et en jeu. Les PNG externes ne sont pas pris en charge.

### Terrains automatiques

| Valeur | Terrain | Collision |
|---|---|---|
| `grass` | Herbe | Libre |
| `path` | Chemin avec bordure | Libre |
| `flowers` | Fleurs | Libre |
| `tall_grass` | Hautes herbes | Libre |
| `ledge` | Rebord sur l’herbe | Saut vers le sud |
| `west_ledge` / `east_ledge` | Rebord vertical, angle arrondi au raccord avec un rebord horizontal au sud | Saut vers l’ouest ou l’est |
| `cliff_entrance` | Ouverture sur la face sud du premier étage rocheux | Bloquée sans passage |
| `path_ledge` | Rebord sur un chemin | Saut vers le sud |
| `water` | Eau avec berges automatiques | Bloquée à pied. Surf possible avec `surfable_water: true` |
| `league_wall` | Mur couvert du poste de contrôle | Bloquée |
| `league_arch` | Pilier ouest d’une arche. Laisse trois cases libres ou d’eau avant le mur est | Pilier bloqué |
| `stone_post` | Borne en pierre | Bloquée |
| `fence` | Clôture horizontale | Bloquée |
| `cave` | Coin nord-ouest d’une grotte de 8 × 6 cases, entrée au sud | Bloc entier |
| `forest_tree` | Coin supérieur gauche d’un arbre de 3 × 2 cases | Bloc entier |
| `tree` | Coin supérieur gauche d’un arbre de 2 × 2 cases | Bloc entier |
| `blocked` | Herbe avec obstacle invisible | Bloquée |

`spawn` contient la case de départ [x, z]. Pour chaque objet de `props`, indique son modèle, son centre `at` en cases et son rectangle bloqué `bounds` sous la forme [x, z, largeur, profondeur]. Le champ facultatif `rotation` utilise des degrés. `elevation` règle la hauteur du modèle au-dessus du sol en cases. Le champ `static_pose` désactive les animations du modèle pour cette instance, par exemple pour la maquette du musée. Ajuste le rectangle si tu tournes le modèle. Le contrôle porte sur les rectangles déclarés, sans tester les volumes des toits.

Les cases `water` forment une surface continue sous le niveau du sol. Le CLI ajoute une berge rocheuse au contact de la terre. Pour prolonger un canal vers un autre bloc, trace l’eau jusqu’au bord de la grille. Le CLI laisse cette extrémité ouverte.

## Limites

Le maillage des cartes extérieures utilise les emplacements de matériaux du bloc modèle de la 5G. Les rebords autorisent un saut sans modifier la hauteur du terrain voisin. Les hautes herbes déclenchent des rencontres si le plan définit `grass_encounters`. Le champ `rate` fixe le taux de base de 1 à 100. Les 12 entrées de `slots` indiquent chacune [espèce, niveau minimal, niveau maximal]. Leurs poids respectifs sont 20, 20, 10, 10, 10, 10, 5, 5, 4, 4, 1 et 1 %. La [Route 1](plans/route-1.json) propose Roucool et Rattata à parts égales en toute saison. Les bâtiments sans passage restent décoratifs.


### Alignement des portes

La case de passage [x, z] a pour centre [x + 0,5 ; z + 0,5]. Le pivot du bâtiment dépend du modèle. Pour les maisons 4 et 5, place le pivot à x + 1 et z − 0,75. La porte se trouve une demi-case à gauche du pivot. Pour un portique 41639 orienté au sud, utilise x − 0,5 et z − 2,5. Vérifie le seuil en jeu avant et après le passage. Le test `kanto_doors_match_the_visible_thresholds` contrôle les positions des modèles déjà calibrés.
