---
name: kenon-maps
description: Reproduire et corriger des cartes extérieures et intérieures avec kenon-map, relier des zones dans Kenon et Eidos ou fournir des captures et comparaisons avant/après, même sans modification de carte. Utiliser aussi pour explorer PokéMaps hors ligne avec pokemaps-cli, inventorier les intérieurs et poursuivre une région existante à partir de plans fournis.
---

# Reproduire et relier des cartes Kenon

**Préserve le tracé validé.** Pour raccorder deux cartes, ajuste d’abord la carte en cours de création. Garde les distances, les obstacles et les passages de la carte de référence. Une allée trop longue ne justifie pas de déplacer une clôture ni d’inventer une clairière.

Travaille depuis la racine du dépôt. Les [plans](../../../maps/plans) alimentent un seul [projet Kenon](../../../mods/kanto). Consulte le [format des plans](../../../maps/README.md) et relève les modifications locales avant de commencer. Les retouches faites dans Kenon ne remontent pas automatiquement dans les plans.

## Fidélité à la référence en extérieur et en intérieur

1. **Inventorie les éléments avant de dessiner.** Pour chaque zone et chaque étage, relève les sols, bâtiments, meubles, arbres, clôtures, murets et autres obstacles. Note leur position, leurs dimensions, leur orientation, leurs raccords et leurs ouvertures.
2. **Conserve la nature de chaque élément.** Une collision équivalente ne suffit pas. Par exemple, ne remplace pas un muret continu par une rangée de rochers.
3. **Adapte les outils à la carte.** Cherche une ressource adaptée dans le catalogue. Si elle manque, étends le [générateur de maillage](../../../kenon/core/src/bin/kenon-map/mesh.rs) ou le format du plan selon le besoin. Ajoute un test du comportement introduit. Les limites du catalogue ou du compilateur ne justifient pas de modifier la référence.
4. **Bloque la validation tant qu’un écart corrigeable subsiste.** Vérifie chaque élément de l’inventaire sur le rendu compilé et applique le cycle de correction de la section 5. Si un obstacle technique persiste, signale-le et laisse la zone en cours.

Obtiens l’accord explicite de l’utilisateur avant tout écart volontaire, sauf si une convention déjà documentée le prévoit. La boutique intégrée au Centre Pokémon en est un exemple.

## Montagnes, falaises et plateaux

- **Compte les étages avant de dessiner.** Sur la référence, suis chaque pied de paroi et chaque crête. Relève les paliers, leur largeur, les décrochements et les endroits où deux niveaux se rejoignent. Distingue les éperons bas des massifs à plusieurs étages. Sur la Route 3, par exemple, une bande de roche sépare deux parois au nord du chemin de sable.
- **Modélise chaque étage à sa propre hauteur.** Dans les plans Kenon, utilise `cliff` pour le premier étage et `upper_cliff` pour le second. Garde le retrait horizontal du niveau supérieur pour que le palier reste visible. Une texture rocheuse, des angles arrondis ou de petites variations de hauteur sur un seul plateau ne reproduisent pas une succession de falaises. Si le format ne permet pas de décrire le relief observé, étends le plan et le maillage, puis ajoute un test.
- **Vérifie le relief en jeu depuis le chemin.** Compare le nombre de parois et la silhouette à la référence. Vérifie les raccords entre blocs, la visibilité du joueur au pied des falaises et les passages entre les éperons. La vue de dessus permet de vérifier les emprises, mais elle ne suffit pas pour valider les hauteurs.

## Explorer une région et reprendre le travail

- Compare [les zones publiées](../../../maps/zones.json) aux plans et aux fichiers modifiés. Relève les identifiants réservés, les raccords et la dernière limite jouable. Utilise `kenon-map` pour les plans et la compilation. Le [CLI de consultation](../../../pokemaps/README.md) lit uniquement l’atlas.
- Lance `./pokemaps-cli regions`, puis `./pokemaps-cli info REGION`. Distingue les éditions d’une même région. Pour une vue générale, utilise `./pokemaps-cli screenshot REGION --overview`. Lis le JSON et ouvre le PNG du champ `image` avec l’outil de vision. Sur chaque axe, multiplie la position dans l’aperçu par la dimension native divisée par la dimension de l’aperçu.
- Consulte une zone avec `./pokemaps-cli screenshot REGION --bounds X0,Y0,X1,Y1 --grid PAS --with-interiors`. Les limites droite et basse sont exclues. Ouvre aussi `grid` et les images de `interiors[].levels[]` si nécessaire. Pour un étage précis, utilise `./pokemaps-cli screenshot REGION --interior LIEU --floor ETAGE`. Les repères peuvent regrouper plusieurs bâtiments. Vérifie les portes sur le plan avant de déduire une connexion. Une liste vide ne prouve pas l’absence de bâtiments.
- Pour concevoir une zone originale, relève les fonctions des lieux et les contraintes de circulation. Pour adapter un plan fourni par l’utilisateur, travaille depuis son image source. Ne déduis pas les cases du jeu de `tile_px`, qui mesure les fichiers de l’atlas. Établis le pas et l’origine sur les deux axes avant de convertir les pixels en cases X/Z.
- Pour une tâche régionale, garde un relevé de progression sous `build-atlas/` avec les rectangles consultés, les zones du projet, les repères communs, les raccords à tester et les parties restantes. Choisis ensuite une zone adjacente. Prévois une bande commune pour contrôler les raccords. Après chaque compilation, distingue les zones observées, compilées et parcourues en jeu. Les aperçus d’intérieur ne créent ni salles jouables ni téléportations.

