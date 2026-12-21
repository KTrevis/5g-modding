# Safrania · Arène de Morgane

- Le [plan 477](../maps/plans/safrania-arene.json) contient neuf salles. Le [script de l’arène](../mods/kanto/sabrina.lua) gère huit adversaires et le guide. L’accès depuis [Safrania](safrania.md) dépend de la libération de la Sylphe. Le dojo reste facultatif.
- Le guide, en (15, 22), explique comment revenir par une dalle. Les deux statues, en (12, 21) et (16, 21), mentionnent la victoire après le duel. L’interaction reprend le rôle de `GymStatues` sur les deux décors 5G.
- Les quinze paires de téléporteurs sont des passages natifs réciproques. On aborde une dalle de gauche en marchant vers la gauche, une dalle de droite en marchant vers la droite. Aucune case d’arrivée n’est occupée par un PNJ.
- Depuis l’entrée, contourner les statues et prendre la dalle en (18, 21). Continuer à droite sur la ligne d’arrivée dans chaque salle. Ce trajet traverse le sud-est, le nord-est, le nord-ouest, le sud-ouest, l’ouest, le nord et l’est avant d’atteindre le centre. Il permet de rejoindre Morgane sans affronter ses élèves.

## Dresseurs et sauvegarde

| Salle | Personnage | Position | Équipe |
| --- | --- | --- | --- |
| Nord | Amanda | 14, 5 | Fantominus et Spectrum 34 |
| Nord-est | Johan | 23, 5 | Kadabra, Ramoloss, M. Mime et Kadabra 31 |
| Ouest | Stacy | 5, 13 | Spectrum 38 |
| Est | Tyron | 23, 13 | M. Mime et Kadabra 34 |
| Sud-ouest | Tasha | 5, 21 | Deux Fantominus et Spectrum 33 |
| Sud-est | Cameron | 23, 21 | Deux Ramoloss et Flagadoss 33 |
| Nord-ouest | Preston | 5, 5 | Flagadoss 38 |
| Centre | Morgane | 14, 13 | Kadabra 38, M. Mime 37, Aéromite 38 et Alakazam 43 |

- Approcher un élève par le sud à trois cases ou moins, ou lui parler. Les dialogues directs passent par `actors.onTalk`. Le PNJ se tourne vers le joueur puis reprend son orientation. Les médiums utilisent les sprites de Noir 183 et 184 et les classes 35 et 36.
- Les [champs](../mods/kanto/sabrina_fields.lua) `beatSaffronTrainer1` à `beatSaffronTrainer7` suivent l’ordre du tableau. Une victoire contre Morgane pose `beatSabrina` et désactive les sept duels encore disponibles. Une défaite laisse le duel disponible.
- La remise du Badge Marais vérifie le bit 5 avant et après l’attribution. La CT46 Vague Psy utilise le nouvel objet 647, machine 109, capacité 149. `gotTM46` passe à vrai uniquement après l’ajout au sac. Si le badge est refusé ou le sac plein, reparler à Morgane reprend la remise sans nouveau combat.
- Le duel de Morgane utilise la ligne 25 à quatre places, la classe 23, le message de bandeau 10 et les membres 11 et 33 de `a/1/8/0`. Son [sprite de terrain HGSS](../maps/plans/morgane.png) vient de la [planche 44](sprites/hgss/terrain/sprites/44-morgane.png), avec le code 107 réservé dans le mod. Le [portrait](sprites/hgss/combat/kanto/morgane-1.png) utilise les membres 184, 185 et 191 de `a/0/7/2`. Le bandeau vient de la cellule Sabrina de la planche HGSS 27185 fournie par l’utilisateur. Dragoon a extrait les sprites de terrain et MufasaKong les portraits. Le crédit est facultatif selon les [notices](sprites/hgss/README.md). Les autres conditions de redistribution ne sont pas précisées.

## Sources et vérifications

- [Fiche de référence](cartes/SaffronGym.md) et [révisions](progression.md). Dans pokered, consulter `scripts/SaffronGym.asm`, `SaffronGymTrainerHeader0` à `SaffronGymTrainerHeader6`, `SaffronGymSabrinaPostBattle` et `SaffronGymSabrinaReceiveTM46Script`. Les équipes suivent `data/trainers/parties.asm`. Les dialogues anglais sont adaptés pour le mod. Voir `text/SaffronGym.asm`, `_SaffronGymSabrinaReceivedMarshBadgeText`, `_SaffronGymSabrinaReceivedTM46Text` et `_TM46ExplanationText`. Les positions suivent les salles de `data/maps/SaffronCity_Gym/map.json` de pokefirered dans les limites du plan 5G.
- [Tests Lua](../mods/kanto/tests/sabrina.lua) pour les sept équipes, la portée, les rotations, la défaite, le match nul, les dialogues après victoire, la sauvegarde, le refus du badge et le sac plein.
- Dans Eidos, le film `build-atlas/vague7/arene/Arene-Safrania.mp4` utilise une copie temporaire de la sauvegarde avec la Sylphe libérée, des départs séparés, un Dracaufeu de niveau 87 ou un Magicarpe de niveau 1 pour la défaite. Le parcours de huit dalles est continu. Les combats sont accélérés. Le retour après défaite passe par la maison de Noir puis le Centre de Safrania sur ce profil. Les sept autres paires de dalles sont contrôlées dans le plan. Le refus du badge, le sac plein, le match nul et les rechargements sont vérifiés en Lua uniquement.
