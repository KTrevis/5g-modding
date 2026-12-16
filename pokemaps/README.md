# Atlas local

Ouvrir index.html dans un navigateur. Sur macOS, double-cliquer sur pokemaps.command à la racine du dépôt.

- Choisir une carte dans le menu. Unys s’affiche par défaut.
- Utiliser la molette, les boutons + et − ou deux doigts pour zoomer.
- Faire glisser la carte pour se déplacer. « Vue entière » rétablit le cadrage.
- Sur les 10 cartes compatibles, cliquer sur une flèche pour entrer ou choisir un lieu dans « Intérieurs ». Les nombres regroupent les entrées proches. Cliquer pour zoomer ou choisir un lieu si plusieurs entrées se superposent.
- Choisir une salle ou un étage dans le second menu. Utiliser « ← Carte » ou Échap pour revenir. La case « Entrées » masque les repères.
- Ajouter la page aux favoris pour retrouver la région sélectionnée.

La visionneuse affiche les fonds des 17 cartes du [catalogue PokéMaps](https://pokemaps.net/maps). Les noms des intérieurs restent en anglais. Les interactions avec les objets, les rencontres et les fiches du site ne sont pas incluses. Les plans disponibles varient selon le jeu. Les Terres Sauvages de Galar sont un plan annexe attribué à Desperative (MMD port, © Nintendo / Creatures / GAME FREAK). Les images restent la propriété de leurs auteurs.

## Reconstruction après un clone Git

Le dossier atlas est local et ignoré par Git. Depuis ce répertoire, exécuter `uv run import_maps.py` avec une connexion Internet. Le lanceur macOS le fait automatiquement si le catalogue manque. Le script réutilise les images présentes. Pour refaire un import complet, renommer le dossier atlas au préalable. Le format des index publics de PokéMaps peut changer.

## CLI pour agents

Depuis la racine, utiliser `./pokemaps-cli` avec uv. Après le premier chargement de Pillow et de l’atlas, les commandes fonctionnent avec `UV_OFFLINE=1`. Elles lisent les fichiers locaux sans ouvrir le navigateur. Dans un worktree sans dossier atlas local, le lanceur utilise celui du dépôt principal. Dans une archive décompressée, remplacer `./pokemaps-cli` par `uv run cli.py`.

```sh
./pokemaps-cli regions
./pokemaps-cli info gen3-kanto
./pokemaps-cli screenshot gen3-kanto --overview --out build-atlas/vue
./pokemaps-cli interiors gen3-kanto --bounds 1000,4100,1500,4600
./pokemaps-cli screenshot gen3-kanto --bounds 1000,4100,1500,4600 --grid 16 --with-interiors --out build-atlas/zone
./pokemaps-cli screenshot gen3-kanto --interior pallet-town-story-homes --floor players-house-1f
```

- Chaque commande renvoie du JSON sur stdout. Une erreur donne un code non nul. Pour une capture, ouvrir le chemin absolu `image`. Le fichier `manifest.json` reprend le résultat. Sans `--out`, le CLI crée un dossier temporaire. Réutiliser un dossier remplace les fichiers du même nom.
- Les bornes `x0,y0,x1,y1` sont en pixels natifs depuis le coin supérieur gauche, droite et bas exclus. La largeur vaut x1 − x0. Les axes vont vers la droite et le bas. Sur un étage, l’origine est celle de son propre plan.
- `--overview` limite le grand côté à 1 600 pixels. Pour passer de l’aperçu à la carte, appliquer à chaque axe la formule `début + pixel × (fin − début) / taille_image`. Une capture native est limitée à 32 millions de pixels. Découper les grandes zones.
- `--grid N` ajoute une copie avec une ligne tous les N pixels depuis l’origine absolue. La valeur de N est à choisir. `tile_px` et `tile_grid` décrivent le stockage des images. Ils ne donnent pas le pas de déplacement dans le jeu.
- `anchor` indique le repère du lieu en pixels absolus arrondis. `offset` indique sa position dans le rectangle avant réduction. Un lieu peut regrouper plusieurs portes. Un tableau vide signifie qu’aucun repère n’est indexé dans la zone.
- `--with-interiors` ajoute les aperçus des salles sous `interiors/<lieu>/<étage>.png`. Pour une résolution native, employer `--interior` et `--floor` avec les identifiants retournés. Sans étage, le CLI choisit le premier plan disponible.
- Pour tester sans atlas, lancer `uv run --with pillow python -m unittest discover -s pokemaps`.
