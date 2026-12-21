# Route Victoire · les trois étages

[Parcours régional](route-victoire.md) · [Route 23](route-23.md) · [Logique](../mods/kanto/victory.lua) · [État](../mods/kanto/victory_fields.lua)

## Parcours et raccords

Les plans originaux utilisent les sols, parois, rebords, roches et échelles du catalogue de Noir. Les coordonnées sont locales, avec l’origine (0,0) pour les trois zones. Les passages se comptent depuis zéro.

| Plan | Arrivées et sorties | Énigme |
| --- | --- | --- |
| [751 · RDC](../maps/plans/route-victoire-rdc.json) | 0 (8,27) ↔ 750/1, 1 (24,6) ↔ 752/1 | Depuis (8,18), pousser vers (8,20) pour ouvrir (14,14). |
| [752 · premier](../maps/plans/route-victoire-1.json) | 0 (25,27) ↔ 750/2, 1 (6,25) ↔ 751/1, 2 (15,6) ↔ 753/0, 3 (26,11) ↔ 753/1 | Ouest, depuis (8,19) vers (8,21) pour ouvrir (8,14). Est, depuis (22,14) vers (22,16) pour ouvrir (24,20). |
| [753 · deuxième](../maps/plans/route-victoire-2.json) | 0 (6,10) ↔ 752/2, 1 (26,11) ↔ 752/3 | Depuis (10,8) vers (10,10) pour ouvrir (15,10). Depuis (22,12), pousser le rocher dans le puits (22,14). |

- Les deux galeries de 752 communiquent par 753. À l’est, le joueur peut suivre le rocher dans le puits ou prendre l’échelle. Le rocher tombé apparaît en (22,15) sur 752. Le joueur atterrit juste au nord.
- Les passages de retour permettent de franchir une barrière depuis son aval en lui parlant. Ils ne valident aucune dalle. Le retour vers la Route 23 aboutit en (16,23) au sud et (10,9) au nord.
- Force exige la CS04, le badge Prisme et un membre non œuf connaissant la capacité 70. Chaque rainure impose une poussée vers le sud. La position finale de l’acteur est contrôlée avant de valider la poussée.
- Les quatre champs victoryPlate1 à victoryPlate4 et victoryDrop persistent pendant la visite, y compris au rechargement. Toute sortie du groupe 751–753 les efface. Contrairement à VictoryRoad2FResetBoulderEventScript, la montée au premier conserve aussi la dalle du RDC.
- Au premier, contourner le rebord nord-est par la droite pour atteindre Sulfura (23,5), niveau 50. Une fuite ou un refus laisse la rencontre disponible. La victoire ou la capture pose beatMoltres. Aucun contrôle de sortie ne dépend de ce combat.

## Dresseurs et objets

Les onze dresseurs se déclenchent au regard ou au dialogue. Une défaite autorise une nouvelle tentative. Les victoires et les huit ramassages sont permanents. Un refus du sac laisse la capsule sur place. Les groupes et niveaux viennent de Rouge/Bleu. Les noms, dialogues anglais, capacités de combat et positions sont adaptés. Les codes natifs 30/31, 46 et 73 utilisent les portraits 50/49, 51 et 52. Le sprite 4243 de Sulfura provient du jeu chargé.

| Étage | Dresseurs | Capsules |
| --- | --- | --- |
| RDC | Lina, Roy | (5,6) Piqué, (25,17) Super Bonbon |
| Premier | Bo, Pip, Len, Hugo, Dex | (12,24) Sacrifice, (5,6) Total Soin, (20,10) Ultimawashi, (27,24) Défense Spéc. |
| Deuxième | Max, Ivy, Dean, Faye | (5,23) Rappel Max, (25,24) Explosion |

Les nouveaux objets 662, 663 et 664 dupliquent respectivement les objets natifs 367, 358 et 354. Les CT affichent les numéros 43, 17 et 05. Les lignes internes TM120–122 enseignent les capacités 143, 66 et 25. Les compatibilités des espèces de Kanto occupent les bits 125 à 127. Explosion utilise la CT64 native (391). Aucun objet d’origine ne change.

## Références et contrôles

- Révisions locales conformes à [la progression](progression.md). Voir dans pokered les fichiers scripts/VictoryRoad{1,2,3}F.asm, notamment VictoryRoad1FDefaultScript, VictoryRoad2FCheckBoulderEventScript et VictoryRoad3FDefaultScript, ainsi que scripts/Route23.asm, Route23SetVictoryRoadBoulders.
- Voir data/maps/objects/VictoryRoad{1,2,3}F.asm, data/trainers/parties.asm et data/pokemon/base_stats. Le texte de référence est dans text/VictoryRoad2F.asm, _VictoryRoad2FMoltresBattleText. Index des dialogues [RDC](cartes/VictoryRoad1F.md), [premier](cartes/VictoryRoad2F.md), [deuxième](cartes/VictoryRoad3F.md). Les cartes VictoryRoad de pokefirered ne servent pas de tracé.
- [Simulation Lua](../mods/kanto/tests/victory.lua) avec le SDK de quête, sauvegarde et relecture Q1 après la chute, refus de Force, refus du sac, défaite, reprise, fuite, capture et réinitialisation. La recharge d’une sauvegarde native sur disque n’a pas été filmée.
- [Contrôles des plans](../maps/test_victory.py) pour les passages réciproques, les détours et la nécessité des quatre dalles. Kenon valide les plans publiés. Eidos confirme les deux raccords extérieurs dans les deux sens et les trois paires d’échelles dans le sens du parcours.
- Dans Eidos, contrôle de la rotation de Lina, direction 3 puis 1 puis 3. Mew accepte les trois CT ajoutées et Magicarpe les refuse. La rencontre de niveau 50 a été remportée. Le test de capture est simulé.
- Les prises utilisent des copies temporaires du profil et du mod, des départs près des déclencheurs, les dalles amont déjà activées selon la scène, Mewtwo niveau 100 avec Force, Surf et Tonnerre, la CS04 et le badge Prisme. La prise de refus omet ces préparations. Les scènes sont séparées, sans traversée continue de toute la grotte.
- Dans build-atlas/vague10/victoire, Victoire.mp4 dure 163,9 s. Victoire-integrale.mp4 dure 1 040,53 s et conserve les duels et les prises de contrôle. Les vidéos sont muettes, à vitesse normale, avec 10 images sources par seconde ou 6 pour les duels directs. Les fichiers texte associés indiquent les coupes.
