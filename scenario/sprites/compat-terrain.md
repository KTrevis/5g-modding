# Compatibilité des sprites de terrain avec Kenon

[Inventaire](README.md) · [Codes de Noir](bw.md) · [PNJ de fans](fans-terrain.md) · [Olga et Agatha](fans-conseil.md)

**Les trois planches déjà fournies produisent les textures du mod à l’octet près.** Cette vérification couvre l’import des PNG de terrain par `kenon-map`. Aucune nouvelle planche de fan au style DS n’a été validée. Le joueur conserve ses sprites natifs 5G.

## Résultats sur les fichiers du projet

| Planche | Dimensions en pixels | Code / membre du mod | Poses distinctes sur 12 | Hauteur visible par pose | Couleurs BGR555 opaques |
| --- | --- | --- | ---: | --- | ---: |
| [Chen](../../maps/plans/prof-chen.png) | 256 × 256 | 203 / 766 | 12 | 25 px | 15 |
| [Blue](../../maps/plans/rival-blue.png) | 191 × 254 | 202 / 765 | 12 | 27 à 29 px | 13 |
| [Vélo de décor](../../maps/plans/velo.png) | 256 × 256 | 196 / 764 | 1 | 17 px | 7 |

- Les 36 poses ont du contenu visible. Aucun pixel extrait ne présente de transparence partielle. Les hauteurs mesurent l’intervalle entre les première et dernière lignes opaques après découpe. Elles ne fixent pas une taille obligatoire pour les futurs PNJ.
- Le vélo répète une image statique. Il s’agit du décor d’Azuria, indépendant des déplacements du joueur.
- Le contrôle ponctuel a exécuté en mémoire les fonctions de découpe du compilateur et [`build_texture`](../../kenon/core/src/characters.rs) avec le membre 766 comme modèle de structure. Les trois résultats coïncident avec les [membres 764 à 766 du mod](../../mods/kanto/a/0/4/9). La [table du mod](../../mods/kanto/a/0/4/8/0) pointe sur les bons membres. Ce contrôle ne teste ni le rendu dans Noir ni les animations à l’écran.

## Ce que l’importeur accepte

- Le champ `sheet` du plan désigne un nom de fichier local avec extension `.png`. Un même code doit garder la même planche dans tous les plans. Le [lecteur PNG](../../kenon/core/src/import.rs) développe les palettes et lit les composantes sur huit bits.
- Le [découpage standard](../../kenon/core/src/bin/kenon-map/packs.rs) attend 256 × 256 px, avec quatre lignes de quatre cellules de 64 × 64 px. Les lignes correspondent à la face, la gauche, la droite et le dos. Le lecteur retient les colonnes 1, 2 et 4. Il prélève les pixels pairs sur 31 lignes et décale le résultat d’un pixel vers le bas. La dernière paire de lignes de chaque cellule est ignorée. La couleur blanche reste visible si son alpha le permet.
- Le format 191 × 254 px suit un traitement propre à Blue. Le compilateur lit douze cellules de 24 × 34 px dans le coin supérieur gauche, supprime le blanc pur et aligne les pieds. Une planche différente de même taille risque une découpe incorrecte.
- Des PNG synthétiques de 80 × 80, 96 × 128, 128 × 128 et 192 × 256 px ont tous été rejetés par `walking_frames`. L’étiquette « RPG Maker » ou « style 4G » ne garantit donc pas la compatibilité. Les [portraits de combat](combats.md) suivent un autre circuit.
- En sortie, le modèle terrain 180 attend douze poses de 32 × 32 px. Chaque direction comporte une pose au repos et deux pas. Le [codeur](../../kenon/core/src/characters.rs) partage quinze couleurs visibles entre les douze poses et réserve l’index zéro à la transparence. Il rend transparents les pixels dont l’alpha est inférieur à 128. Au-delà de quinze couleurs BGR555, il réduit la palette.
- Le contrôle du code de personnage reste distinct de la lecture du PNG. Le compilateur vérifie le code, la ligne de la table et le type de dessin. Les enregistrements sans dessin peuvent aussi servir de variables d’événement.

## Tests du dépôt

Depuis la racine du dépôt, avec les dépendances Rust en cache, les deux commandes suivantes ont réussi.

```sh
cargo test --locked --offline --manifest-path kenon/Cargo.toml -p kenon-core --bin kenon-map packs::tests::
cargo test --locked --offline --manifest-path kenon/Cargo.toml -p kenon-core --lib characters::tests::
```

- Quatre tests de packs ont réussi, dont deux pour les planches de Chen et Blue. Le test d’intégration de bâtiments et de sols est ignoré par défaut.
- Les deux tests de palette ont réussi.
- Les mesures des trois fichiers et les quatre essais de rejet ci-dessus ont utilisé un banc temporaire séparé. Les commandes du dépôt ne rejouent pas ces contrôles supplémentaires.
