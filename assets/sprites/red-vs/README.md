# Red — portrait VS

- Artiste indiqué par le nom du fichier fourni par l’utilisateur : MasterDVD007.
- Source : `pokemon_hg_ss_vs_trainer_red_by_masterdvd007_d2aqw02.png` (d2aqw02).
- Conditions de réutilisation et de redistribution non précisées.
- Extraction de la zone de 96 × 64 pixels à partir de (160, 49). Fond transparent et 17 couleurs visibles conservées. La main droite de l’image est coupée au bord de la source.

## Intégration dans Kanto

Les identifiants sont dans [rival_sprites.lua](../../../mods/kanto/rival_sprites.lua).
Le joueur conserve les deux modèles de dos de Noir. Le vieil homme conserve le modèle 6.

| Dresseur | Terrain | Classe | VS | Dos |
| --- | --- | --- | --- | --- |
| Red | 0x3100 | 122 | 78 | 7 |
| Blue | 12548 | 117 | 68 | 8 |

- Red uses HGSS member 170 of `a/0/8/1` for walking. The launcher and
  `./game-assets prepare` import the animated battle fronts from Black 2 or White 2
  (`a/0/7/1`, picture 187 for Red and 137 for Blue). Kanto stores them after
  Black’s original pictures in `a/0/7/2` at 896–903 and 856–863 respectively.
- Le bandeau de Red est ajouté après ceux de Noir, dont celui de Bianca reste intact. Les profils 491 et 594 de la campagne créent des copies dédiées à Red pour ses équipes de quatre et six Pokémon. Les répliques de combat se limitent à « ... » et « ...! ».
- La planche de dos `backs.png` a été fournie par l’utilisateur sous le nom `image.png`. Artiste et conditions de redistribution inconnus. Chaque rangée contient cinq poses agrandies au double.
- Le convertisseur de la planche et du bandeau conserve une couleur transparente et au plus quinze couleurs visibles. Exécuter `build.py --check` avec le Python du cache HeartGold pour contrôler les ressources du mod. Sans option, il les régénère.
- Les démonstrations de capture acceptent le champ `instructor` avec le numéro de dos. Les poses sont synchronisées pour `releaseFrame = 36`.
- Le prototype `./play-trio` place le joueur à gauche, Red au centre et Blue à droite. Les deux premières Poké Balls se croisent pour placer Dracaufeu au centre et Florizarre à gauche. Blue envoie Tortank à droite. Le joueur commande Dracaufeu et l’IA commande les deux partenaires.

## Animation de dos

Chaque dessin comporte quatre cellules MCSS. Un bras au premier plan, la tête, le buste et le second bras ont chacun une piste NANR. Les coordonnées de pivot sont exprimées en pixels dans le dessin de 80 × 80. La texture de 256 × 128 contient les vingt cellules recadrées. Deux groupes NMCR sélectionnent le repos et le lancer.

Le moteur déclenche l’effet à la 36e image. La Ball apparaît environ quatorze images plus tard dans la démonstration. La main reste levée jusque-là. La dernière pose reste affichée pendant le suivi de la Ball. Le dresseur conserve sa projection en perspective pendant que la Ball passe en projection orthographique.
