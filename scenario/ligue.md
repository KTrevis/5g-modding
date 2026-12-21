# Plateau Indigo et Panthéon

## Tentative de Ligue

Dans le mod, le [hall du Plateau Indigo](plateau-indigo.md) propose les soins et la boutique. Après une défaite, le joueur y retrouve son équipe soignée et conserve ses badges et son éventuel titre. Une nouvelle inscription reprend au premier combat.

Les [salles du Conseil](conseil.md) utilisent les étapes 1 à 4. La reprise devant Agatha à l’étape 3 a été vérifiée dans Eidos sur une copie de profil.

La [salle du Maître](maitre.md) utilise l’étape 5 pour le combat et l’étape 6 pour l’escorte vers le Panthéon. Une défaite ramène au hall sans retirer un titre déjà acquis.

En cas de refus du moteur, [la scène](../mods/kanto/scene_retry.lua) tente l’action jusqu’à 16 fois. Sur la Route 23 et au guichet, le passage est validé après ouverture. Au Conseil, la victoire reste acquise si la porte résiste. Le joueur peut réessayer devant la porte ou en parlant au dresseur. Après une défaite, un pas relance le retour au hall. Chez le Maître, un pas permet de reprendre une scène interrompue sans rejouer un duel gagné.

Après la [Route Victoire](route-victoire.md), le hall propose soins et achats. À son chargement, `scripts/IndigoPlateauLobby.asm` teste puis efface `BIT_STARTED_ELITE_4`. Une tentative commencée entraîne la réinitialisation des événements du Conseil. Conserver les badges et l'accès au plateau indépendamment de cette série.

Les équipes figurent dans `data/trainers/parties.asm`. Chaque salle a un script et un fichier anglais de même nom sous `text/`.

| Ordre | Script | Équipe et niveaux | Premier texte anglais du combat |
| --- | --- | --- | --- |
| 1 | `scripts/LoreleisRoom.asm` | `LoreleiData` 53–56 | [`_LoreleisRoomLoreleiBeforeBattleText`](cartes/LoreleisRoom.md#loreleisroomloreleibeforebattletext) |
| 2 | `scripts/BrunosRoom.asm` | `BrunoData` 53–58 | [`_BrunoBeforeBattleText`](cartes/BrunosRoom.md#brunobeforebattletext) |
| 3 | `scripts/AgathasRoom.asm` | `AgathaData` 55–60 | [`_AgathaBeforeBattleText`](cartes/AgathasRoom.md#agathabeforebattletext) |
| 4 | `scripts/LancesRoom.asm` | `LanceData` 56–62 | [`_LancesRoomLanceBeforeBattleText`](cartes/LancesRoom.md#lancesroomlancebeforebattletext) |
| 5 | `scripts/ChampionsRoom.asm` | `Rival3Data` 59–65 | [`_ChampionsRoomRivalIntroText`](cartes/ChampionsRoom.md#championsroomrivalintrotext) |

- Dans les trois premières salles, distinguer la marche d'entrée, le refus de rebrousser chemin, l'interaction de combat et l'ouverture après victoire. Vérifier les deux cases de largeur de l'entrée.
- La quatrième salle verrouille l'accès derrière le joueur via `EVENT_LANCES_ROOM_LOCK_DOOR`. Suivre `WalkToLance` puis `LancesRoomLanceEndBattleScript`. La victoire pose `EVENT_BEAT_LANCE`. Le défi continue.
- Dans la dernière salle, le joueur avance automatiquement. `ChampionsRoomRivalReadyToBattleScript` sélectionne [la variante du rival](rival.md). Sur défaite, `ChampionsRoomRivalDefeatedScript` revient à `ResetRivalScript`. Sur victoire, le jeu pose `EVENT_BEAT_CHAMPION_RIVAL`.
- Le professeur entre, félicite le joueur, s'adresse au rival et conduit le joueur au Panthéon. Voir `text/ChampionsRoom.asm` → [`_ChampionsRoomOakCongratulatesPlayerText`](cartes/ChampionsRoom.md#championsroomoakcongratulatesplayertext), [`_ChampionsRoomOakDisappointedWithRivalText`](cartes/ChampionsRoom.md#championsroomoakdisappointedwithrivaltext) et [`_ChampionsRoomOakComeWithMeText`](cartes/ChampionsRoom.md#championsroomoakcomewithmetext).

## Fin et reprise

Dans le mod, le [Panthéon](pantheon.md) distingue la tentative en cours (`leagueStage`) du titre permanent (`leagueChampion`). Au rechargement, le marqueur `leagueReturn` confirme la sauvegarde de fin et déclenche le retour à Bourg Palette.

Dans `scripts/HallOfFame.asm`, le joueur avance de cinq cases et se tourne vers le professeur. Suivre `HallOfFameOakCongratulationsScript` et `text/HallOfFame.asm` → [`_HallOfFameOakText`](cartes/HallOfFame.md#halloffameoaktext).

1. Le jeu masque le garde de la [Caverne Azurée](apres-ligue.md) via `TOGGLE_CERULEAN_CAVE_GUY`.
2. `HallOfFameResetEventsAndSaveScript` appelle `HallOfFamePC` dans `engine/movie/credits.asm` pour présenter l'équipe puis le générique.
3. Le jeu réinitialise les scripts de salle et les événements de la Ligue, définit Bourg Palette comme point de retour, sauvegarde puis retourne à l'initialisation. Un indicateur temporaire de victoire en salle ne suffit donc pas à représenter l'accès permanent à la caverne.

**Contrôles 5G proposés** — perdre dans chaque salle et recommencer depuis le hall. Sauvegarder entre deux combats puis recharger. Vérifier le retour des commandes, la composition de l'équipe enregistrée, l'accès à la caverne et une deuxième victoire. Pour le placement, comparer les salles 3G de `data/maps/PokemonLeague_LoreleisRoom/map.json` à `data/maps/PokemonLeague_HallOfFame/map.json` aux futures zones 5G.

## Fiches de référence 1G

[AgathasRoom](cartes/AgathasRoom.md) · [BrunosRoom](cartes/BrunosRoom.md) · [ChampionsRoom](cartes/ChampionsRoom.md) · [HallOfFame](cartes/HallOfFame.md) · [IndigoPlateau](cartes/IndigoPlateau.md) · [IndigoPlateauLobby](cartes/IndigoPlateauLobby.md) · [LancesRoom](cartes/LancesRoom.md) · [LoreleisRoom](cartes/LoreleisRoom.md)
