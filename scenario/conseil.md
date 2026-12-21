# Conseil des Quatre

Décors repris de `main` (`db959dea1`). La [visite des salles](../build-atlas/vague11/main/Ligue.mp4) montre cette version. Les captures des lots initiaux montrent les anciens décors.

[Progression de la Ligue](ligue.md) · [Script](../mods/kanto/conseil.lua) · [Tests](../mods/kanto/tests/conseil.lua)

Les quatre plans sont originaux. Les références locales indiquées dans la [progression](progression.md) servent aux règles et aux équipes. Les textes anglais ont été rédigés pour le mod.

| Salle | Plan et bloc | Script et texte dans pokered | Label avant combat | Équipe de data/trainers/parties.asm |
|---|---|---|---|---|
| 756 | [Lorelei](../maps/plans/conseil-lorelei.json) · 1545 | LoreleisRoom.asm | _LoreleisRoomLoreleiBeforeBattleText | Dewgong 54, Cloyster 53, Slowbro 54, Jynx 56, Lapras 56 |
| 757 | [Bruno](../maps/plans/conseil-bruno.json) · 1546 | BrunosRoom.asm | _BrunoBeforeBattleText | Onix 53, Hitmonchan 55, Hitmonlee 55, Onix 56, Machamp 58 |
| 758 | [Agatha](../maps/plans/conseil-agatha.json) · 1547 | AgathasRoom.asm | _AgathaBeforeBattleText | Gengar 56, Golbat 56, Haunter 55, Arbok 58, Gengar 60 |
| 759 | [Lance](../maps/plans/conseil-lance.json) · 1548 | LancesRoom.asm | _LancesRoomLanceBeforeBattleText | Gyarados 58, Dragonair 56, Dragonair 56, Aerodactyl 60, Dragonite 62 |

Les mêmes noms de fichiers se trouvent dans scripts/, text/ et data/maps/objects/. Les variantes de victoire et de rappel portent les suffixes EndBattleText et AfterBattleText. Les trois premiers refus de retour portent le suffixe DontRunAwayText. Les positions des fichiers PokemonLeague_* de pokefirered ont été consultées. Les géométries, les décors et les trajets sont propres à ces plans. Les capacités et talents sont adaptés à la 5G.

## Parcours et reprise

- Le hall lance la tentative avec leagueStage à 1. Chaque salle accepte son numéro de défi ou ce numéro plus un après victoire. Une étape incohérente ramène au hall. L’état permanent leagueChampion reste intact.
- Le seuil sud reste bloqué en [8,13] chez Olga, Aldo et Agatha, en [8,15] chez Peter. Le joueur rejoint [8,10]. S’il revient devant le seuil, un message explique le verrou et le joueur remonte d’une case.
- Le PNJ attend en [8,7]. Les trois premiers défis se lancent par interaction. Chez Lance, le joueur rejoint automatiquement [8,8] et le duel démarre. Cette approche rectiligne adapte WalkToLance. Une interaction reste disponible en cas d’interruption.
- La victoire ouvre [8,4] devant le passage 1, en [8,3]. Le passage de Lance mène au Maître en zone 760. Un second dialogue après victoire ne relance aucun duel.
- La sauvegarde Q1 conserve leagueStage. Le chargement rétablit les collisions et la conversation. Une défaite ou une égalité appelle plateau.defeat, soigne l’équipe et ramène au hall en [16,13] à l’étape 0.

## Ressources et contrôles

- [Bibliothèque fournie](sprites/hgss/README.md). Terrain de Dragoon, portraits de MufasaKong. Les conditions complémentaires de redistribution restent inconnues. Le joueur conserve ses graphismes 5G.
- Bruno et Lance utilisent les planches 39 et 41, codes 205 et 207, et les portraits conseil/bruno-1 et champions/peter-1. Les planches de terrain d’Olga et d’Agatha sont de **PurpleZaffre** (crédit obligatoire, redistribution interdite). Voir [les sources](sprites/README.md#conseil-des-quatre). Les bustes VS et les portraits en pied d’Olga et d’Agatha utilisent les GIF de Skidmarc25. Les portraits fixes et leurs palettes occupent les membres 616, 617, 623 et 632, 633, 639 de `a/0/7/2`.
- Les quatre équipes utilisent cinq places. Les lignes natives du Conseil conservent leurs introductions. Les messages proviennent de `176.msg` et les paires image/palette de `a/1/8/0`. L’ordre des bandeaux diffère de celui des combats.

| Personnage | Terrain | Classe | Ligne | Image / palette | Message |
| --- | --- | --- | --- | --- | --- |
| Olga (Lorelei) | 113 | 78 | 228 | 15 / 37 | 14 |
| Aldo (Bruno) | 205 | 79 | 229 | 17 / 39 | 16 |
| Agatha | 114 | 80 | 230 | 16 / 38 | 15 |
| Peter (Lance) | 207 | 81 | 231 | 18 / 40 | 17 |

- [Captures Eidos](../build-atlas/vague11/sprites/Conseil-VS.mp4) des dialogues de côté et des quatre introductions, sur profils préparés. Les vidéos des duels complets ci-dessous précèdent ce changement.
- Les simulations vérifient les vingt couples espèce/niveau, les deux verrous, les orientations, la reprise, les rejets d’étape, les victoires, les défaites et les égalités. Kenon a validé et compilé les quatre plans avec les voisins.
- Eidos sur copies de profil. Chaque défi commence au seuil, avec huit badges, l’étape préparée et Mewtwo niveau 100. Les sorties reprennent en [8,8] après victoire avec l’étape suivante préparée. Les vérifications annexes montrent les dialogues latéraux, les refus et une défaite contre Lorelei avec Chenipan niveau 2. Les vidéos muettes montrent l’écran supérieur à vitesse normale. L’extrait coupe les échanges intermédiaires et les essais annexes. L’intégrale conserve les quatre duels et ces essais.
- Une sauvegarde native Eidos sur profil temporaire a été créée en zone 758, à gauche d’Agatha. Après modification en mémoire puis restauration du point de contrôle, le terrain prêt en [9,7] a retrouvé Agatha, leagueStage à 3 et leagueChampion à vrai. Cet essai technique reste hors vidéo.
