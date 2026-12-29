# Inventaire et reconstruction depuis HeartGold japonais

## Premier lancement et cache partagé

### Joueurs

Le [lanceur Eidos](../../eidos/launcher/src-tauri/src/heartgold.rs) vérifie
les mods actifs du profil avant de lancer le jeu. Si Kanto manque de ressources
et que le cache est absent ou invalide, choisir une ROM HeartGold japonaise
non modifiée au format `.nds`. Seule la révision IPKJ dont l’empreinte est
déclarée dans [source.py](source.py) est acceptée. Noir et Blanc conservent
leur import habituel. Le lancement direct du moteur contourne cette étape.

Le [convertisseur](player.py) livré avec le lanceur fonctionne hors ligne.
It does not retain the ROM. The launcher checks [582 direct outputs](../../eidos/launcher/src-tauri/src/heartgold.sha256)
and [141 Kenon outputs](packs.sha256) before publishing the cache under
`launcher/heartgold-ipkj-v1` in the Eidos data directory.
Il installe les fichiers manquants dans le mod.
Même si le profil est complet, il remplace les anciennes copies du dépôt
dont le chemin et le SHA-256 figurent ensemble dans [legacy.sha256](legacy.sha256).
Un second profil utilise le même cache. Une annulation ou une erreur empêche
le lancement. Les modifications locales sont conservées.

### Compilation du lanceur

Construire sur chaque plateforme cible depuis le dépôt complet. Cargo lance
[build-heartgold.py](../../eidos/launcher/build-heartgold.py) pour préparer
le convertisseur et Kenon pour Tauri. Cette étape utilise Python 3.10+ avec venv,
pip et PyInstaller. Le joueur n’installe aucune dépendance Python.
Pour tester avec une ROM locale depuis `eidos/launcher/src-tauri`, lancer
`DATA=/chemin/Noir.nds HEARTGOLD_JP=/chemin/HeartGold.nds cargo test --lib heartgold -- --include-ignored`.
Après modification des recettes, vérifier les nouvelles sorties avant
d’actualiser les empreintes. Exclure le manifeste sonore `sdat.txt` qui
appartient au mod.

### Version portable de Kanto pour Windows

Open `eidos.exe` in the extracted folder. Select two uncompressed `.nds`
files in either order. Use Black or White (EN, FR, DE, IT, ES) and Japanese
HeartGold (IPKJ). Cancelling the picker preserves completed imports.
Select **Play** once both imports finish. Saves stay in `profile/saves`.

Construire avec `./deploy build --platform windows`. La DLL utilise le même
extracteur C et le même convertisseur Rust que les autres plateformes.
Le joueur n’a besoin ni de Python ni de Kenon. Pour mettre à jour la DLL,
suivre le [guide de publication](../../updates/README.md).

Build the Kanto setup artwork with Node 22.2 or newer, `@resvg/resvg-js`
2.6.2 and the WASI SDK. Prepare the English Black and Japanese HGSS archives
first. The title generator reads the original layers in a/0/2/6 and a/0/4/6
and the English Black 2 cartridge. Keep the private art outside the repository.
The existing home screen is independent. Use `-` for a neutral, text-only build.

```sh
node updates/ui/launcher.cjs /path/to/Black2.nds ~/.config/kanto-deploy/ui
```

### Développement dans le dépôt

Le script macOS `./play` prépare aussi les sources de Kenon et les cartes.
Le premier import crée un environnement Python isolé et installe les
[dépendances](requirements.txt) avec pip. Il faut Python 3.10 ou plus et
un accès au registre Python à cette étape. Pour préparer une session cachée,
utiliser `HEARTGOLD_JP` ou fournir le fichier une fois en ligne de commande.

```sh
./game-assets prepare --rom /chemin/HeartGold.nds --black2 /path/to/Black2.nds
./game-assets catalog
./game-assets catalog --find cycle_bike
```

