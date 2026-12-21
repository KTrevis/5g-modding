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
- [Pierre](../../mods/kanto/pewter.lua) utilise la classe 104 et le graphisme 94. Les membres 752, 753 et 759 contiennent la petite planche, la texture et la palette. Eidos affiche la première pose debout de la [planche HGSS](compat-terrain.md) en début et en fin de combat. Cette pose reste fixe.
- [Ondine](../../mods/kanto/cerulean.lua) utilise la classe et le graphisme 11. Les membres 88, 89 et 95 contiennent la première pose debout de sa [planche](../../maps/plans/ondine.png) et sa palette. La pose reste fixe.
- Les [bandeaux VS](../../aletheia/src/game/ov074/fld3d_ci_name.c) utilisent le buste en bas à droite de chaque planche, aligné dans les 64 premières lignes d’une texture 128 × 128 en tuiles. Dans `a/1/8/0`, Pierre utilise les membres 4 et 26, Ondine les membres 6 et 28. Les noms anglais figurent aux entrées 3 et 5 de [176.msg](../../mods/kanto/a/0/0/2/176.msg). Le [script de duel](../../mods/kanto/pewter_npcs.lua) réserve les lignes 11 et 12 à ces deux champions. Ces ressources remplacent celles de Chili et Cilan dans le mod. Les deux introductions ont été vérifiées dans Eidos.
- [Major Bob](../../mods/kanto/vermilion.lua) utilise la ligne 22 à trois places et la classe 20. Son [portrait HGSS](carmin/Spr_HGSS_Lt_Surge.png) fourni par l’utilisateur ([source indiquée](https://archives.bulbagarden.net/media/upload/1/1d/Spr_HGSS_Lt_Surge.png), licence de redistribution non précisée) occupe les membres 160, 161 et 167 de `a/0/7/2`. La pose fixe conserve les 80 × 80 pixels de la planche. Le bandeau reprend la pose de salut de la planche HGSS fournie. Le mod remplace l’image 8, la palette 30 de `a/1/8/0` et le nom 7 de `176.msg` de Burgh.
- Le [duel du laboratoire](../../mods/kanto/blue.lua#L5) utilise la classe 103, graphisme 93. Les trois membres du mod 744, 745 et 751 respectent les formats de la petite planche, de la texture et de la palette. Ce contrôle concerne leurs en-têtes.
- L’[import PNG](../../kenon/core/src/import.rs#L356) traite la planche sélectionnée et sa palette. Il ne génère pas les autres membres. Un changement de palette peut donc affecter les deux planches. Le [traitement des couleurs](../../kenon/core/src/import.rs#L112) fixe la transparence en dessous de 128 d’alpha et convertit les couleurs en BGR555. La palette 4 bits conserve au plus 15 couleurs visibles. Les nuances excédentaires peuvent fusionner.

### Safrania

- [Koga](../parmanie.md) utilise la ligne 21 étendue à quatre places. Le portrait fourni `conseil/koga-1.png` occupe les membres 152, 153 et 159 de la classe 19. Son bandeau reprend la planche HGSS fournie de MufasaKong, membres 7 et 29, message 6. Les membres 8 et 30 restent ceux de Major Bob.
- [Morgane](../arene-safrania.md) utilise la ligne 25 à quatre places, le portrait HGSS de classe 23, le message 10 et les membres 11 et 33 du bandeau.
- À la [Sylphe](../safrania.md), Blue réutilise la ligne 91. Giovanni utilise la ligne 13 du mod, dérivée de la 24 pour accueillir quatre Pokémon. Les deux lignes de Giovanni gardent la classe 22 et le même bandeau.

### Bandeaux de Major Bob et de Blue

- L’utilisateur a joint la [planche HGSS 27185](https://www.spriters-resource.com/media/assets/25/27185.png?updated=1755472590) créditée à MufasaKong. Le cartouche indique « No credits needed » et ne précise pas de licence de redistribution.
- Les deux cellules mesurent 96 × 64 pixels. Leurs origines sont (195, 346) pour Major Bob et (195, 428) pour Blue. Le bleu du fond (147, 187, 236) devient transparent. Le premier pixel de chaque cellule est placé en (12, 0) dans la texture native, sans redimensionnement. Les 14 et 12 couleurs visibles respectives tiennent dans la palette 4 bits.
- Erika et Giovanni utilisent les bustes de la planche HGSS 27185 fournie par l’utilisateur, extraite par MufasaKong. Le crédit est facultatif selon la planche. Les autres droits de redistribution ne sont pas précisés. Les membres 9/31 et 10/32 de `a/1/8/0` et les messages 8 et 9 donnent les bandeaux des lignes 23 et 24. Les classes 21 et 22 affichent les titres Leader et Boss. Les portraits en pied viennent du [lot HGSS](hgss/README.md), fichiers `kanto/erika-1` et `team-rocket/giovanni-1`.
- Les sbires utilisent les portraits `team-rocket/rocket-homme` et `team-rocket/rocket-femme` du même lot. Le mod réaffecte les classes 39 et 77 de la Team Plasma à la Team Rocket. Le [module Rocket](../../mods/kanto/rocket.lua) associe chaque sprite de terrain à sa classe. Les lignes de duel restent celles des dresseurs ordinaires, sans bandeau de rival.
- Blue utilise les membres 2 et 24 de `a/1/8/0` et le nom 1 de `176.msg`. Les lignes 53, 90 et 91 activent le bandeau pour les équipes de un, quatre et cinq Pokémon. Pour la Tour, la ligne 91 du mod déclare cinq places dans `a/0/9/2` et ajoute une cinquième entrée dans `a/0/9/3`. Le script du duel renseigne les cinq Pokémon. Les autres dresseurs ordinaires gardent leurs propres introductions.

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
