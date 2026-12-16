# Projet Kenon de Kanto

Ouvre [mods/kanto](../mods/kanto) dans Kenon pour accéder à toutes les cartes du projet. Dans **Overworld map**, sélectionne **Kanto** puis clique sur **Bourg Palette**, **Route 1** ou **Jadielle**. Le bouton **Unova** affiche la région d’origine. Le sélecteur de carte permet de passer entre les zones ajoutées dès que le projet en contient plusieurs.

## Jouer à Kanto

- Lance `./play` depuis la racine avec la version Eidos de ce dépôt compilée dans `eidos/build-play/run/host`. La variable `GAME` permet de choisir un autre exécutable compatible.
- Le lanceur utilise un profil séparé dans `profiles/play`. Choisis une nouvelle partie pour commencer à Bourg Palette après l’introduction. **Continuer** conserve la position enregistrée.
- Dans l’interface à un écran, ouvre **Map** sur la barre du haut. Clique sur la région ou utilise les boutons L et R. Les flèches haut et bas déplacent la carte. La carte du sac permet aussi de changer de région. Vol conserve ses destinations d’origine.
- La carte régionale sert à consulter la région. Seules les zones déjà construites sont jouables. Le mod ne fournit pas de scénario de départ ni de Pokémon de départ.

## Jadielle

La [ville](plans/jadielle.json), zone 434, prolonge la Route 1 vers le nord. L’allée sud longe le Centre Pokémon. À l’ouest, on peut faire le tour du bosquet au nord de l’étang carré. Les chemins nord et ouest s’arrêtent à la lisière.

Le raccord occupe les colonnes 14 à 17. La Route 1 commence désormais à Z = 32 et Bourg Palette à Z = 96 dans la matrice commune. Une sauvegarde antérieure peut placer le joueur 32 cases trop au nord.

### Intérieurs de Jadielle

Les cinq portes ramènent au même bâtiment lorsqu’on sort par le sud.

- La [maison nord](plans/jadielle-maison-nord.json), zone 435, se trouve à gauche de l’arène. L’[école](plans/jadielle-ecole.json), zone 436, occupe le bâtiment juste au sud.
- La [maison est](plans/jadielle-maison-est.json), zone 437, remplace la boutique indépendante. Le comptoir de vente se trouve dans le Centre Pokémon, comme dans la 5G.
- L’[arène](plans/jadielle-arene.json), zone 438, propose un parcours à pied entre les murets jusqu’au tapis au nord-ouest. Les personnages des maisons, de l’école et de l’arène sont décoratifs. Les flèches et les dalles jaunes sont visibles au sol. Le déplacement automatique, les combats et le badge ne sont pas implémentés.
- Le [Centre Pokémon](plans/jadielle-centre.json), zone 439, réutilise le bloc 489 et les scripts de la zone 1 de Noir et Blanc. Le compilateur conserve les événements du Centre et redirige sa sortie vers Jadielle. Pour une autre ville, garde `"pokemon_center": true`, le bloc 489 et la sortie de largeur 3 en [6, 19]. Change la zone, le nom et les deux destinations de passage. Ce bloc est partagé avec le jeu d’origine.

## Intérieurs de Bourg Palette

- La porte de gauche mène à la [maison du joueur](plans/maison-joueur.json), zone 430. Marche vers la droite contre l’escalier du fond pour rejoindre la [chambre](plans/chambre-joueur.json), zone 431. À l’étage, marche vers la gauche pour redescendre.
- La porte de droite mène à la [maison du rival](plans/maison-rival.json), zone 432. Dans les deux maisons, marche vers le sud au centre du paillasson rouge pour sortir.
- Le bâtiment au toit orange mène au [laboratoire du Prof. Chen](plans/laboratoire-chen.json), zone 433. L’allée centrale relie le paillasson à la table des trois Poké Balls. Les personnages et le matériel sont décoratifs.

### Créer un intérieur

- Pour afficher une dalle dans une pièce, ajoute dans `room.panels` une entrée comme `{"at": [11, 3], "kind": "right"}`. Les motifs disponibles sont `up`, `down`, `left`, `right` et `stop`. Ces motifs laissent la case praticable.
- Pour tracer des murets, ajoute `partitions` dans `room` comme dans [l’arène](plans/jadielle-arene.json). Les rectangles de `bounds` utilisent les coordonnées locales `[x, z, largeur, profondeur]`. Les rectangles peuvent se chevaucher pour former des angles. Le compilateur bloque les cases couvertes et ne dessine que les faces exposées. Les textures `side`, `trim` et `cap` habillent la façade, la bordure et le dessus.