Kanto requires one cartridge from each pair. Black or White and Black 2
or White 2 support EN, FR, DE, IT and ES. Use Japanese HeartGold or SoulSilver
for the second slot. Local setup accepts a .nds or single-game ZIP for
`--black2`. The [trainer generator](../../updates/generators/pwt.c) reads
NitroFS file 418 and verifies eight members for each of the eleven animated
battle portraits. All target slots follow Black’s 760 original members. Local setup caches all NitroFS files by ID under
`extract/black2/raw/`. Later recipes can reuse the cache without the ROM. The publisher still uses the original
Japanese HeartGold reference to build conversion recipes.

Le cache se trouve dans `~/Library/Caches/kenon-assets`. La variable
`KENON_ASSET_CACHE` permet de choisir un autre emplacement. Le verrou
sérialise les créations concurrentes. Chaque worktree reçoit ses propres copies
des sorties ignorées. La commande migre les mêmes anciennes copies que le lanceur,
y compris les images de travail de `maps/plans` propres au dépôt. Les variantes locales sont conservées et listées dans
`extract/preserved.txt` si nécessaire. Pour rétablir une sortie, déplacer
la copie locale puis relancer `./game-assets prepare`. Un cache brut effacé
nécessite à nouveau la ROM. Aucune copie du fichier NDS n’est conservée.

- `extract/black/raw` pointe sur le répertoire de données Eidos ou `DATA`.
- `extract/heartgold/raw` contient les 511 fichiers NitroFS, dont les entrées
  sans nom sous `_unnamed`. Le fichier `files.json` associe numéro, chemin et taille.
- `extract/heartgold/kanto` conserve les résultats des recettes et le ZIP 3D
  généré depuis [library.tsv](library.tsv). Ses 3 490 ressources et son index
  sont compatibles avec les scripts historiques.
- `extract/black/catalog` et `extract/heartgold/catalog` contiennent les galeries.
  Ouvrir `index.html` hors ligne ou lire `index.json`. La recherche en ligne
  de commande renvoie un objet JSON par résultat avec le chemin de prévisualisation.

La génération des galeries est séparée du jeu et requiert Cargo. Les catégories
couvrent les modèles de décor, textures, planches de terrain, dresseurs, icônes
et animations. Les animations sont indexées par archive, membre et position,
sans lecture animée. Les planches PNG numérotées renvoient à l’indice local
dans le dossier. Pour les modèles, les dimensions sont en cases, dans l’ordre
largeur, profondeur et hauteur. Les images utilisent les pixels. Les identifiants
`kenon_candidate` sont calculés avant enregistrement dans le compilateur.
Les icônes indiquent les membres image et palette, pas le numéro de l’objet.
Les fichiers bruts restent disponibles même sans vignette.

## Vérification indépendante

Depuis la racine, dans un environnement virtuel Python :

```sh
python3 -m pip install -r assets/heartgold/requirements.txt
python3 assets/heartgold/rebuild.py /chemin/HeartGold.nds
python3 assets/heartgold/rebuild.py /chemin/HeartGold.nds --output build-hg
```

Sans option, la commande reconstruit dans un dossier temporaire, compare la liste
des sorties et vérifie leur contenu avec les fichiers de travail. Avec
`--output`, elle crée un nouveau dossier et refuse d’écraser un dossier existant.
Elle utilise les scripts du dépôt, les tables ci-dessous, les correctifs et le
manifeste texte du mod. Elle ne lit ni le ZIP de modèles ni les PNG de référence
pour produire les sorties.

## HGSS reconstruction inventory

