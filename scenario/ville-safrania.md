# Safrania · Ville, dojo et maisons

Le [module de la ville](../mods/kanto/saffron.lua) utilise les plans de Safrania et les [champs de sauvegarde](../mods/kanto/saffron_fields.lua). Les dialogues sont des adaptations anglaises. Les coordonnées sont locales à chaque plan.

## Occupation

- Le [contrôle des postes routiers](passages.md) et le [déplacement du garde de la Sylphe](lavanville.md#sixième-vague-dans-eidos) restent indépendants de la victoire sur Giovanni.
- En [ville](../maps/plans/safrania.json), sept sbires utilisent les deux uniformes HGSS. Ils bloquent la maison de la Copieuse (23, 16), l’arène (45, 24) et la maison du Roucool (18, 39). Une collision sur chaque porte complète le garde devant celle-ci.
- Après `beatSilphBoss`, le retour en ville retire les sept sbires et les collisions. Six habitants apparaissent, dont un gentleman et son Roucarnage. Sur le boulevard circulaire, la caméra pivote. Avancer vers le haut de l’écran permet d’entrer dans chacun des trois bâtiments.
- Les textes du [club](../maps/plans/safrania-club.json) et de la [maison nord-est](../maps/plans/safrania-maison-nord-est.json) donnent des indications. La famille réagit à la libération.

## Dojo facultatif

Le [dojo](../maps/plans/safrania-dojo.json), zone 476, reste ouvert pendant l’occupation. Les cinq karatékas sont placés par Lua. Ils utilisent le sprite 46 et la classe 51 de Noir. Le plan ne conserve plus ses cinq figurants de classe Éleveuse. Les élèves observent le tapis. On peut aussi les défier directement.

| Nom | Position et portée | Équipe |
| --- | --- | --- |
| Hitoshi | (9, 12), ouest, 3 | Machoc, Férosinge, Colossinge, niv. 31 |
| Mike | (3, 11), est, 4 | Machoc, Machopeur, niv. 32 |
| Hideki | (9, 9), ouest, 3 | Colossinge, niv. 36 |
| Aaron | (3, 8), est, 4 | Deux Férosinge, Colossinge, niv. 31 |
| Koichi | (6, 5), face et côtés | Kicklee, Tygnon, niv. 37 |

- La victoire contre Koichi valide `beatKarateMaster` et les quatre indicateurs des élèves. Elle ne donne aucun badge.
- Le joueur choisit Kicklee (5, 4) ou Tygnon (7, 4), niveau 30. Si l’équipe est complète, le Pokémon rejoint le PC. Seul un transfert réussi enregistre `dojoGift` (106 ou 107) et retire la Ball choisie. Le refus et le stockage saturé préservent les deux choix.

## Maisons et cadeaux

- [M. Psy](../maps/plans/safrania-psy.json) donne la CT29 Psyko (356). Son sprite est le Médium 183 de Noir.
- Un vendeur supplémentaire (77) en (5, 15) au [Centre](../maps/plans/safrania-centre.json) propose une Poké Poupée (63) à 1 000. Les deux boutiques natives restent disponibles. Ce point de vente est propre à l’adaptation.
- Chez [la Copieuse](../maps/plans/safrania-copieuse.json), les parents indiquent où trouver la poupée. Dans [sa chambre](../maps/plans/safrania-copieuse-etage.json), la Copieuse (14) échange une poupée contre la CT31 Copie (648). Le refus ou le manque de place conserve la poupée. Les deux dons utilisent `gotTM29` et `gotTM31` pour éviter les doublons.
- Le [Roucool voyageur](../maps/plans/safrania-maison-est.json), sa propriétaire, le destinataire et la lettre sur la table rappellent la condition des huit badges.

## Références et contrôles

- Les [révisions de référence](progression.md) sont celles des clones locaux. Placement comparé aux fichiers `data/maps/SaffronCity*/map.json` de pokefirered. Les PNJ de rue restent fixes sur le boulevard 5G.
- Dans pokered, voir [SaffronCity](cartes/SaffronCity.md), `data/maps/objects/SaffronCity.asm`, `SaffronCityRocket1Text`, `SaffronCityRocket3Text` et `SaffronCityRocket4Text`. Les équipes viennent de `data/trainers/parties.asm`, `BlackbeltData` 1 à 5. Voir [FightingDojo](cartes/FightingDojo.md), `FightingDojoDefaultScript`, `FightingDojoKarateMasterPostBattleScript` et les deux textes des Poké Balls.
- Voir [MrPsychicsHouse](cartes/MrPsychicsHouse.md), `MrPsychicsHouseMrPsychicText`, [CopycatsHouse1F](cartes/CopycatsHouse1F.md), [CopycatsHouse2F](cartes/CopycatsHouse2F.md), `CopycatsHouse2FCopycatText`, et [SaffronPidgeyHouse](cartes/SaffronPidgeyHouse.md), `SaffronPidgeyHousePaperText`.
- Les [tests Lua](../mods/kanto/tests/saffron.lua) couvrent les variantes de sauvegarde, les défaites, le stockage saturé et les retours d’objet ou d’argent. Ces cas ne sont pas filmés. Les captures Eidos de `build-atlas/vague7/ville/Safrania.mp4` utilisent des copies temporaires, des départs séparés et Mewtwo niveau 75. Les duels sont accélérés à 250 images de jeu par seconde. Les deux cadeaux du dojo sont filmés sur des états de test distincts.