- Pour créer une pièce, utilise `room` à la place de `rows` dans un plan à un seul bloc, sans raccord nord. `bounds` et `rug` donnent les rectangles du sol et du tapis au format `[x, z, largeur, profondeur]`. Les murs suivent les bords nord, ouest et est du sol. Le côté sud reste ouvert pour la caméra. Le mur du fond se situe 0,625 case derrière la première rangée pour laisser le personnage visible. Les meubles de cette rangée peuvent occuper cet espace en conservant leurs collisions. Les textures `floor`, `wall` et `carpet` désignent le sol, le mur et le tapis. Pour une pièce sans tapis, omets ensemble `rug` et `carpet`.
- Dans `props`, `"passable": true` conserve les collisions du sol sous un objet. Les entrées de `npcs` indiquent le numéro de sprite et la case locale du personnage immobile. Pour poser un sprite sur un meuble bloquant, renseigne `elevation` en cases. Aucun dialogue n’est associé à ces personnages.
- Le Prof. Chen utilise la [planche fournie](https://img.xooimage.com/files47/7/0/d/prof-chen-1dab414.png), conservée dans [plans/prof-chen.png](plans/prof-chen.png). Le champ `sheet` désigne un PNG placé à côté du plan. Pour Chen, la planche transparente mesure 256 × 256 pixels. Les quatre lignes correspondent aux vues de face, de gauche, de droite et de dos. Le compilateur utilise les colonnes 1, 2 et 4 de chaque ligne et ajoute une texture au jeu. Le code 203 était libre sur la version Noir/Blanc testée.
- Le rival du laboratoire utilise la [planche de Blue extraite par ChrisX698](plans/rival-blue.png), code 202. Le compilateur lit les douze poses en haut à gauche du PNG de 191 × 254 pixels et rend le fond blanc transparent. Le fichier source conserve les illustrations de combat et le crédit.
- Dans `warps`, `at` donne la case locale et `to` contient le numéro de zone et l’indice du passage de retour, compté depuis zéro. Associe une porte bloquée (`door`) à une sortie libre (`exit`), ou une montée (`up`) à une descente (`down`). Pour une sortie sur plusieurs cases, indique la case de gauche dans `at` et la largeur dans `width`. Les deux escaliers occupent des cases bloquées. Vérifie les deux sens avec `./kenon-map check maps/plans`.

## Modifier la région

- `mods/kanto/new-game.txt` contient le numéro de la zone de départ. Le champ `spawn` de son plan fixe les coordonnées. Supprime ce fichier pour retrouver le départ d’origine.
- `mods/kanto/kanto.txt` contient une ligne par repère, au format `zone x y nom`. Les coordonnées sont en pixels depuis le coin supérieur gauche du fond de 256 × 168 pixels.
- `node maps/kanto.mjs` dessine les routes et les repères sur `maps/kanto-terrain.rgba` et génère `mods/kanto/kanto.rgba` et `mods/kanto/kanto.txt`. Kenon et Eidos lisent le même fichier. Rouvre le projet ou relance le jeu après une modification manuelle du fond.
- Le CLI préserve ces trois fichiers pendant la synchronisation. La commande `build` les inclut dans le mod exporté et crée un aperçu `kanto.png`.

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

Dans le plan de Bourg Palette, `"north": 429` place la Route 1 au nord. Cette seule déclaration permet le passage dans les deux sens. Les deux côtés doivent avoir au moins une case libre sur la même colonne. Le chemin actuel occupe les colonnes 16 et 17, en comptant depuis zéro.

Le champ facultatif `north_approach` de Bourg Palette décrit huit lignes de raccord. À la compilation, elles occupent la marge sud entièrement bloquée de la Route 1. Le CLI refuse de remplacer une case accessible, un objet ou un arbre à cheval sur la limite. Le plan source de la Route 1 reste intact. Ces huit lignes appartiennent au bloc de la Route 1 dans Kenon et dans le jeu.

Le CLI construit une matrice commune et conserve les coordonnées locales pour les objets et le départ de chaque plan. Les coordonnées de jeu tiennent compte de `origin_z` dans [zones.json](zones.json). Utilise `./kenon-map check maps/plans` pour valider les liaisons. Une chaîne nord-sud peut contenir jusqu’à 30 blocs.

## Aperçus et export

```sh
./kenon-map render mods/kanto 428 bourg-palette.png
./kenon-map build maps/plans build-kanto
```

`render` produit une vue de dessus de la zone sélectionnée dans le projet existant. `build` compile les plans dans un dossier neuf avec un seul mod et un répertoire d’aperçus par zone. Les vues de Bourg Palette se trouvent dans `build-kanto/428/`. Pour tester une zone dans Eidos, charge le mod avec une sauvegarde de test et utilise son champ `debug_warp` comme variable `EIDOS_DEBUG_WARP`.

## Format du plan

[Bourg Palette](plans/bourg-palette.json) occupe un bloc de 32 × 32 cases. La [Route 1](plans/route-1.json) occupe deux blocs superposés de 32 × 32 cases. La liste `chunks` contient leurs identifiants uniques du nord au sud. Garde ces numéros stables. Chaque bloc correspond à 32 lignes de 32 cases dans `rows`. Les coordonnées commencent à zéro au nord-ouest. X augmente vers la droite et Z vers le bas.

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
| `path_ledge` | Rebord sur un chemin | Saut vers le sud |
| `water` | Eau avec berges automatiques | Bloquée |
| `fence` | Clôture horizontale | Bloquée |
| `tree` | Coin supérieur gauche d’un arbre de 2 × 2 cases | Bloc entier |
| `blocked` | Herbe avec obstacle invisible | Bloquée |

`spawn` contient la case de départ [x, z]. Pour chaque objet de `props`, indique son modèle, son centre `at` en cases et son rectangle bloqué `bounds` sous la forme [x, z, largeur, profondeur]. Le champ facultatif `rotation` utilise des degrés. `elevation` règle la hauteur du modèle au-dessus du sol en cases. Ajuste le rectangle si tu tournes le modèle. Le contrôle porte sur les rectangles déclarés, sans tester les volumes des toits.

Les cases `water` forment une surface continue sous le niveau du sol. Le CLI ajoute une berge rocheuse au contact de la terre. Pour prolonger un canal vers un autre bloc, trace l’eau jusqu’au bord de la grille. Le CLI laisse cette extrémité ouverte.

## Limites

Le maillage des cartes extérieures utilise les emplacements de matériaux du bloc modèle de la 5G. Les rebords autorisent un saut sans modifier la hauteur du terrain voisin. Les hautes herbes ne définissent pas de table de rencontres. Les bâtiments sans passage restent décoratifs. Le CLI ne crée pas encore de liaisons continues est-ouest.