| Nombre | Ressources | Reproduction |
| ---: | --- | --- |
| 151 | Modèles, textures et animations inchangés | Extraction directe aux positions de [models.tsv](models.tsv). |
| 36 | Façades et portes retouchées | Correctifs binaires appliqués aux originaux japonais. |
| 9 | Route 17 | Découpage des blocs 176 à 179 en moitiés est et ouest, adaptation du relief et de l’eau, sélection des textures de la banque 16. [Scripts](../models/hgss/cycling/) |
| 18 | Rues | [Découpes et corrections de palette](streets/recipes.json) des textures de `a/0/4/4`. |
| 1 | Carte Dresseur | Les huit portraits du fichier `kanto.leaders` proviennent des bandeaux VS. |
| 57 | Sols, murs et tapis | Extraction de `a/0/4/4`, cadrage, redimensionnement et répétition selon le [générateur Kenon](../../kenon/core/src/bin/kenon-map/hgss/room/extract.py). |
| 14 | Planches de PNJ | [Membres et décalages](sprites.tsv) de `a/0/8/1`. Conversion de la palette et réorganisation des 12 poses. Le capitaine remonte de 1 px, le client du casino se décale de 2 px à droite et de 1 px vers le haut, Peter de 1 px à gauche. Comparaison RGBA hors couleur des pixels transparents. |
| 5 | Planches particulières de PNJ | Pierre, Ondine, Blue, Chen et Major Bob. [Formats et ordre des poses](walking.py) |
| 1 | Vélo de décor | Texture rouge `c_bike01` du modèle `cycle_bike01`, membre 83 de `a/1/4/8`. |
| 4 | Additional walking sprites | Red, Archer, Ariana and Petrel. |
| 82 | Battle portraits | Nine sets of eight members plus five animation files each for Lorelei and Agatha. |
| 28 | VS banners | Eleven individual trainers, two Team Rocket emblems and the executives’ composite portrait, each with a palette. |
| 440 | Bibliothèque sonore | 362 séquences et leurs banques et échantillons. [Catalogue](../music/hgss.csv) |
| 3 | Laboratoire de Chen | Doubles de la séquence 1103, de la banque 700 et des échantillons 700. |
| 24 | [Machines à sous](../casino/README.md) | 3 modules Lua, 15 séquences et 3 paires banque/échantillons. |
| 2 | Métadonnées | Catalogue musical et manifeste sonore du mod dont la section casino est régénérée. |

Le passage de la source FR à JP change les séquences 1085, 1103 et 1174.
Les séquences 1070 et 1071 utilisent la banque 702 au lieu de 731.
Les numéros de lecture du mod restent inchangés.

## Personnages et combat

Le périmètre couvre les personnages utilisés par Kanto. Les planches de
référence non utilisées ne sont pas reconstruites. La comparaison porte sur
les cellules lues par Kenon. Elle ignore les marges, crédits et dessins annexes
des planches composites. Les portraits et bandeaux sont générés séparément.

- Les 12 poses de Pierre, Ondine et Blue sont recadrées dans les zones que
  Kenon recentre ensuite sur les pieds. Les deux pixels verts ajoutés aux
  pas d’Ondine sont conservés. Chen utilise les colonnes 1, 2 et 4 à échelle double.
- Le fichier de Major Bob fourni contient 2 904 couleurs RGBA. La reconstruction
  utilise directement les 16 entrées de palette du membre 162. Le contrôle
  vérifie l’empreinte RGBA de cette version propre. Elle diffère de la planche
  de référence, conservée dans le dépôt.
