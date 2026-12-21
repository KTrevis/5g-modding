# Compatibilité des sprites de terrain avec Kenon

[Inventaire](README.md) · [Codes de Noir](bw.md) · [PNJ de fans](fans-terrain.md) · [Olga et Agatha](fans-conseil.md)

**Le mod utilise quinze planches de terrain.** Cette vérification couvre l’import des PNG de terrain par `kenon-map`. Le joueur conserve ses sprites natifs 5G.

## Résultats sur les fichiers du projet

| Planche | Dimensions en pixels | Code / membre du mod | Poses distinctes sur 12 | Hauteur visible par pose | Couleurs BGR555 opaques |
| --- | --- | --- | ---: | --- | ---: |
| [Koga](../../maps/plans/koga.png) | 96 × 128 | 151 / 778 | 12 | 25 à 28 px | 15 |
| [Morgane](../../maps/plans/morgane.png) | 96 × 128 | 107 / 777 | 12 | 24 à 26 px | 14 |
| [Major Bob](../../maps/plans/major-bob.png) | 96 × 128 | 145 / 764 | 12 | 25 à 27 px | 15 après réduction |
| [Sbire Rocket](../../maps/plans/rocket-homme.png) | 96 × 128 | 109 / 770 | 12 | 25 à 27 px | 12 |
| [Sbire Rocket (femme)](../../maps/plans/rocket-femme.png) | 96 × 128 | 112 / 771 | 12 | 25 à 27 px | 14 |
| [Léo](../../maps/plans/leo.png) | 96 × 128 | 118 / 772 | 12 | 25 à 27 px | 14 |
| [Capitaine](../../maps/plans/capitaine.png) | 96 × 128 | 119 / 773 | 12 | 25 à 27 px | 14 |
| [Guide d’arène](../../maps/plans/guide-arene.png) | 96 × 128 | 135 / 774 | 12 | 24 à 27 px | 13 |
| [Erika](../../maps/plans/erika.png) | 96 × 128 | 142 / 775 | 12 | 24 à 27 px | 14 |
| [Giovanni](../../maps/plans/giovanni.png) | 96 × 128 | 185 / 776 | 12 | 25 à 27 px | 12 |
| [Pierre](../../maps/plans/pierre-hgss.png) | 238 × 228 | 146 / 765 | 12 | 26 à 28 px | 14 |
| [Ondine](../../maps/plans/ondine.png) | 263 × 193 | 194 / 766 | 12 | 26 à 28 px | 15 |
| [Chen](../../maps/plans/prof-chen.png) | 256 × 256 | 203 / 769 | 12 | 25 px | 15 |
| [Blue](../../maps/plans/rival-blue.png) | 191 × 254 | 202 / 768 | 12 | 27 à 29 px | 13 |
| [Vélo de décor](../../maps/plans/velo.png) | 256 × 256 | 196 / 767 | 1 | 17 px | 7 |

- Les 180 poses ont du contenu visible. Aucun pixel extrait ne présente de transparence partielle. Les hauteurs mesurent l’intervalle entre les première et dernière lignes opaques après découpe. Elles ne fixent pas une taille obligatoire pour les futurs PNJ.
- Le vélo répète une image statique. Il s’agit du décor d’Azuria, indépendant des déplacements du joueur.
- Les textures de Pierre, d’Ondine, du vélo, de Blue et de Chen restent identiques à l’octet près après leur déplacement vers les membres 765 à 769. Le rendu de Pierre a été vérifié dans Eidos à côté du joueur.
- La [planche de Major Bob](../../maps/plans/major-bob.png) a été fournie par l’utilisateur, sans auteur ni licence indiqués. Le compilateur lit les cellules de 32 × 32 depuis le coin supérieur gauche, en commençant à zéro. L’ordre `0 2 10 / 5 8 11 / 6 3 9 / 1 4 7` donne les poses de dos, de face, vers la gauche et vers la droite. Les quatre directions ont été vérifiées dans Eidos.
- La [planche d’Ondine](../../maps/plans/ondine.png) a été fournie par l’utilisateur. Elle crédite ChrisX698 pour l’extraction (2010), sans préciser de licence de redistribution. Le rendu de face a été vérifié dans Eidos à côté du joueur et des PNJ de l’arène. Les vues à droite servent au [combat et au bandeau VS](compat-combat.md).
- La [planche de Pierre](../../maps/plans/pierre-hgss.png) provient de Pokémon Or HeartGold et Argent SoulSilver. Le fichier fourni `pokemon_hg_ss_sprite_brock_by_chrisx698_d2qdu1z.png` conserve le crédit d’extraction de ChrisX698 (2010). La planche ne précise aucune licence de redistribution.

