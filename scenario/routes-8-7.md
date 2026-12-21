# De Lavanville à Céladopole par les Routes 8 et 7

[Progression](progression.md) · [Gardes de Safrania](passages.md) · [Céladopole](celadopole.md) · [Script](../mods/kanto/west.lua)

## Trajet vérifié dans Eidos

Les coordonnées des routes sont locales aux plans. La matrice 281 ajoute (160, 160) sur la Route 8 et (128, 160) sur la Route 7.

1. Quitter Lavanville à l’ouest. Sur la [Route 8](../maps/plans/route-8.json), contourner les arbres par le sud puis remonter à l’est du bosquet. Longer la falaise au nord des quatre dresseurs. Redescendre à l’ouest des hautes herbes et suivre la rangée 23 vers l’ouest. Remonter en colonne 36. La maison du souterrain se trouve en (36, 10), près du panneau (38, 11).
2. Dans le [vestibule est](../maps/plans/souterrain-7-8-route-8.json), une voyageuse indique où acheter des boissons. Se placer en (5, 3) et marcher vers la gauche pour descendre.
3. Dans le [souterrain](../maps/plans/souterrain-7-8-ss1.json), partir du palier (58, 3) et traverser la rangée 4 vers l’ouest. Au palier (4, 3), marcher vers la droite. Dans le [vestibule ouest](../maps/plans/souterrain-7-8-route-7.json), un voyageur évoque un dormeur à l’ouest de Céladopole.
4. Sortir sur la [Route 7](../maps/plans/route-7.json). Le panneau est en (1, 20). Contourner la maison par l’est, remonter en colonne 6 puis suivre la rangée 16 vers l’ouest jusqu’à Céladopole. Pour revenir, utiliser les mêmes vestibules. Dans le souterrain, monter depuis (58, 3) en marchant vers la droite.

Les deux escaliers de descente et les deux montées utilisent les transitions natives. La traversée reste possible sans Coupe et sans boisson. Les [gardes](../mods/kanto/passages.lua) conservent leurs contrôles et leur état partagé.

## Interactions

- Les [neuf équipes de la Route 8](cartes/Route8.md#équipes) occupent des cases adaptées à la carte 5G. Dans l’ordre de la fiche, Vic, Cyril, Emil, Iris, Otis, Nell, Faye, Roy et Lily utilisent les champs `beatRoute8Trainer1` à `beatRoute8Trainer9`. Une victoire met fin aux défis de ce dresseur. Après une défaite ou une égalité, il peut relancer un duel. Faye utilise la ligne native 575 pour ses cinq partenaires. La portée de Vic est limitée à trois cases pour préserver l’accès à la maison.
- Les ouvertures de la clôture en (69, 18) et (55, 21) accueillent deux arbustes natifs de Noir, sprite 108. La CS01, le badge Cascade et un partenaire hors Œuf qui connaît Coupe permettent de les retirer séparément. Les champs `cutRoute8East` et `cutRoute8West` mémorisent chaque ouverture.
- Les [objets cachés du souterrain](cartes/UndergroundPathWestEast.md#interactions-cachées) se trouvent aux piliers en (44, 3) pour l’Élixir, objet 40, et en (20, 3) pour la Pépite, objet 92. Le sac plein conserve l’objet sur place. Les champs `westTunnelElixir` et `westTunnelNugget` empêchent un second don.
- Les dialogues anglais sont propres au mod. Les fiches de référence sont [Route8UndergroundSignText](cartes/Route8.md#route8undergroundsigntext), [Route7UndergroundPathSignText](cartes/Route7.md#route7undergroundpathsigntext), [UndergroundPathRoute8GirlText](cartes/UndergroundPathRoute8.md#undergroundpathroute8girltext) et [UndergroundPathRoute7MiddleAgedManText](cartes/UndergroundPathRoute7.md#undergroundpathroute7middleagedmantext).

## Vérification

Depuis la racine, lancer `lua mods/kanto/tests/west.lua` et `lua mods/kanto/tests/parcel.lua`. Les tests simulent notamment le sac plein, le refus de Coupe, les prérequis, les lignes de vue, la défaite, l’égalité et le rechargement.

La vidéo `build-atlas/vague5/ouest/Ouest.mp4` assemble 24 prises Eidos sur des copies temporaires du profil. Les combats utilisent Alakazam niveau 75 avec Psyko. Les scènes de Coupe utilisent Salamèche niveau 17 avec le badge et la CS01, sauf le premier essai sans CS. Les déplacements et interactions isolées utilisent les neuf victoires préchargées. Le dernier chapitre relie les sept zones à pied sans repositionnement, sans couper les arbustes et sans ouvrir Safrania. Les deux sens du souterrain sont filmés. Le montage montre l’écran supérieur sans son. Les combats sont accélérés environ 4,2 fois et les longues traversées 2,3 fois. Le sac plein, la défaite, l’égalité et la restauration de sauvegarde sont couverts par les simulations.