## Centres Pokémon et boutiques

- Dans chaque ville, applique la convention de la 5G. Réunis les soins et la boutique dans le Centre Pokémon. Si la référence montre une boutique indépendante, conserve son emplacement et remplace-la par une maison habitable avec sa propre porte et son intérieur. Garde cette adaptation lors des comparaisons.
- Reprends le [Centre de Jadielle](../../../maps/plans/jadielle-centre.json) avec `pokemon_center: true`, le bloc partagé 489 et la sortie de trois cases en [6, 19]. Attribue une zone propre à la ville et adapte la destination de retour. Vérifie les deux comptoirs, la sortie et le retour devant le bon bâtiment. Ne modifie jamais la zone d’origine.

## 1. Retrouver la grille de la capture

- Délimite la zone visible. Repère les sorties et les éléments coupés par le cadre. Distingue la limite jouable de la marge nécessaire pour remplir un bloc.
- Estime le pas de la grille sur plusieurs répétitions. Un arbre occupe 2 × 2 cases. Si quatre intervalles entre troncs couvrent 200 pixels, une case vaut environ 25 pixels. Vérifie avec les poteaux de clôture et la largeur d’un sentier. Mesure X et Z séparément si l’image est étirée.
- Choisis un repère fixe, par exemple le centre de la sortie sud. Compte les cases depuis ce repère. X augmente vers la droite et Z vers le bas. La première case est (0, 0). En perspective, utilise le pied des objets et recoupe les mesures à plusieurs profondeurs.
- Note les coordonnées des sorties, virages, ouvertures de clôtures, extrémités de rebords, façades et berges. Relève aussi les espaces libres entre eux. Signale les portions masquées que tu dois déduire.

## 2. Construire le plan

- Pour une nouvelle zone, lance `./kenon-map new maps/plans/village.json` avec le nom voulu. Pour une zone existante, conserve ses identifiants `zone` et `chunks`.
- Construis `rows` avec des blocs de 32 × 32 cases. Liste les identifiants libres dans `chunks` de gauche à droite, puis du nord au sud. Chaque ligne de `north_approach` doit avoir la largeur de la carte nord. Garde l’échelle de la capture et place le surplus hors de la zone jouable.
- Trace les passages et leurs largeurs avec `grass`, `path` et `water`. Garde les bordures automatiques aux virages et aux jonctions entre blocs.
- Consulte le catalogue local dans `build-kenon-assets/`. S’il manque, lance `./kenon-map assets build-kenon-assets`. Si la ROM change, génère un autre dossier neuf avec le même `DATA` que pour la compilation. Garde les exports hors de Git.
- Ouvre les planches `textures/sols-1.png`, `textures/vegetation-1.png`, `models/grands-1.png`, etc. Les pages regroupent 100 aperçus au maximum. Cherche aussi dans les autres catégories si nécessaire. Pour chaque numéro N, lis l’entrée N du fichier `index.json` du même dossier et examine `N.png` à sa taille d’origine. Copie son champ `id` dans le plan. Le numéro de vignette sert uniquement à consulter l’index.
- Pour rechercher par lieu, repère les lots `packs` dans `zones.json` et compare-les aux `sources[].pack` des entrées. Le fichier `index.html` permet aussi de filtrer par zone, catégorie, nom ou lot. Une zone donne accès à un lot entier, même si certaines ressources ne sont jamais posées sur sa carte.
- Compare le motif, l’échelle et la transparence à la capture. Utilise `"km086_087"` pour une case libre ou `{"terrain":"blocked","texture":"km086_087"}` pour conserver une collision. L’ID global fixe la variante choisie toute l’année. Préfère un nom de `./kenon-map textures` si la texture doit suivre les saisons. Contrôle les jonctions et l’herbe visible par transparence.
- Pose un seul `tree` en haut à gauche de chaque carré de 2 × 2 cases. Laisse les trois autres cases en `grass`.
- Utilise `fence`, `tall_grass` et `flowers` pour les clôtures, les hautes herbes et les fleurs. Les rebords `ledge` et `path_ledge` autorisent un saut vers le sud sans élever le terrain. Réserve `blocked` aux obstacles invisibles.
- Pour un angle de rebord, termine la colonne de `west_ledge` ou `east_ledge` juste au-dessus de la première ou de la dernière case du rebord horizontal. Vérifie en jeu que le quart de cercle joint les deux segments sans trou et que le saut reste à sens unique.
- Choisis un modèle dans `models/index.json`. Écris son identifiant **numérique** dans `props[].model`, par exemple `41248` pour le café. Lis `size` dans l’ordre largeur, profondeur, hauteur en cases. Les anciens numéros de `./kenon-map catalog` restent valables pour le lot de base. Pour chaque objet, distingue le centre `at` de la collision `bounds` au format `[x, z, largeur, profondeur]`. Vérifie les débords du toit en 3D. Place `spawn` sur une case libre reliée aux sorties.
- Compare un rendu de dessus à la capture. Aligne les mêmes repères, puis compare les écarts en cases. Si tout est décalé, corrige l’origine. Si l’écart augmente avec la distance, revois le pas de grille. Si les cases sont correctes mais que la texture casse, inspecte [le maillage](../../../kenon/core/src/bin/kenon-map/mesh.rs).

