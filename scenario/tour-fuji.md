# Lavanville · Retour de M. Fuji

Le [module Lua](../mods/kanto/tower_fuji.lua) gère les habitants, la dernière salle de la [Tour Pokémon](lavanville.md), le sauvetage et le don. Les [cinq indicateurs de sauvegarde](../mods/kanto/tower_fuji_fields.lua) sont indépendants. Une sauvegarde antérieure démarre avec les trois sbires présents et sans flûte.

## Du refuge à la Tour

- Dans la [ville](../maps/plans/lavanville.json), l’origine de la matrice vaut (256, 160). Trois habitants et quatre panneaux orientent le joueur. La fille demande si le joueur croit aux fantômes. Les deux réponses ont des dialogues distincts.
- Au [refuge](../maps/plans/lavanville-refuge.json), les deux bénévoles parlent de l’absence de M. Fuji. Leurs textes changent dès son retour. Psykokwak (4151), Nidorino (4130) et le magazine sur la table restent visibles.
- Au [7F](../maps/plans/lavanville-tour-7.json), les trois lignes de vue couvrent les cinq cases de l’allée. Parler à un sbire déclenche aussi le combat. La victoire valide `towerRocket1`, `towerRocket2` ou `towerRocket3`. Le sbire prononce son dernier texte, contourne le joueur puis disparaît vers l’escalier. La défaite autorise une nouvelle tentative.

| Case et direction | Équipe | Terrain / classe |
| --- | --- | --- |
| (12, 13) est | Deux Nosferapti et un Nosferalto, niv. 25 | 109 / 39 |
| (16, 11) ouest | Smogo et Soporifik, niv. 26 | 112 / 77 |
| (12, 9) est | Nosferapti, Rattata, Rattatac et Nosferapti, niv. 23 | 109 / 39 |

Les uniformes et les portraits viennent de la [bibliothèque HGSS](sprites/hgss/README.md). L’équipe centrale utilise la tenue féminine comme au repaire. Les capacités et talents sont adaptés à Noir. Le catalogue ne fournit pas de planche dédiée à M. Fuji. Le mod utilise le vieil homme en vert de Noir, code 69. Le joueur conserve ses sprites natifs.

## Sauvetage et don

1. Après les trois victoires, parler à M. Fuji en (14, 7). Le verrou d’Ossatueur relève du 6F. La réussite du transfert au refuge en (7, 8) valide `rescuedFuji`. En cas de refus du transfert, le joueur peut reparler à M. Fuji.
2. Ce seul indicateur change les dialogues du refuge, déplace M. Fuji vers (5, 5) et sert à libérer l’entrée de la [Sylphe](safrania.md). La Poké Flûte reste à obtenir.
3. Parler à M. Fuji au refuge. Si le sac refuse l’objet 644, le joueur peut recommencer. Une fois la flûte dans le sac, `gotPokeFlute` empêche un second don. Les deux Ronflex relèvent des [routes du sud](routes-12-18.md).

## Références et vérifications

Révisions locales vérifiées contre [la progression](progression.md). Les dialogues anglais du mod sont originaux. Les références de logique et de texte proviennent des dossiers `scripts/` et `text/` de pokered.

- [LavenderTown.asm](cartes/LavenderTown.md) — `LavenderTownLittleGirlText`, `_LavenderTownLittleGirlDoYouBelieveInGhostsText` et les panneaux.
- [PokemonTower7F.asm](cartes/PokemonTower7F.md) — `PokemonTower7FEndBattleScript`, `PokemonTower7FNPCCoordMovementTable`, `PokemonTower7FMrFujiText`, `_PokemonTower7FMrFujiRescueText`. Les équipes proviennent de `data/trainers/parties.asm`, `RocketData` 19 à 21.
- [MrFujisHouse.asm](cartes/MrFujisHouse.md) — `MrFujisHouseMrFujiText`, `_MrFujisHouseMrFujiPokeFluteNoRoomText`, `_MrFujisHouseMrFujiReceivedPokeFluteText` et variantes des bénévoles.
- Placement d’après `data/maps/<zone>/map.json` de pokefirered pour `LavenderTown`, `PokemonTower_7F` et `LavenderTown_VolunteerPokemonHouse`. Les habitants sont fixes. Le refuge tient compte des chaises et de la table du plan 5G.
- Le [test Lua](../mods/kanto/tests/tower_fuji.lua) simule les deux réponses, la défaite, les sorties des sbires, les rechargements, un transfert refusé, un sac plein et le don unique. Les captures Eidos utilisent un profil temporaire, des points de départ séparés et un Mewtwo de test pour les duels.
