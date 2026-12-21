# Route 22 et poste de la Ligue

## Raccords

- [Jadielle](../maps/plans/jadielle.json), zone 434, garde son origine (32,160). Les quatre cases en X 0–1, Z 16–17 prolongent l’allée vers l’ouest.
- [Route 22](../maps/plans/route-22.json), zone 748, bloc 1470, origine (0,160). Les arbres canalisent les deux lignes de marche. Le chemin tourne au nord avant le bassin. La porte 0 en (8,10) mène à la sortie 0 du poste.
- [Poste](../maps/plans/route-22-poste.json), zone 749, bloc 1471. Sortie sud (8,14). Passage nord 1 en (8,3) vers la [Route 23](../maps/plans/route-23.json), zone 750, passage 0 en (16,91). Retour en (8,4).
- Plans originaux. Les modèles et textures appartiennent au catalogue du projet. Les personnages reprennent les codes employés à la Sylphe et aux postes de Safrania. Blue utilise le sprite 202 et la classe 103. Le garde utilise le sprite 72.

## Déclenchements

Dans [route22.lua](../mods/kanto/route22.lua), le rival approche à X 25, Z local 16 ou 17 (176 ou 177 dans la matrice). Il repart par l’autre ligne vers Jadielle après le premier duel et vers le poste après le second.

- Après la livraison du colis, avant Pierre, la victoire pose `beatRoute22Early`. Le joueur peut ignorer ce détour. Le don éventuel de Poké Balls au laboratoire relève du [laboratoire](route-22-debut.md) et ne fait pas partie de cette scène.
- Dès `beatGiovanniGym`, le second duel a priorité, même si le premier a été ignoré. La victoire pose `beatRoute22Final`. Retirer la CT plus tard ne réinitialise rien.
- Une défaite déclenche le retour aux soins de [pewter_npcs.lua](../mods/kanto/pewter_npcs.lua). Les indicateurs restent disponibles pour une nouvelle tentative. Les récompenses de combat suivent le moteur. Aucun don d’objet sur la route.
- Les sauvegardes sans choix de starter demandent le choix initial. Le nom personnalisé du rival reste utilisable.
- Au poste, le garde contrôle le badge natif 0 en (8,8). Sans Roche, le jeu bloque (8,7) et ramène le joueur en (8,9). Le trajet sud reste libre avec le badge.

| Starter du joueur | Après Roucool 9 | Après Roucarnage 47 et Rhinocorne 45 |
| --- | --- | --- |
| Bulbizarre | Salamèche 8 | Noeunoeuf 45, Léviator 47, Alakazam 50, Dracaufeu 53 |
| Salamèche | Carapuce 8 | Caninos 45, Noeunoeuf 47, Alakazam 50, Tortank 53 |
| Carapuce | Bulbizarre 8 | Léviator 45, Caninos 47, Alakazam 50, Florizarre 53 |

## Références et contrôles

- Révisions locales conformes à [progression](progression.md). Dans pokered, voir `scripts/Route22.asm` (Route22DefaultScript, Route22Rival1AfterBattleScript, Route22Rival2AfterBattleScript), `scripts/Route22Gate.asm` (Route22GateGuardText) et `data/trainers/parties.asm` (Rival1Data et Rival2Data).
- Repères anglais dans `text/Route22.asm` (_Route22RivalBeforeBattleText1/2, _Route22RivalAfterBattleText1/2) et `text/Route22Gate.asm` (_Route22GateGuardNoBoulderbadgeText, _Route22GateGuardGoRightAheadText). Dialogues Lua originaux. Les messages internes des combats restent ceux du moteur. Dans pokefirered, `data/maps/Route22/map.json` confirme les déclencheurs adjacents.
- [Tests Lua](../mods/kanto/tests/route22.lua) avec le SDK et des combats simulés. Six compositions, défaite, rechargement, reprise, deux lignes, fermeture après Pierre, indépendance des duels et collision du poste. Les 40 scripts de tests Kanto passent.
- Kenon valide le dossier complet. Les 222 anciennes entrées de zones restent identiques. Contrôle dans Eidos des deux sens de chaque raccord, des deux duels, du refus, du passage et de la rotation du garde abordé de côté.
- Captures dans `build-atlas/vague10/route22/`. Copies temporaires de la sauvegarde de démonstration, étapes préparées, départs par téléportation avant les scènes. Bulbizarre sélectionné, Mewtwo niveau 100 avec Psyko pour les victoires, Magicarpe niveau 2 avec Explosion pour la défaite. Retour à la zone 390 de la sauvegarde de test. La reprise après défaite est simulée en Lua. Les victoires filmées partent de sessions distinctes.
- L’intégrale montre aussi le refus, la conversation latérale et les retours. L’extrait conserve les deux victoires et les deux contrôles. Écran supérieur muet, une capture toutes les huit images, vitesse normale.
