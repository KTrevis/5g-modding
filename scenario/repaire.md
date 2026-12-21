# Casino et repaire de Céladopole

La [fiche de Céladopole](celadopole.md#casino-et-repaire-rocket) recense les scripts et les répliques de référence. Le [module Lua](../mods/kanto/hideout.lua) utilise les plans du mod et des dialogues originaux en anglais. Le porte-jetons du restaurant ne conditionne aucune étape.

## Accès et progression

Le deuxième sbire du SS1 (`hideoutRocket3`) regarde vers l’est depuis (6,16). Les cases (7,16) et (8,16) sont libres. Le meuble au sud bloquait les deux anciennes cases de détection. La portée de deux cases et la direction suivent `RocketHideout1TrainerHeader1` et le deuxième sbire de `data/maps/objects/RocketHideoutB1F.asm`. Le [test Lua](../mods/kanto/tests/hideout.lua) entre dans l’axe depuis (8,15). Le [duel en écran unique](../build-atlas/vague-dette/scenes/rocket.mp4) montre le signal, le pas du sbire et la victoire à vitesse réelle, sans son. La copie de la démo dispose d’un Mewtwo de niveau 90 et d’un accès au repaire préparé.

1. Au [casino](../maps/plans/celadopole-casino.json), parler au garde du comptoir nord. Après la victoire, examiner la case (9, 5) depuis le sud et accepter d’actionner le bouton. Sans confirmation, les deux approches de l’escalier restent fermées. Le plan montre déjà l’escalier et un panneau blanc représente l’affiche.
2. Traverser le [SS1](../maps/plans/celadopole-rocket-ss1.json) d’ouest en est. Au [SS2](../maps/plans/celadopole-rocket-ss2.json), contourner les cloisons par le sud pour rejoindre le second escalier en (22, 5). Les tapis entraînent le joueur de flèche en flèche jusqu’à un carré doré.
3. Au [SS3](../maps/plans/celadopole-rocket-ss3.json), passer à l’ouest puis vers le sud. Le second escalier en (16, 21) mène au secteur ouest du [SS4](../maps/plans/celadopole-rocket-ss4.json). Vaincre le mécanicien en (12, 8), lui reparler puis prendre la capsule qu’il laisse. Le script distingue la victoire, la chute de la clé et sa réception.
4. Retourner au SS2 et franchir les tapis vers le sud-est. La Clé Ascenseur (638) permet d’atteindre la cabine depuis le SS1 ou le SS2. Dans [la cabine](../maps/plans/celadopole-rocket-ascenseur.json), marcher à gauche sur le bouton de l’étage voulu. Le bouton 4 donne accès au secteur est du SS4.
5. Les deux gardes en (18, 16) et (21, 15) commandent chacun un verrou. Les vaincre dans un ordre quelconque libère le passage. Défier Giovanni en (21, 11), puis ramasser le Scope Sylphe (639) pour la [Tour Pokémon](lavanville.md). Une défaite conserve les gardes déjà vaincus.

## Choix du mod

- Les [champs de sauvegarde](../mods/kanto/hideout_fields.lua) distinguent les douze sbires, le chef, les accès et les objets. Un sac plein laisse la capsule en place. Le contrôle de l’ascenseur porte sur la clé réellement présente dans le sac.
- Les cases de transport natives ont priorité sur les collisions. Le script bloque donc les cases d’approche. La grille de flèches des deux étages suit les panneaux des plans. Le déplacement conserve la marche 5G. Comme dans l’arène de Jadielle, le sprite du joueur tourne sur lui-même pendant le trajet et reprend son orientation à l’arrêt.
- Le cinquième sbire du SS1 se tient dans la réserve en (15, 28). Au-delà du premier bloc de 32 cases, sa création restait en attente à l’arrivée depuis le casino, ce qui empêchait aussi les autres interactions.
- Les [équipes du casino](cartes/GameCorner.md#équipes) et celles des [SS1](cartes/RocketHideoutB1F.md#équipes), [SS2](cartes/RocketHideoutB2F.md#équipes), [SS3](cartes/RocketHideoutB3F.md#équipes) et [SS4](cartes/RocketHideoutB4F.md#équipes) utilisent les espèces et niveaux documentés, avec des capacités du mod. Les douze sbires alternent les deux uniformes HGSS, avec les couples sprite/classe 109/39 et 112/77. Giovanni utilise le [sprite de terrain fourni](../maps/plans/giovanni.png), code 185. Son bandeau et son portrait en pied de classe 22 viennent de HGSS.
- Ce module traite la progression vers le Scope. Les jeux du casino et les objets secondaires des sous-sols ne sont pas inclus.

## Vérification

Depuis la racine, lancer `lua mods/kanto/tests/hideout.lua` et `lua mods/kanto/tests/parcel.lua`. Le premier contrôle notamment le refus du bouton, les défaites, les deux interrupteurs, le sac plein, les reprises de sauvegarde et les changements de direction des tapis.

Le montage Eidos se trouve dans `build-atlas/vague5/repaire/Repaire.mp4`. Il assemble des prises indépendantes sur des copies temporaires, avec accès précédents préparés et Mewtwo niveau 75 pour les duels. Les combats sont accélérés à 250 images de jeu par seconde. Le reste est lu à 45 images de jeu par seconde, avec un ralenti à 14 lors de l’apparition des deux capsules. Le parcours continu, les défaites, le sac plein et les rechargements ne figurent pas dans le montage.
