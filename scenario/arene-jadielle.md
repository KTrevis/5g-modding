# Jadielle · Arène

## Sources et décisions

- Rouge/Bleu, révision `1982c0c`. Dans `scripts/ViridianGym.asm`, voir `ViridianGymArrowTilePlayerMovement`, `ViridianGymTrainerHeaders`, `ViridianGymGiovanniPostBattle`, `ViridianGymReceiveTM27` et `ViridianGymGiovanniText`.
- Dans `text/ViridianGym.asm`, voir les familles `_ViridianGymGiovanni*`, `_ViridianGymGuide*`, `_ViridianGymCooltrainerM*`, `_ViridianGymHiker*` et `_ViridianGymRocker*`. Les dialogues du mod sont originaux, en anglais.
- Équipes et niveaux de `data/trainers/parties.asm` et `data/maps/objects/ViridianGym.asm`. Capacités, talents et classes adaptés à Noir. Le Rappel optionnel de Rouge/Bleu ne figure pas sur le plan fourni et reste hors lot.
- Rouge Feu, révision `ce6406d`, `data/maps/ViridianCity_Gym/map.json` pour les positions indicatives. Le [plan existant](../maps/plans/jadielle-arene.json) reste intact. Le script masque les cinq figurants de la zone 438 et place le guide, les huit dresseurs et le champion. Les portées tiennent compte des cloisons. Samuel se décale en (13,6) pour laisser passer le joueur en (13,7).
- Giovanni reprend le sprite 185 et la classe 22 de la Sylphe. Le duel utilise la ligne 575 à cinq places avec le portrait fourni et une introduction de dresseur ordinaire. Le joueur conserve ses graphismes 5G.

## Déroulement

- [Jadielle](jadielle.md), zone 434. Le seuil (56,169) repousse le joueur en (56,170) si l’un des badges natifs 0 à 6 manque. La porte 3 mène à la porte 0 de l’arène. Entrée observée en (17,22), sortie sur trois cases vers (56,169).
- Les douze flèches conduisent en ligne droite au carré doré, avec une rotation du sprite toutes les 16 trames. Le sprite reprend la direction du trajet à l’arrêt. Depuis l’entrée, prendre la flèche de gauche sur la rangée 22, puis celle du haut en (2,20). Continuer vers (5,10) pour rejoindre les couloirs intérieurs.
- Les dresseurs engagent à vue ou au dialogue. Chaque victoire mémorise `viridianTrainer1` à `viridianTrainer8` selon le dresseur. Les duels restent facultatifs.
- Giovanni attend en (4,4). Rhinocorne 45, Triopikeur 42, Nidoqueen 44, Nidoking 45 et Rhinoféros 50. Une défaite conserve les duels déjà gagnés et laisse le champion disponible.
- La victoire écrit immédiatement `beatGiovanniGym`, désactive les huit défis et ouvre le duel tardif de la [Route 22](route-victoire.md). La remise du badge Terre vérifie le bit 7 avant et après écriture. Si elle échoue, reparler au champion.
- La CT27 Abîme utilise l’objet libre 658 dupliqué depuis 353, la machine interne TM119 et la capacité 90. Les 30 espèces compatibles suivent les données de Rouge/Bleu. L’objet 354 de Noir et sa capacité restent intacts. Le badge reste acquis si le sac refuse la CT. Le dialogue suivant reprend le don sans combat. Un exemplaire présent suffit. Après `gotTM27`, une dernière conversation fait partir Giovanni et mémorise `giovanniLeft`.

## Vérifications

- Tests Lua dans `mods/kanto/tests/` avec `viridian.lua`, `viridian_gym.lua`, `actors.lua`, `parcel.lua`, `hideout.lua`, `silph_office.lua` et `blaine.lua`. Chaque badge manquant, douze trajets, équipes, échec du badge, défaite, rechargements, sac plein, exemplaire existant, départ permanent et absence de doublon.
- Contrôle du plan par parcours du graphe dans `build-atlas/vague10/arene/grid.py`. Les 269 cases libres hors flèches sont accessibles et permettent de revenir à l’entrée. Aucun trajet forcé ne croise de mur ou de PNJ.
- Eidos sur copies de profil et de mod. Les scènes démarrent par téléportation près du déclencheur. Six ou sept badges préparés, Mewtwo niveau 100 avec Surf pour les victoires, Chenipan niveau 2 pour la défaite. Les essais de flèches isolés et le parcours utilisent les huit dresseurs déjà vaincus. Le test sac plein prépare la victoire et le badge, puis simule un refus unique de receiveItem. La défaite renvoie au point de reprise du profil de test (zone 390).
- Captures muettes de l’écran supérieur, une image sur deux trames pour les flèches et une sur huit ailleurs, encodées à 30 images/s. Aucun passage accéléré. Certains dialogues sont ralentis. L’intégrale réunit les prises distinctes. L’extrait conserve un défi à vue et tout le duel du champion. Les sauvegardes rechargées, le refus du badge et l’apprentissage de la CT ne sont pas filmés.
- [Intégrale](../build-atlas/vague10/arene/Arene-integrale.mp4) de 14 min 33 s et [extrait](../build-atlas/vague10/arene/Arene-extrait.mp4) de 4 min 42 s. Les deux fichiers passent le décodage intégral avec FFmpeg. Les douze destinations observées dans Eidos concordent avec le plan.