## 3. Raccorder deux zones sans transition

1. Choisis la carte qui doit rester fixe. Sur les deux bords, relève les colonnes praticables, la largeur du passage et la position des troncs. Mesure la longueur de l’allée entre deux repères visibles, par exemple le carrefour et les premières hautes herbes.
2. Dans le plan du sud, renseigne `north` avec le numéro de la zone du nord. Si le plan du sud est déjà relié à une autre zone, indique plutôt `south` dans le plan du nord. Pour une liaison est-ouest, indique `west` dans le plan de l’est et aligne les bords sud. Une seule déclaration suffit pour les deux sens. Le [compilateur](../../../kenon/core/src/bin/kenon-map/main.rs) construit une matrice commune en mode 1. Le moteur change de zone à pied, sans téléportation.
3. Aligne les colonnes libres de la dernière ligne nord et de la première ligne sud. Le CLI aligne les bords est et exige au moins une colonne commune. Vérifie toute la largeur prévue et les cases suivantes. Une ouverture peut déboucher sur un mur ou un saut à sens unique.
4. Si nécessaire, décale ensemble le terrain, les objets, leurs collisions et le départ de la carte ajustable. Pour chaque objet, applique le même déplacement à `at` et aux deux premières valeurs de `bounds`. Vérifie les limites du bloc.
5. Pour absorber une marge inutilisée au sud de la carte nord, ajoute `north_approach` dans le plan du sud. Ses N lignes remplacent à la compilation les N dernières lignes du nord. Elles restent dans le bloc nord en jeu. La marge initiale doit être entièrement bloquée, composée de `tree`, `grass` ou `blocked` sans texture explicite, sans objet ni arbre à cheval sur la coupe. Si ces conditions échouent, conserve la zone jouable et revois le placement côté sud.
6. Compte chaque ligne de raccord une seule fois. Si tu transfères des lignes du début de `rows` vers `north_approach`, retranche leur nombre aux coordonnées Z locales restantes et complète le bas du bloc. Contrôle les deux jonctions, avant et après le raccord.

Le CLI gère les chaînes nord-sud de 30 blocs maximum, emplacements vides compris. Pour un raccord est-ouest, il faut étendre le compilateur. Ne remplace pas un passage continu par un changement de carte avec fondu.

### Exemple vérifié dans ce dépôt

- [Bourg Palette](../../../maps/plans/bourg-palette.json), zone 428, déclare `"north": 429`. La [Route 1](../../../maps/plans/route-1.json) conserve son plan source.
- Les huit lignes de `north_approach` occupent les lignes 56 à 63 de la Route 1. Ses 56 premières lignes restent intactes. Les arbres bordent le passage sur les colonnes 16 et 17.
- Le décalage du village de deux cases vers l’est aligne le passage entre les maisons. L’allée mesure 10 cases au lieu de 18. Ces valeurs sont propres à ce raccord.

## 4. Vérifier et publier

