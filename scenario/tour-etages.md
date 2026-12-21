# Tour Pokémon · Exorcistes et sanctuaire

[Retour à Lavanville](lavanville.md) · [Quêtes Lua](../mods/kanto/tower_floors.lua) · [Sauvegarde](../mods/kanto/tower_floors_fields.lua) · [Tests](../mods/kanto/tests/tower_floors.lua)

Les étages suivent la numérotation des sources. Le rez-de-chaussée est le 1F. Les positions ci-dessous utilisent les coordonnées locales `x, z` des plans 5G. Il est possible de défier les exorcistes sans Scope Sylphe.

| Étage | Exorcistes, positions et équipes | Objets |
| --- | --- | --- |
| [3F](../maps/plans/lavanville-tour-3.json) · 504 | Hope (15, 7) Fantominus 23, Carly (12, 11) Fantominus 24, Patricia (13, 17) Fantominus 22 | Corde Sortie (16, 6) |
| [4F](../maps/plans/lavanville-tour-4.json) · 505 | Paula (7, 14) Fantominus 24, Laurel (20, 10) deux Fantominus 23, Jody (18, 16) Fantominus 22 | Élixir (15, 12), Réveil (11, 12), PV Plus (13, 18) |
| [5F](../maps/plans/lavanville-tour-5.json) · 506 | Tammy (21, 10) Spectrum 23, Ruth (14, 8) Fantominus 22, Karina (10, 14) Fantominus 24, Janae (14, 19) Spectrum 22 | Pépite (9, 19), Élixir caché dans la stèle (8, 15) |
| [6F](../maps/plans/lavanville-tour-6.json) · 507 | Angelica (17, 13) trois Fantominus 22, Emilia (12, 9) Fantominus 24, Jennifer (21, 9) Fantominus 24 | Super Bonbon (6, 17), Précision + (18, 19) |

## Déroulement

- Parler à une exorciste ou entrer dans sa ligne de vue déclenche son duel. Une défaite permet une nouvelle tentative. Chaque victoire mémorise un indicateur indépendant `beatChanneler1` à `beatChanneler13`. Une nouvelle discussion donne seulement la réplique après le combat.
- La gardienne (15, 11) indique les quatre cases au sud-ouest. L’entrée dans le carré `x ∈ {13, 14}, z ∈ {12, 13}` restaure l’équipe. Les déplacements dans le carré ne répètent pas le soin. Une sortie autorise un nouveau soin. La fonction `purified(x,z)` est partagée avec [le contrôle des rencontres](../mods/kanto/tower_scope.lua) en zone 506.
- Les sept objets visibles et la stèle possèdent huit indicateurs distincts. Un refus du sac laisse chaque objet disponible. Les deux Élixirs sont indépendants. Les objets utilisent les identifiants natifs de Noir, vérifiés dans la banque 54 de `a/0/0/2`.
- Les rencontres sauvages et la mère d’Osselait restent gérées par le module du Scope. Les duels de dresseuses ne libèrent pas l’escalier du 6F.

## Sources et adaptation

- Révisions locales conformes à [la progression](progression.md). Pour chaque niveau, consulter les fiches [3F](cartes/PokemonTower3F.md), [4F](cartes/PokemonTower4F.md), [5F](cartes/PokemonTower5F.md) et [6F](cartes/PokemonTower6F.md).
- Dans pokered, `data/maps/objects/PokemonTower{3,4,5,6}F.asm` fixe les équipes et les objets visibles. `data/trainers/parties.asm` → `ChannelerData` donne les espèces et niveaux. Les scripts `scripts/PokemonTower{3,4,5,6}F.asm` définissent les portées. Voir aussi `PokemonTower5FPurifiedZoneCoords` et `data/events/hidden_events.asm` → `hidden_events_for POKEMON_TOWER_5F`.
- Les labels de référence dans `text/PokemonTower{3,4,5,6}F.asm` sont `_PokemonTower<étage>FChanneler<n>BattleText`, `EndBattleText` et `AfterBattleText`. Les indices vont de 1 à 3 sauf au 5F, où ils vont de 2 à 5. Voir aussi `_PokemonTower5FChanneler1Text` et `_PokemonTower5FPurifiedZoneText`. Le mod emploie des répliques anglaises originales et réunit les textes de fin de combat et de retour.
- Les positions sont adaptées des fichiers `data/maps/PokemonTower_{3,4,5,6}F/map.json` de pokefirered aux tombes et passages des plans. Le tapis visible mesure trois cases sur trois. Quatre cases reproduisent le fonctionnement de la zone de soin 1G. La bibliothèque HGSS fournie ne répertorie pas de Médium dédiée. La [correspondance de Noir](sprites/bw.csv) donne le sprite 184 et la classe 36. Les exorcistes utilisent les lignes ordinaires selon la taille de leur équipe. Les capacités des spectres sont fixées par le mod.

## Vérification

Les tests Lua simulent les treize victoires, une défaite, la persistance, le sac plein, les huit objets et les quatre cases de soin. Les essais Eidos isolent les scènes par téléportation sur une copie de sauvegarde. Ils utilisent Mewtwo niveau 75 avec Psyko pour les combats et 1 PV avant le premier soin. Ils ne constituent pas une traversée continue de la tour.
