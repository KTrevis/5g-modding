# Bibliothèque 3D de HeartGold japonais

L'import crée `hgss/3d/index.json` dans le dossier `heartgold/ipkj-v1/HGSS`.
Les chemins du catalogue sont aussi les chemins des fichiers dans le système
virtuel d'Eidos. La clé est `hgss/3d/<archive>/<membre>.<format>`. Pour un
fichier NitroFS autonome, le membre vaut 0. Les alias ont chacun leur clé.
Les numéros de planches du catalogue visuel ne servent jamais d'identifiant.

Les 4 132 conteneurs de l'inventaire IPKJ représentent 41 440 152 octets
avant l'index. Ils comprennent 2 226 modèles NSBMD, 1 157 banques NSBTX
et 749 fichiers d'animation NSBCA, NSBTP, NSBTA, NSBMA et NSBVA.
Les textures internes des modèles restent dans leurs blocs TEX0.
`textures` indique le nombre d'entrées de ce bloc.
Le convertisseur isole les conteneurs inclus dans les terrains et décompresse
les 34 membres LZ11. Il garde les autres données au format Nitro natif.

## Références dans un plan Kenon

Le compilateur lit les mêmes membres dans `extract/heartgold/raw`. La variable
`KENON_HGSS_RAW` permet de choisir une autre extraction IPKJ.
Les retouches Kanto déjà inscrites dans Kenon gardent la priorité.

- Pour un bâtiment de `a/0/4/0`, utiliser le champ `model` du catalogue dans
  `props[].model`. Il vaut 49 152 plus le numéro de membre.
- Pour un meuble de `a/1/4/8`, la base vaut 53 248. Au total, 558 modèles ont
  des textures intégrées. Les quatre autres restent accessibles comme fichiers.
- Pour une texture de terrain de `a/0/4/4`, ajouter le numéro de texture sur
  trois chiffres au champ `terrain`. Par exemple, `hg003_022` sélectionne
  l'entrée 22 de la banque 3. Ces identifiants fonctionnent dans les cellules
  de terrain ordinaires. Les surfaces 3D spéciales de Kenon gardent leurs
  propres matériaux.
- Pour animer un modèle placé dans le plan, utiliser le champ facultatif
  `"hgss_animations": {"53447": [192, 193, 194]}`. Chaque valeur désigne un
  membre de `a/1/0/6`. La boucle accepte un NSBTA, un NSBTP et un NSBCA au
  maximum. Choisir des clips adaptés au squelette et aux matériaux du modèle.
  La configuration s'applique à toutes les occurrences du modèle qui partagent
  le même pack. Deux configurations contradictoires échouent à la compilation.
  Les animations d'ouverture des portes restent indépendantes.

Un conteneur disponible dans la bibliothèque ne devient pas automatiquement
un objet de terrain. En particulier, les modèles de cinématique, les
animations de couleur et de visibilité restent des fichiers Nitro.
Le modèle intégré à une map est une copie compilée. Pour modifier cette
copie, reconstruire le pack avec Kenon et publier le correctif du pack via
la [procédure des maps](../../updates/README.md#modifier-un-modèle-heartgold-déjà-importé).
Un correctif du seul chemin virtuel concerne les lecteurs directs de ce fichier.

## Vérification hors ligne

Depuis la racine du dépôt avec les ressources locales disponibles :

```sh
./game-assets prepare
python3 scenario/heartgold/test_nitro3d.py
cargo test --locked --manifest-path kenon/Cargo.toml -p kenon-core --bin kenon-map nitro3d_portable_library -- --ignored
```