- Lance `./kenon-map check maps/plans` sur le dossier complet. Le CLI assemble les ressources de toutes les zones d’une matrice commune. Les modèles et leurs portes reçoivent des identifiants locaux lors de la compilation. Garde les identifiants du catalogue dans les plans. En cas de dépassement, réduis les matériaux distincts du bloc ou les ressources du lot signalé. Examine les avertissements de cases inaccessibles.
- Pour comparer avant publication, lance `./kenon-map build maps/plans build-verification` vers un dossier neuf. Consulte `map.png` et `camera.png` dans le dossier de chaque zone. Une session live active publie déjà les plans à chaque sauvegarde.
- Lance `./kenon-map sync` pour une publication ponctuelle, `./kenon-map dev` pour ouvrir Kenon en direct ou `./kenon-map watch` si Kenon est déjà ouvert. Réutilise la surveillance existante. En cas de conflit, compare le fichier manuel et la sortie compilée avant de résoudre le conflit. Préserve le manifeste et les retouches.
- Contrôle [zones.json](../../../maps/zones.json). Les zones reliées partagent leur matrice et gardent leurs identifiants. `origin_x` et `origin_z` convertissent les coordonnées locales en coordonnées de matrice. Une sauvegarde antérieure au déplacement peut conserver une ancienne position.
- Lance `./play`. Marche dans les deux sens sans téléportation pendant la traversée. Vérifie le passage depuis le départ, les collisions sur chaque côté, la continuité du sol et de la caméra, puis le point actif sur la carte régionale.
- Compare le plan protégé à son état initial et les cases compilées hors raccord. Si tu modifies le CLI, lance `cargo test --locked --manifest-path kenon/Cargo.toml -p kenon-core --bin kenon-map` et `python3 -m unittest discover -s maps`. Indique ce que tu as vérifié et ce qui reste incertain.

## 5. Comparer et livrer un avant/après par extérieur, intérieur et étage

**Applique cette section dès la livraison d’une ville et à toute demande ultérieure de captures**, même si l’utilisateur demande seulement « les screenshots de l’intérieur ». Respecte une demande explicite de ne montrer qu’une version. Pour une demande de captures seule, utilise les rendus à jour et signale les écarts sans modifier la carte.

- Dresse la liste des lieux demandés à partir des plans, des portes et des escaliers. Pour une ville entière, inclus l’extérieur, chaque bâtiment accessible, chaque étage et chaque aile à entrée indépendante. Pour une demande ciblée, limite la liste au périmètre demandé.
- Recoupe cette liste avec `--with-interiors` et vérifie chaque étage avec `--interior LIEU --floor ETAGE` si nécessaire. Si un plan réunit plusieurs salles, identifie chacune sur la comparaison ou présente des cadrages distincts. Ne déduis pas la liste des intérieurs des seuls résultats de l’atlas.

- Avant de dessiner la zone, conserve une capture de la zone d’origine. Utilise l’image fournie ou `./pokemaps-cli screenshot REGION --bounds X0,Y0,X1,Y1`. Note l’édition et les limites du cadrage. Si l’original est indisponible, signale-le.
- Avant de publier, compare toi-même le rendu compilé à la référence, zone par zone. Vérifie les positions relatives des bâtiments, les portes, les chemins, les clôtures, la forme des berges, les arbres et les sorties. Repère les éléments ajoutés ou manquants. Vérifie à pied les détours et les boucles autour des obstacles.
- Corrige chaque écart dans le plan ou le générateur. Conserve les adaptations approuvées et les conventions documentées. Supprime les autres ajouts sans équivalent dans la référence. Relance `check` et `build`, ouvre le nouveau rendu et recommence la comparaison après chaque correction. Une compilation réussie ne valide pas la ressemblance.
- Répète ce cycle jusqu’à résolution des écarts corrigeables. Documente les différences restantes, leur cause et leur incidence sur les déplacements. Si la référence est ambiguë, signale l’incertitude.
- Après la dernière modification, recompile les plans et conserve la vue de dessus `ZONE/map.png` de la zone réimplémentée. Pour une référence en perspective, ajoute une capture en jeu depuis le même point de vue.
- Enregistre les deux PNG sous `build-atlas/<zone>/` avec des noms distincts. Garde le nord en haut, les mêmes repères et un cadrage comparable. Préserve les proportions et indique toute différence d’échelle.
- Présente les deux images côte à côte dans la réponse, avec l’édition d’origine à gauche et la version Kenon à droite. Ajoute les liens vers les PNG en pleine résolution et relève les principaux écarts visibles.
- Pour chaque intérieur, nomme le bâtiment et l’étage. Compare les portes, escaliers, cloisons, meubles, objets exposés et passages. Recadre les marges vides. Si le rendu de dessus masque un élément, ajoute une capture en jeu qui le montre. Si l’utilisateur demande des captures en jeu, inclus-les pour chaque lieu demandé.
- Si la référence d’un lieu manque, affiche quand même sa vue Kenon avec la mention « Référence indisponible » et indique la source consultée. Ne substitue pas un autre bâtiment. Une adaptation documentée reste à montrer.
- **Avant l’envoi**, pointe chaque lieu de la liste dans la réponse. Il doit avoir soit sa paire visible, soit sa vue Kenon avec le motif précis de l’absence de référence. Vérifie que les images et les liens s’ouvrent. Une seule paire extérieure, une galerie Kenon seule ou une archive ZIP seule ne remplit pas ce contrôle.
