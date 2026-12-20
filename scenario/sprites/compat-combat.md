# Compatibilité des portraits de combat avec Noir

[Inventaire](README.md) · [Classes de combat](combats.md) · [Table de correspondance de Noir](combat-bw.csv)

**Un PNG de 80 × 80 pixels seul ne suffit pas pour le combat.** Kenon accepte ces dimensions pour la petite planche de face. Le moteur de combat lit une texture différente de 256 × 128 pixels avec sa palette et ses données d’animation. Le joueur contrôlé garde les ressources natives 5G.

## Contrôle local

Le relevé couvre les 760 membres de l’archive de face `a/0/7/2` de Noir anglais, version IRBO. Les en-têtes ont été lus en mémoire après décompression avec [narc.py](../../aletheia/tools/assets/narc.py). Les 95 groupes ont les mêmes dimensions.

| Élément | Position dans chaque groupe | Format mesuré |
| --- | ---: | --- |
| Petite planche | +0 | NCGR en tuiles, 80 × 80, 4 bits par pixel, 3 200 octets de pixels |
| Texture de combat | +1 | NCGR linéaire, 256 × 128, 4 bits par pixel, 16 384 octets de pixels |
| Cellules, animations et en-tête | +2 à +6 | 92 banques de cellules à adressage 1D et 3 à adressage 2D |
| Palette commune | +7 | NCLR, 32 octets de couleurs, 16 entrées dont une transparente |

- Le [catalogue Kenon](../../kenon/core/src/catalog.rs#L944) distingue les deux images et les données d’animation. Les graphismes 37, 38 et 40 ont la banque de cellules 2D que Kenon reconnaît pour l’animation. Le format de la texture ne donne pas les dimensions apparentes du personnage à l’écran.
- Le [moteur de combat](../../aletheia/src/game/arm9/mcss.c#L3230) demande la texture via [POKEGRA_GetTrainerCbrArcIndex](../../aletheia/src/game/arm9/pokegra.c#L552). La classe sélectionne un graphisme dans une table partagée. Les [appels Lua](../../eidos/sdk/lua/bindings.c#L226) acceptent une classe jusqu’à 104. Ils ne chargent pas un PNG.
- Le [duel existant](../../mods/kanto/blue.lua#L5) utilise la classe 103, graphisme 93. Les trois membres du mod 744, 745 et 751 respectent les formats de la petite planche, de la texture et de la palette. Ce contrôle concerne leurs en-têtes.
- L’[import PNG](../../kenon/core/src/import.rs#L356) traite la planche sélectionnée et sa palette. Il ne génère pas les autres membres. Un changement de palette peut donc affecter les deux planches. Le [traitement des couleurs](../../kenon/core/src/import.rs#L112) fixe la transparence en dessous de 128 d’alpha et convertit les couleurs en BGR555. La palette 4 bits conserve au plus 15 couleurs visibles. Les nuances excédentaires peuvent fusionner.

## Tests

Quatre tests unitaires Kenon ont réussi pour les dimensions, la transparence et les modes de palette. Depuis le répertoire `kenon`, lancer `cargo test --offline --locked -p kenon-core --lib 'import::tests::' -- --skip audio_import`.

Un essai local complémentaire a testé quatre PNG synthétiques transparents avec le décodeur de Kenon et sa fonction [fit](../../kenon/core/src/import.rs#L90). La cible est la [grille native](../../kenon/core/src/catalog.rs#L227). Les résultats ci-dessous portent uniquement sur les dimensions.

| PNG soumis | Petite planche | Texture de combat |
| --- | --- | --- |
| 80 × 80 | Accepté | Refusé |
| 160 × 160 | Réduit à 80 × 80 | Refusé |
| 256 × 128 | Refusé | Accepté |
| 64 × 64 | Refusé | Refusé |

## État des candidats

Les portraits annoncés en 80 × 80 dans les recherches [Conseil des Quatre](fans-conseil.md) et [Gambler et Tamer](fans-combat.md) sont des candidats pour la petite planche. Aucun fichier de fan n’a été testé dans ce contrôle. Un fichier WebP ne passe pas directement par le décodeur PNG.

Pour conclure à une compatibilité en jeu, il reste à contrôler le fichier réel, les couleurs communes, le cadrage, les poses, la taille à l’écran et l’absence d’effet sur les autres classes. Aucun portrait de fan ni aucune animation de combat n’a été validé visuellement.
