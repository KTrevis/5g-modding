# Sprites HGSS fournis pour Kanto

Les fichiers de cette bibliothèque proviennent de l’archive `hgss-terrain-combat.zip` fournie par l’utilisateur. Ils conservent leurs noms, leurs palettes et leurs dimensions. Le jeu ne les charge pas automatiquement.

| Usage | Catalogue | Format | Extraction |
| --- | --- | --- | --- |
| Terrain | [Galerie locale](terrain/index.html) · [Aperçu](terrain/apercu.png) · [Index CSV](terrain/index.csv) | 80 PNG de 96 × 128 px, 12 poses de 32 × 32 px par fichier | [Dragoon](terrain/LISEZ-MOI.txt) |
| Combat | [Index CSV](combat/index.csv) | 193 PNG de 80 × 80 px, variantes et poses inutilisées comprises | [MufasaKong](combat/LISEZ-MOI.txt) |

Les chemins des CSV partent du dossier de chaque index. Les crédits sont facultatifs selon les notices fournies. Dragoon souhaite être crédité. Les autres conditions de redistribution ne sont pas précisées.

## Personnages de Céladopole et sbires

| Personnage | Terrain | Combat de face |
| --- | --- | --- |
| Sbire Rocket homme | [55](terrain/sprites/55-rocket-homme.png) | [Portrait](combat/team-rocket/rocket-homme.png) |
| Sbire Rocket femme | [54](terrain/sprites/54-rocket-femme.png) | [Portrait](combat/team-rocket/rocket-femme.png) |
| Erika | [46](terrain/sprites/46-erika.png) | [Pose 1](combat/kanto/erika-1.png) · [2](combat/kanto/erika-2.png) · [3](combat/kanto/erika-3.png) |
| Giovanni | [75](terrain/sprites/75-giovanni.png) | [Pose 1](combat/team-rocket/giovanni-1.png) · [2](combat/team-rocket/giovanni-2.png) · [3](combat/team-rocket/giovanni-3.png) |

## Intégration dans le mod

- Conserver les originaux ici. Pour un PNJ, copier la planche choisie dans [les plans](../../../maps/plans/) et suivre le [guide terrain](../compat-terrain.md). Pour un personnage placé par Lua, utiliser `actor_sheets`.
- Les numéros des fichiers désignent les positions sur la planche. Par exemple, Erika porte le numéro 46 dans cette galerie et le code 142 dans le mod. Certains noms de fichiers sont descriptifs.
- Pour les combats, consulter le [guide des portraits](../compat-combat.md). Les suffixes 1 à 3 suivent les poses de gauche à droite. Les bandeaux VS utilisent des ressources distinctes.