- [Morgane](../arene-safrania.md) utilise la planche 44 du lot HGSS fourni, extraite par Dragoon. Le crédit est facultatif. Le code 107 de Noir ne servait à aucun placement de Kanto. Le plan de l’arène autorise sa réaffectation avec `replace_sprites`. La texture native reste intacte.

- [Koga](../parmanie.md) utilise la planche 38 du lot HGSS fourni, extraite par Dragoon. Le code 151 était libre de placement dans Noir.

## Ronflex sur le ponton

- La [Route 12](../../maps/plans/route-12.json) réserve le code 123, sans placement natif recensé. La texture 779 reprend les six poses de Ronflex de Noir (4240, membre 342) avec le format de Wailord (4450). Les deux sprites sources restent intacts.
- La [Route 16](../routes-12-18.md) utilise toujours le code 4240, centré entre les buissons.

## Ce que l’importeur accepte

- Le champ `sheet` du plan désigne un nom de fichier local avec extension `.png`. Un même code doit garder la même planche dans tous les plans. Le [lecteur PNG](../../kenon/core/src/import.rs) développe les palettes et lit les composantes sur huit bits.
- Le [découpage standard](../../kenon/core/src/bin/kenon-map/packs.rs) attend 256 × 256 px, avec quatre lignes de quatre cellules de 64 × 64 px. Les lignes correspondent à la face, la gauche, la droite et le dos. Le lecteur retient les colonnes 1, 2 et 4. Il prélève les pixels pairs sur 31 lignes et décale le résultat d’un pixel vers le bas. La dernière paire de lignes de chaque cellule est ignorée. La couleur blanche reste visible si son alpha le permet.
- Les formats 238 × 228 px et 263 × 193 px utilisent les douze poses de Pierre et d’Ondine à gauche de la planche. Le compilateur retire le blanc pur et aligne les pieds.
- Le format 191 × 254 px suit un traitement propre à Blue. Le compilateur lit douze cellules de 24 × 34 px dans le coin supérieur gauche, supprime le blanc pur et aligne les pieds. Une planche différente de même taille risque une découpe incorrecte.
- Des PNG synthétiques de 80 × 80, 128 × 128 et 192 × 256 px ont tous été rejetés par `walking_frames`. L’étiquette « RPG Maker » ou « style 4G » ne garantit donc pas la compatibilité. Les [portraits de combat](combats.md) suivent un autre circuit.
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
- Les mesures des trois fichiers et les essais de rejet ci-dessus ont utilisé un banc temporaire séparé. Les commandes du dépôt ne rejouent pas ces contrôles supplémentaires.

## Planches extraites pour Céladopole

- Les deux sbires, Léo, le capitaine et le guide viennent du [lot HGSS](hgss/README.md) fourni par l’utilisateur, extrait par Dragoon. Le crédit est facultatif. Les autres conditions de redistribution ne sont pas précisées.
- [Erika](../../maps/plans/erika.png) et [Giovanni](../../maps/plans/giovanni.png) proviennent de la planche *Trainer Overworlds* fournie par l’utilisateur. Elle crédite Dragoon pour l’extraction destinée à TSR. Le crédit est souhaité et facultatif selon la planche. Elle ne précise pas les autres conditions de redistribution.
- Les deux rectangles commencent en (479, 512) et (383, 896), en pixels depuis le coin supérieur gauche. Chaque PNG conserve les douze poses de 32 × 32 dans l’ordre de la source. Seul le fond uni devient transparent. Les plans de l’arène et du SS4 déclarent les deux fichiers dans `actor_sheets`. Les scripts Lua placent les personnages. Le compilateur utilise le même ordre de cellules que pour Major Bob. Les quatre directions ont été vérifiées dans Eidos à côté du joueur et des autres PNJ. Les portraits en pied de combat restent provisoires.