- [portraits.tsv](portraits.tsv) lists HGSS source members, destinations, offsets,
  palette indices and BGR555 adjustments. [The converter](portraits.py) reads
  battle poses from `a/0/5/8` and VS banners from `a/1/0/9`. It reverses the two
  blocks for Giovanni’s banner. Verification compares decompressed LZ11 data.
  [PWT battle portraits](../sprites/compat-battle.md#kanto-battle-portraits) use
  a separate import. The HGSS catalog still indexes the original poses.
- Les portraits et bandeaux ont leurs propres numéros, après les 760 membres de
  `a/0/7/2` et les 44 de `a/1/8/0`. Ne jamais remplacer ceux de Noir. Le mod
  les associe à ses [classes de dresseurs](../../eidos/docs/game-tables.md#trainer_classestxt).
  [obsolete.sha256](obsolete.sha256) liste les copies que les anciennes versions
  plaçaient sur les dresseurs de Noir. `./game-assets` et le lanceur les retirent.
- Le portrait de Chen vient des membres 10 et 11 de `a/1/2/0`, son dessin dans
  l’introduction. Les pixels sont conservés et l’animation l’affiche à 66 %.
- Les créations externes de Lorelei et Agatha restent intactes, y compris
  les portraits et bandeaux. Voir les [crédits et conditions](../sprites/README.md#elite-four).
- Le [vélo d’Azuria](../../maps/plans/bike.png) reprend la texture intégrée au
  modèle de la boutique HGSS. Le générateur centre le dessin, aligne les roues
  sur la ligne 30 et répète la pose sur la planche de 256 × 256 pixels.
  Kenon conserve le code 196 et le membre 767 pour les sept vélos du magasin
  et les trois vélos de rue. Le vélo du joueur reste inchangé.

## Retouches 3D

Chaque ligne de [models.tsv](models.tsv) indique la sortie, le NARC source,
le membre, la position, la taille et les empreintes SHA-256 avant et après
traitement. Les 36 fichiers de [patches](patches/) ne contiennent que les
différences BSDIFF. Une source ou une sortie inattendue interrompt la génération.

- Les variantes 1015, 1280 et 1288 partent respectivement de 15, 280 et 288.
- Les portes 16 et 220 ont deux battants. Le musée 293 a une nouvelle entrée.
  Les [portes](../models/hgss/gym_doors.py) et le [musée](../models/hgss/pewter_museum.py)
  ont aussi des générateurs historiques.
- Les autres changements comprennent les matériaux des fenêtres, les échelles,
  les murs et la géométrie des façades. Voir le [détail par ville](../models/hgss/README.md).
- Les deux animations `door_pc_op` et `door_pc_cl` viennent de Noir et restent
  hors du lot HGSS. Le script des portes les relit dans le pack 32.

Pour conserver une nouvelle retouche, extraire le segment source indiqué dans la
table, vérifier son empreinte et générer `bsdiff4.diff(source, sortie)` à partir
des deux suites d’octets. Enregistrer le résultat sous `patches/<nom>.bsdiff`,
indiquer `bsdiff` et mettre à jour l’empreinte de sortie. Relancer la vérification
complète avec la ROM. Le test d’inventaire seul ne valide pas l’application des
correctifs.

## Compilation des cartes

Le [compilateur](packs.py) lit les plans du dépôt et utilise la ROM Noir ou
Blanc choisie dans Eidos. Pour le développement, `DATA` indique cette ROM ou
son extraction. Le binaire Kenon lit les modèles et les textures produits
par la conversion dans `KENON_ROM_ASSETS`. Sans cette variable il consulte
le worktree. The [manifest](packs.sha256) lists 141 outputs, including 84 map
blocks, 8 texture banks for maps, 8 building packs and their 8 texture banks,
member 29 of `a/0/6/9` and 32 sprites.
Les emplacements 779 et 780 restent réservés aux
créations externes de PurpleZaffre. Le sprite 764 utilise la planche IPKJ
de Major Bob à la place de l’ancienne capture bruitée.

Pour modifier ces ressources, mettre à jour les plans ou les recettes puis
compiler dans un répertoire neuf avec `./kenon-map compile maps/plans SORTIE`.
Comparer les fichiers dans `SORTIE/mod`, puis publier avec `./kenon-map sync`.
Les commandes `sync`, `watch` et `dev` actualisent les empreintes de
`packs.sha256` à chaque publication de Kanto. Si un fichier déclaré manque,
la publication s’arrête. Versionner `packs.sha256` avec `kenon-map.json`.
The manifest describes the base that players have already imported. A new or
changed HGSS resource goes through a [WebAssembly program](../../updates/README.md#génération-des-ressources-sur-le-client)
and `.gitignore`. Publishing then keeps the distributed hash in `packs.sha256`.
The Champion's room works this way, with block `a/0/0/8/1560` and bank
`a/0/1/4/284`. `./game-assets prepare` installs these versions for local play
and keeps the base in the cache.
Les retouches du joueur sont conservées.

Les [index historiques de sprites](../sprites/hgss/README.md) conservent
les crédits. Les PNG se consultent dans les catalogues locaux. Le ZIP mixte
de PurpleZaffre reste local. Les [autres sons](../music/README.md) et les
illustrations externes ont leurs propres conditions de réutilisation.
