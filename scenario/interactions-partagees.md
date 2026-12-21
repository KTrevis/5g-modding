# Interactions partagées entre les cartes

[Retour au parcours](progression.md) · [Inventaire par carte](#inventaire-par-carte) · [Échanges](#échanges-avec-les-pnj) · [Assistants](#assistants-du-professeur) · [Centres et PC](#centres-et-pc) · [Achats](#achats-et-ventes)

Un même guichet peut changer de texte selon la progression. À l'inverse, une case sans PNJ peut ouvrir un dialogue. Les identifiants ci-dessous permettent de retrouver les variantes anglaises. Toutes les coordonnées sont celles des cartes Rouge et Bleu.

## Fonctions communes du mod

- [Dresseurs fixes](../mods/kanto/trainer.lua) — donner la position dans la matrice et la portée dégagée devant le dresseur. La portée zéro réserve le combat au dialogue direct. Le [déclencheur partagé](../mods/kanto/trainer_sight.lua) filtre les pas dans l’axe du dresseur. Eidos vérifie la hauteur et les obstacles pour les PNJ natifs et les PNJ ajoutés. Il affiche le « ! », attend la fin de l’animation, fait avancer le dresseur jusqu’à la case voisine puis tourne le joueur. Le dialogue direct conserve sa propre orientation.
- [Objets au sol](../mods/kanto/pickup.lua) — utiliser le même indicateur pour une Poké Ball visible ou une case cachée. Un refus du sac laisse le ramassage disponible. Le script valide le don avant le dialogue. Une clé déjà présente ne crée pas de deuxième exemplaire. Le texte de découverte reste lisible sur deux écrans. En mode écran unique, Eidos affiche aussi la carte de l’objet et son icône. La remise appelle le jingle 1302 par défaut ou 1303 pour une clé.
- [Force](../mods/kanto/field_moves.lua) — vérifier la CS04, le badge Prisme et la présence de Force chez un Pokémon de l’équipe hors œuf. Chaque carte conserve la direction de poussée et les effets sur le décor. Voir les [animations des capacités et les destinations de Vol](capacites-terrain.md).

Les [captures des objets et de Force](../build-atlas/audit/objets/objets-force.mp4) utilisent des copies de démo avec CS04, badge et Force. Chaque extrait commence par un placement de test. Les trois énigmes et plusieurs variantes de ramassage sont filmées à vitesse normale.

## Déplacements des personnages

- [Kenon](../kenon/docs/lua-people.md) enregistre une liste de personnages dans [kenon_npcs.lua](../mods/kanto/kenon_npcs.lua). Le [chargement](../mods/kanto/editor_actors.lua) rattache les dresseurs au système des duels et les habitants à la gestion des dialogues. Les personnages dont la présence dépend d’une quête restent dans leurs scripts.
- [Les déplacements autonomes](../mods/kanto/ambient.lua) proposent les modes `still`, `turn`, `horizontal`, `vertical` et `wander`. Le rayon vaut de une à quatre cases sur chaque axe. Le moteur vérifie chaque pas. Le personnage attend quand le joueur est à côté ou quand une scène est en cours.
- Pour une scène, utiliser `Q.walk(actor, steps, timeout)`. Pour une marche simultanée, lancer la séquence du personnage, déplacer le joueur puis appeler `Q.waitForWalk(actor, timeout)`. Ces fonctions bloquent les directions pendant l’attente et renvoient le résultat, la cause d’un éventuel échec et la dernière position connue. Un dépassement du délai suspend le trajet. Voir [le guide du SDK](../eidos/docs/lua-quests.md).
- Les [tests du chargement](../mods/kanto/tests/editor_actors.lua) vérifient le rayon, l’arrêt au contact, la reprise, la quatrième capacité, la victoire après rechargement et les trajets interrompus.

## Vérifications dans Eidos

- Le [montage chapitré](../build-atlas/vague-tech/kanto.mp4) montre le laboratoire, la Route 1, la forêt, la présentation d’un objet, deux duels de la Route 3, un dresseur créé dans Kenon, les cabines de Léo et les capacités de terrain.
- Les [scènes complètes de déplacement](../build-atlas/vague-tech/terrain/cinematiques.mp4) comprennent aussi la remise du colis, les rencontres du rival, le choix du fossile, le passage de Carmin, le départ du garde Rocket et l’escorte du Maître. Les captures utilisent une copie de la sauvegarde de démo. Les placements et les étapes de quête sont préparés séparément. Les combats de cette série utilisent un Mewtwo de niveau 90. Le trajet du Maître commence après sa défaite.
- Les captures sont muettes et à vitesse normale. Le [ramassage sur deux écrans](../build-atlas/vague-tech/terrain/item.mp4) montre l’écran supérieur. Les [contrôles complémentaires des capacités](../build-atlas/vague-tech/cs/verifications.mp4) incluent les arrivées de Vol.

## Répliques pendant les combats

Les dresseurs ordinaires reçoivent une [fiche native temporaire](../mods/kanto/trainer_profile.lua) au premier duel. Le nom, la classe, l’équipe, l’IA et le multiplicateur de gains sont disponibles dès le choix de l’introduction. Eidos ajoute en mémoire les données des archives `a/0/9/0` à `a/0/9/3` et les répliques et noms des banques 189 et 190. Le numéro dépend de l’ordre des rencontres et reste local à la session. Seule la clé Lua stable du dresseur conserve sa victoire. Noir fournit 616 lignes. Eidos accepte les nouvelles fiches jusqu’à 1299.

- L’équipe contient de un à six tableaux `{espèce, niveau, talent, capacité1, capacité2, capacité3, capacité4}`. Les trois dernières capacités sont facultatives. Le [gestionnaire de combat](../mods/kanto/pewter_npcs.lua) applique le talent exact par `battle.trainer_mon`.
- Par défaut, la classe détermine les valeurs usuelles de Noir. Les options `ai` (0 à 7) et `moneyRate` (0 à 255) permettent de les ajuster. Le [calcul de base](../aletheia/src/game/ov093/btl_calc.c) multiplie par quatre le taux et le niveau du dernier Pokémon. Calvin rapporte ainsi 224 ₽ pour son Piafabec niveau 14.
- La réplique `defeat` apparaît à la défaite du dresseur, puis `after` lors des interactions suivantes. En l’absence de `defeat`, le moteur utilise `after`. Les scènes qui gèrent leur propre suite peuvent fournir uniquement un identifiant. Elles reçoivent une réplique neutre en combat.
- Les duels scénarisés du rival, des champions et de la Ligue conservent leurs introductions dédiées. Les anciennes versions d’Eidos sans `DefineTrainer` utilisent encore les six fiches ordinaires de secours, sélectionnées par taille d’équipe.

La [banque 189](../mods/kanto/a/0/0/2/189.msg) remplace les messages de défaite (type 1) et les interventions pendant le combat (types 17, 19 et 20). Les numéros à gauche sont les indices des enregistrements dans le membre 0 de `a/0/9/0`, selon le [format de Kenon](../kenon/core/src/trainer_text.rs). Pour ajouter un dresseur natif, vérifier aussi [blue.lua](../mods/kanto/blue.lua) et [maitre.lua](../mods/kanto/maitre.lua), puis actualiser le [contrôle de couverture](../eidos/tests/kanto_pilot.py).

## Lire les interactions du décor

Dans `engine/overworld/hidden_events.asm`, `CheckForHiddenEvent` cherche la carte puis la case **devant** le joueur. Les macros de `data/events/hidden_events.asm` se lisent dans l'ordre x, y. Leur quatrième argument change de sens selon la routine. Une direction inscrite dans la table ne suffit pas à imposer une orientation.

| Interaction | Condition et variante | Fichier 1G |
| --- | --- | --- |
| Affiches du laboratoire | À gauche, [`_PushStartText`](cartes/text_2.md#pushstarttext). À droite, [`_SaveOptionText`](cartes/text_2.md#saveoptiontext) pour 0 ou 1 espèce obtenue, puis [`_StrengthsAndWeaknessesText`](cartes/text_2.md#strengthsandweaknessestext) dès 2. | `engine/events/hidden_events/oaks_lab_posters.asm` |
| Courriel du laboratoire | Les deux cases du bureau renvoient à [`_OakLabEmailText`](cartes/text_2.md#oaklabemailtext) en regardant vers le haut. | `engine/events/hidden_events/oaks_lab_email.asm` |
| Cahier de Jadielle | Les trois premiers textes proposent de continuer via [`_TurnPageText`](cartes/text_2.md#turnpagetext). Si le joueur poursuit, les textes 4 et 5 s'enchaînent. À Céladopole, le cahier renvoie directement à [`TMNotebookText`](cartes/text_2.md#tmnotebooktext). | `engine/events/hidden_events/school_notebooks.asm` |
| Tableau | `ViridianSchoolBlackboard` propose cinq altérations de statut. À Céladopole, la même routine d'entrée reçoit `LinkCableHelp` et ouvre l'aide à la connexion. | `engine/events/hidden_events/school_blackboard.asm` |
| Statues des arènes | Regarder vers le haut. Le masque de `data/maps/badge_maps.asm` appliqué à `wBeatGymFlags` sélectionne [`_GymStatueText1`](cartes/text_2.md#gymstatuetext1) avant la victoire ou [`_GymStatueText2`](cartes/text_2.md#gymstatuetext2) après. | `engine/events/hidden_events/gym_statues.asm` |
| Bancs | `PrintBenchGuyText` recherche la carte et la direction dans `data/events/bench_guys.asm`. Cette seconde table attend un regard vers la gauche. Une mauvaise direction peut désaligner la lecture en 1G. | `engine/events/hidden_events/bench_guys.asm` |
| Jumelles de gauche, Route 15 | Regarder vers le haut. Après [`_Route15UpstairsBinocularsText`](cartes/text_2.md#route15upstairsbinocularstext), le jeu émet le cri et affiche l'image d'Artikodin. | `engine/events/hidden_events/route_15_binoculars.asm` |
| Poubelles de [Carmin](carmin.md) | Les 15 indices vont de 0 à 14. Distinguer les états `EVENT_1ST_LOCK_OPENED` et `EVENT_2ND_LOCK_OPENED`. Vérifier une erreur entre les deux réussites. | `engine/events/hidden_events/vermilion_gym_trash.asm` |
| Quiz de [Cramois’Île](cramois-ile.md) | Le haut de l'octet désigne le choix attendu, le bas le numéro de question. Oui vaut 0. Une erreur ne programme le combat que si le dresseur n'a pas déjà perdu. | `engine/events/hidden_events/cinnabar_gym_quiz.asm` |

### Interactions déterminées par les tuiles

`engine/events/hidden_events/bookshelves.asm` → `PrintBookshelfText` compare le jeu de tuiles et la tuile regardée vers le haut à `data/tilesets/bookshelf_tile_ids.asm`. Ces 17 associations ne sont pas des coordonnées fixes. Elles couvrent notamment les cartes murales, rayonnages, livres, statues et ascenseurs.

- `engine/events/hidden_events/book_or_sculpture.asm` distingue la sculpture de Taupiqueur des livres grâce au jeu de tuiles `MANSION` et à la tuile supplémentaire `$38`.
- `engine/events/hidden_events/indigo_plateau_statues.asm` présente [`_IndigoPlateauStatuesText1`](cartes/text_2.md#indigoplateaustatuestext1), puis le texte 2 si x est impair et le texte 3 si x est pair.
- Sans correspondance, `engine/events/card_key.asm` → `PrintCardKeyText` vérifie les cartes de la [Sylphe](safrania.md). Les portes utilisent les tuiles `$18` et `$24`, avec `$5e` en plus au 11F. Tester la même porte avant et après la Carte Magnétique, puis après un changement d'étage.

### Objets et jetons cachés

`engine/events/hidden_items.asm` → `FindHiddenItemOrCoinsIndex` identifie une trouvaille par la carte et ses coordonnées. Deux exemplaires du même objet à des positions différentes ont des états indépendants.

- **Objets** — `data/events/hidden_item_coords.asm` indexe `wObtainedHiddenItemsFlags`. Après [`_FoundHiddenItemText`](cartes/text_2.md#foundhiddenitemtext), un échec du don affiche [`_HiddenItemBagFullText`](cartes/text_2.md#hiddenitembagfulltext). Le jeu pose le drapeau seulement si le don réussit.
- **Jetons** — `data/events/hidden_coins.asm` indexe `wObtainedHiddenCoinsFlags`. Sans `COIN_CASE`, aucune récupération. Le jeu valide la case avant de tester le plafond de 9 999. À ce plafond, il enchaîne [`_FoundHiddenCoins2Text`](cartes/text_2.md#foundhiddencoins2text) et [`_DroppedHiddenCoinsText`](cartes/text_2.md#droppedhiddencoinstext).
- **Écart de quantité** — à (11, 7) au casino, la table prévoit 40 jetons. La routine saute vers `.bcd20` et en crédite 20. Le tableau conserve l'argument de référence.
- **Machines du casino** — `engine/slots/game_corner_slots.asm` → `StartSlotMachine` traite les clés oubliées, la pause déjeuner et la panne avant le contrôle d'accès au jeu. Les trois cases concernées ont un argument distinct dans l'inventaire.

## Échanges avec les PNJ

`data/events/trades.asm` associe l'espèce cédée, l'espèce reçue, la famille de textes et le surnom. `engine/events/in_game_trades.asm` → `DoInGameTradeDialogue` consulte `wCompletedInGameTradeFlags` pour chaque échange. Les deux offres dans la même pièce de Cramois’Île ont des états séparés.

| Carte et script | Céder | Recevoir | Surnom | Série |
| --- | --- | --- | --- | --- |
| `scripts/Route2TradeHouse.asm` | Abra | Mr. Mime | MARCEL | 1 |
| `scripts/CeruleanTradeHouse.asm` | Poliwhirl | Jynx | LOLA | 2 |
| `scripts/UndergroundPathRoute5.asm` | Nidoran♂ | Nidoran♀ | SPOT | 3 |
| `scripts/VermilionTradeHouse.asm` | Spearow | Farfetch'd | DUX | 3 |
| `scripts/Route11Gate2F.asm` | Nidorino | Nidorina | TERRY | 1 |
| `scripts/Route18Gate2F.asm` | Slowbro | Lickitung | MARC | 1 |
| `scripts/CinnabarLabTradeRoom.asm` | Raichu | Electrode | DORIS | 2 |
| `scripts/CinnabarLabTradeRoom.asm` | Venonat | Tangela | CRINKLES | 3 |
| `scripts/CinnabarLabFossilRoom.asm` | Ponyta | Seel | SAILOR | 1 |

Pour chaque série, remplacer **n** par 1, 2 ou 3 dans les identifiants suivants.

1. `_WannaTrade{n}Text` propose l'échange. Un refus ou une annulation dans l'équipe renvoie à `_NoTrade{n}Text`.
2. Une espèce incorrecte déclenche `_WrongMon{n}Text`. Le joueur peut réessayer.
3. Si l'espèce convient, le Pokémon reçu prend le niveau de celui que le joueur cède. Le jeu marque l'échange, affiche [`_ConnectCableText`](cartes/text_7.md#connectcabletext), lance l'animation puis affiche [`_TradedForText`](cartes/text_7.md#tradedfortext) et `_Thanks{n}Text`.
4. Les visites suivantes affichent `_AfterTrade{n}Text`. La mention d'évolution dans la série 2 provient d'une autre édition. Elle ne modifie pas ces deux échanges.

La dixième configuration, Butterfree contre Beedrill surnommé CHIKUCHIKU, est inutilisée. La série 1 correspond à `TRADE_DIALOGSET_CASUAL`, la 2 à `TRADE_DIALOGSET_EVOLUTION` et la 3 à `TRADE_DIALOGSET_HAPPY` dans `constants/script_constants.asm`.

## Assistants du professeur

Dans `engine/events/oaks_aide.asm`, `OaksAideScript` compte les bits de `wPokedexOwned`. Une espèce vue seule ne compte pas. L'égalité avec le seuil suffit. Le script de chaque poste attend `OAKS_AIDE_GOT_ITEM` pour valider la remise.

| Poste | Minimum obtenu | Récompense | État après le don |
| --- | ---: | --- | --- |
| `scripts/Route2Gate.asm` | 10 | Flash | `EVENT_GOT_HM05` |
| `scripts/Route11Gate2F.asm` | 30 | Itemfinder | `EVENT_GOT_ITEMFINDER` |
| `scripts/Route15Gate2F.asm` | 50 | Exp. All | `EVENT_GOT_EXP_ALL` |

Après [`_OaksAideHiText`](cartes/text_1.md#oaksaidehitext), un refus affiche [`_OaksAideComeBackText`](cartes/text_1.md#oaksaidecomebacktext). Un total insuffisant affiche [`_OaksAideUhOhText`](cartes/text_1.md#oaksaideuhohtext). Si le seuil est atteint, [`_OaksAideHereYouGoText`](cartes/text_1.md#oaksaidehereyougotext) précède [`_OaksAideNoRoomText`](cartes/text_1.md#oaksaidenoroomtext) ou [`_OaksAideGotItemText`](cartes/text_1.md#oaksaidegotitemtext). Après le don, le poste utilise sa propre explication.

## Centres et PC

- **Soins** — `engine/events/pokecenter.asm` → `DisplayPokemonCenterDialogue_` pose `BIT_USED_POKECENTER` avant le choix. Dès que ce bit est présent, le jeu saute [`_ShallWeHealYourPokemonText`](cartes/text_4.md#shallwehealyourpokemontext) mais conserve le choix. Le refus mène à [`_PokemonCenterFarewellText`](cartes/text_4.md#pokemoncenterfarewelltext). L'acceptation appelle `SetLastBlackoutMap`, puis `HealParty`, l'animation et [`_PokemonFightingFitText`](cartes/text_4.md#pokemonfightingfittext) avant les adieux.
- **Chambre** — `engine/events/hidden_events/reds_room.asm` → `OpenRedsPC` ouvre directement le stockage personnel. Le PC de la chambre permet de retirer la Potion du [prologue](rival.md).
- **Centre** — `engine/events/hidden_events/pokecenter_pc.asm` impose un regard vers le haut. `DisplayPCMainMenu` dans `engine/pokemon/bills_pc.asm` assemble le menu. `PCMainMenu` dans `engine/menus/pc.asm` dirige vers chaque service.
- **Club Link** — `engine/link/cable_club_npc.asm` → `CableClubNPC` affiche [`_CableClubNPCMakingPreparationsText`](cartes/text_5.md#cableclubnpcmakingpreparationstext) avant le Pokédex. Après son obtention, distinguer la tentative de connexion, le délai expiré, l'invitation à sauvegarder et l'abandon. Ces échanges entre joueurs sont indépendants des neuf offres des PNJ.

| État | Changement au PC du Centre |
| --- | --- |
| Début | Stockage des Pokémon, PC du joueur et sortie |
| `EVENT_GOT_POKEDEX` | Consultation de l'évaluation via `engine/menus/oaks_pc.asm` |
| `EVENT_MET_BILL` | Le nom du propriétaire remplace l'anonymat, de [`_AccessedSomeonesPCText`](cartes/text_2.md#accessedsomeonespctext) à [`_AccessedBillsPCText`](cartes/text_2.md#accessedbillspctext) |
| Pokédex et `wNumHoFTeams` non nul | Consultation du Panthéon via `engine/menus/league_pc.asm` |

## Achats et ventes

- `data/items/marts.asm` définit le stock de chaque vendeur. À [Jadielle](jadielle.md), le vendeur passe à `ViridianMartClerkText` après la livraison. À [Céladopole](celadopole.md), deux vendeurs du même étage peuvent utiliser des stocks différents.
- `engine/events/pokemart.asm` → `DisplayPokemartDialogue_` sépare l'achat, la vente et la sortie. À l'achat, distinguer annulation, fonds insuffisants et sac plein. Le débit suit l'ajout réussi. À la vente, le jeu refuse les objets clés et les CS. Un sac vide affiche [`_PokemartItemBagEmptyText`](cartes/text_4.md#pokemartitembagemptytext). Le prix de revente est réduit de moitié.
- `engine/events/vending_machine.asm` → `VendingMachineMenu` utilise `data/items/vending_prices.asm`. Les tarifs de Fresh Water, Soda Pop et Lemonade sont 200, 300 et 350. La vérification initiale compare toujours le solde à 200 avant de charger le prix final. Tester les soldes de 199 à 350, le refus, le sac plein et la consommation d'une boisson aux [postes de Safrania](passages.md).

## Inventaire par carte

Les 217 entrées de `data/events/hidden_events.asm` sont regroupées par carte, routine et argument. Chaque paire représente une case (x, y). La dernière colonne indique les lignes de la source à la [révision du projet](progression.md#références-locales). Les trois entrées annotées comme inaccessibles restent visibles pour distinguer les données du contenu jouable. Les directions de cette table sont des arguments bruts.

| Carte 1G | Case(s) | Routine | Argument | Lignes |
| --- | --- | --- | --- | ---: |
| `TRADE_CENTER` | (5, 4) | `CableClubRightGameboy` | `ANY_FACING` | 127 |
| `TRADE_CENTER` | (4, 4) | `CableClubLeftGameboy` | `ANY_FACING` | 128 |
| `COLOSSEUM` | (5, 4) | `CableClubRightGameboy` | `ANY_FACING` | 132 |
| `COLOSSEUM` | (4, 4) | `CableClubLeftGameboy` | `ANY_FACING` | 133 |
| `REDS_HOUSE_2F` | (0, 1) | `OpenRedsPC` | `SPRITE_FACING_UP` | 137 |
| `REDS_HOUSE_2F` | (3, 5) | `PrintRedSNESText` | `ANY_FACING` | 138 |
| `BLUES_HOUSE` | (0, 1) · (1, 1) · (7, 1) | `PrintBookcaseText` | `SPRITE_FACING_UP` | 142–144 |
| `OAKS_LAB` | (4, 0) | `DisplayOakLabLeftPoster` | `SPRITE_FACING_UP` | 148 |
| `OAKS_LAB` | (5, 0) | `DisplayOakLabRightPoster` | `SPRITE_FACING_UP` | 149 |
| `OAKS_LAB` | (0, 1) · (1, 1) | `DisplayOakLabEmailText` | `SPRITE_FACING_UP` | 150–151 |
| `VIRIDIAN_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 155 |
| `VIRIDIAN_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 156 |
| `VIRIDIAN_SCHOOL_HOUSE` | (3, 4) | `PrintNotebookText` | `ViridianSchoolNotebook` | 163 |
| `VIRIDIAN_SCHOOL_HOUSE` | (3, 0) | `PrintBlackboardLinkCableText` | `ViridianSchoolBlackboard` | 164 |
| `VIRIDIAN_GYM` | (15, 15) · (18, 15) | `GymStatues` | `SPRITE_FACING_UP` | 168–169 |
| `MUSEUM_1F` | (2, 3) | `AerodactylFossil` | `SPRITE_FACING_UP` | 173 |
| `MUSEUM_1F` | (2, 6) | `KabutopsFossil` | `SPRITE_FACING_UP` | 174 |
| `PEWTER_GYM` | (3, 10) · (6, 10) | `GymStatues` | `SPRITE_FACING_UP` | 178–179 |
| `PEWTER_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 186 |
| `PEWTER_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 187 |
| `CERULEAN_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 191 |
| `CERULEAN_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 192 |
| `CERULEAN_GYM` | (3, 11) · (6, 11) | `GymStatues` | `SPRITE_FACING_UP` | 196–197 |
| `LAVENDER_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 204 |
| `LAVENDER_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 205 |
| `VERMILION_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 209 |
| `VERMILION_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_UP` | 210 |
| `VERMILION_GYM` | (3, 14) · (6, 14) | `GymStatues` | `SPRITE_FACING_UP` | 214–215 |
| `VERMILION_GYM` | (6, 1) | `PrintTrashText` | `SPRITE_FACING_DOWN` | 216 |
| `VERMILION_GYM` | (1, 7) | `GymTrashScript` | Index 0 | 218 |
| `VERMILION_GYM` | (1, 9) | `GymTrashScript` | Index 1 | 219 |
| `VERMILION_GYM` | (1, 11) | `GymTrashScript` | Index 2 | 220 |
| `VERMILION_GYM` | (3, 7) | `GymTrashScript` | Index 3 | 221 |
| `VERMILION_GYM` | (3, 9) | `GymTrashScript` | Index 4 | 222 |
| `VERMILION_GYM` | (3, 11) | `GymTrashScript` | Index 5 | 223 |
| `VERMILION_GYM` | (5, 7) | `GymTrashScript` | Index 6 | 224 |
| `VERMILION_GYM` | (5, 9) | `GymTrashScript` | Index 7 | 225 |
| `VERMILION_GYM` | (5, 11) | `GymTrashScript` | Index 8 | 226 |
| `VERMILION_GYM` | (7, 7) | `GymTrashScript` | Index 9 | 227 |
| `VERMILION_GYM` | (7, 9) | `GymTrashScript` | Index 10 | 228 |
| `VERMILION_GYM` | (7, 11) | `GymTrashScript` | Index 11 | 229 |
| `VERMILION_GYM` | (9, 7) | `GymTrashScript` | Index 12 | 230 |
| `VERMILION_GYM` | (9, 9) | `GymTrashScript` | Index 13 | 231 |
| `VERMILION_GYM` | (9, 11) | `GymTrashScript` | Index 14 | 232 |
| `CELADON_MANSION_2F` | (0, 5) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 236 |
| `CELADON_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 240 |
| `CELADON_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 241 |
| `CELADON_GYM` | (3, 15) · (6, 15) | `GymStatues` | `SPRITE_FACING_UP` | 245–246 |
| `GAME_CORNER` | (18, 15) · (18, 14) · (18, 13) · (18, 12) · (18, 11) · (13, 10) | `StartSlotMachine` | `ANY_FACING` | 250–254, 256 |
| `GAME_CORNER` | (13, 11) · (13, 13) · (13, 14) · (13, 15) · (12, 15) · (12, 14) | `StartSlotMachine` | `ANY_FACING` | 257, 259–263 |
| `GAME_CORNER` | (12, 13) · (12, 12) · (12, 11) · (12, 10) · (7, 10) · (7, 11) | `StartSlotMachine` | `ANY_FACING` | 264–269 |
| `GAME_CORNER` | (7, 12) · (7, 13) · (7, 14) · (7, 15) · (6, 15) · (6, 14) | `StartSlotMachine` | `ANY_FACING` | 270–275 |
| `GAME_CORNER` | (6, 13) · (6, 11) · (6, 10) · (1, 10) · (1, 11) · (1, 12) | `StartSlotMachine` | `ANY_FACING` | 276, 278–282 |
| `GAME_CORNER` | (1, 13) · (1, 14) · (1, 15) | `StartSlotMachine` | `ANY_FACING` | 283–285 |
| `GAME_CORNER` | (18, 10) | `StartSlotMachine` | `SLOTS_SOMEONESKEYS` | 255 |
| `GAME_CORNER` | (13, 12) | `StartSlotMachine` | `SLOTS_OUTTOLUNCH` | 258 |
| `GAME_CORNER` | (6, 12) | `StartSlotMachine` | `SLOTS_OUTOFORDER` | 277 |
| `GAME_CORNER` | (0, 8) · (1, 16) · (3, 14) · (4, 12) · (9, 15) · (16, 14) | `HiddenCoins` | `COIN + 10` | 287–288, 290–291, 293–294 |
| `GAME_CORNER` | (10, 16) · (12, 15) | `HiddenCoins` | `COIN + 10` | 295, 298 |
| `GAME_CORNER` | (3, 11) · (9, 12) | `HiddenCoins` | `COIN + 20` | 289, 292 |
| `GAME_CORNER` | (11, 7) | `HiddenCoins` | `COIN + 40` | 296 |
| `GAME_CORNER` | (15, 8) | `HiddenCoins` | `COIN + 100` | 297 |
| `CELADON_HOTEL` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 302 |
| `CELADON_HOTEL` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 303 |
| `FUCHSIA_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 307 |
| `FUCHSIA_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_UP` | 308 |
| `FUCHSIA_GYM` | (3, 15) · (6, 15) | `GymStatues` | `SPRITE_FACING_UP` | 312–313 |
| `CINNABAR_GYM` | (17, 13) | `GymStatues` | `SPRITE_FACING_UP` | 317 |
| `CINNABAR_GYM` | (15, 7) | `PrintCinnabarQuiz` | Question 1 · Yes | 319 |
| `CINNABAR_GYM` | (10, 1) | `PrintCinnabarQuiz` | Question 2 · No | 320 |
| `CINNABAR_GYM` | (9, 7) | `PrintCinnabarQuiz` | Question 3 · No | 321 |
| `CINNABAR_GYM` | (9, 13) | `PrintCinnabarQuiz` | Question 4 · No | 322 |
| `CINNABAR_GYM` | (1, 13) | `PrintCinnabarQuiz` | Question 5 · Yes | 323 |
| `CINNABAR_GYM` | (1, 7) | `PrintCinnabarQuiz` | Question 6 · No | 324 |
| `CINNABAR_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_UP` | 328 |
| `CINNABAR_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 329 |
| `SAFFRON_GYM` | (9, 15) | `GymStatues` | `SPRITE_FACING_UP` | 333 |
| `MT_MOON_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 337 |
| `MT_MOON_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 338 |
| `ROCK_TUNNEL_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 342 |
| `ROCK_TUNNEL_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 343 |
| `VIRIDIAN_FOREST` | (1, 18) | `HiddenItems` | `POTION` | 347 |
| `VIRIDIAN_FOREST` | (16, 42) | `HiddenItems` | `ANTIDOTE` | 348 |
| `MT_MOON_B2F` | (18, 12) | `HiddenItems` | `MOON_STONE` | 352 |
| `MT_MOON_B2F` | (33, 9) | `HiddenItems` | `ETHER` | 353 |
| `INDIGO_PLATEAU` | (8, 13) | `PrintIndigoPlateauHQText` | `$ff` · inaccessible | 357 |
| `INDIGO_PLATEAU` | (11, 13) | `PrintIndigoPlateauHQText` | `SPRITE_FACING_DOWN` · inaccessible | 358 |
| `ROUTE_25` | (38, 3) | `HiddenItems` | `ETHER` | 362 |
| `ROUTE_25` | (10, 1) | `HiddenItems` | `ELIXER` | 363 |
| `ROUTE_9` | (14, 7) | `HiddenItems` | `ETHER` | 367 |
| `SS_ANNE_KITCHEN` | (13, 5) · (13, 7) | `PrintTrashText` | `SPRITE_FACING_DOWN` | 371–372 |
| `SS_ANNE_KITCHEN` | (13, 9) | `HiddenItems` | `GREAT_BALL` | 373 |
| `SS_ANNE_B1F_ROOMS` | (3, 1) | `HiddenItems` | `HYPER_POTION` | 377 |
| `ROUTE_10` | (9, 17) | `HiddenItems` | `SUPER_POTION` | 381 |
| `ROUTE_10` | (16, 53) | `HiddenItems` | `MAX_ETHER` | 382 |
| `ROCKET_HIDEOUT_B1F` | (21, 15) | `HiddenItems` | `PP_UP` | 386 |
| `ROCKET_HIDEOUT_B3F` | (27, 17) | `HiddenItems` | `NUGGET` | 390 |
| `ROCKET_HIDEOUT_B4F` | (25, 1) | `HiddenItems` | `SUPER_POTION` | 394 |
| `SAFFRON_POKECENTER` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_UP` | 398 |
| `SAFFRON_POKECENTER` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 399 |
| `POKEMON_TOWER_5F` | (4, 12) | `HiddenItems` | `ELIXER` | 403 |
| `ROUTE_13` | (1, 14) | `HiddenItems` | `PP_UP` | 407 |
| `ROUTE_13` | (16, 13) | `HiddenItems` | `CALCIUM` | 408 |
| `SAFARI_ZONE_GATE` | (10, 1) | `HiddenItems` | `NUGGET` · inaccessible | 412 |
| `SAFARI_ZONE_WEST` | (6, 5) | `HiddenItems` | `REVIVE` | 416 |
| `SILPH_CO_5F` | (12, 3) | `HiddenItems` | `ELIXER` | 420 |
| `SILPH_CO_9F` | (2, 15) | `HiddenItems` | `MAX_POTION` | 424 |
| `COPYCATS_HOUSE_2F` | (1, 1) | `HiddenItems` | `NUGGET` | 428 |
| `CERULEAN_CAVE_1F` | (14, 11) | `HiddenItems` | `RARE_CANDY` | 432 |
| `CERULEAN_CAVE_B1F` | (27, 3) | `HiddenItems` | `ULTRA_BALL` | 436 |
| `POWER_PLANT` | (17, 16) | `HiddenItems` | `MAX_ELIXER` | 440 |
| `POWER_PLANT` | (12, 1) | `HiddenItems` | `PP_UP` | 441 |
| `SEAFOAM_ISLANDS_B2F` | (15, 15) | `HiddenItems` | `NUGGET` | 445 |
| `SEAFOAM_ISLANDS_B4F` | (25, 17) | `HiddenItems` | `ULTRA_BALL` | 449 |
| `POKEMON_MANSION_1F` | (8, 16) | `HiddenItems` | `MOON_STONE` | 453 |
| `POKEMON_MANSION_1F` | (2, 5) | `Mansion1Script_Switches` | `SPRITE_FACING_UP` | 454 |
| `POKEMON_MANSION_2F` | (2, 11) | `Mansion2Script_Switches` | `SPRITE_FACING_UP` | 458 |
| `POKEMON_MANSION_3F` | (1, 9) | `HiddenItems` | `MAX_REVIVE` | 462 |
| `POKEMON_MANSION_3F` | (10, 5) | `Mansion3Script_Switches` | `SPRITE_FACING_UP` | 463 |
| `POKEMON_MANSION_B1F` | (1, 9) | `HiddenItems` | `RARE_CANDY` | 467 |
| `POKEMON_MANSION_B1F` | (20, 3) · (18, 25) | `Mansion4Script_Switches` | `SPRITE_FACING_UP` | 468–469 |
| `ROUTE_23` | (9, 44) | `HiddenItems` | `FULL_RESTORE` | 473 |
| `ROUTE_23` | (19, 70) | `HiddenItems` | `ULTRA_BALL` | 474 |
| `ROUTE_23` | (8, 90) | `HiddenItems` | `MAX_ETHER` | 475 |
| `VICTORY_ROAD_2F` | (5, 2) | `HiddenItems` | `ULTRA_BALL` | 479 |
| `VICTORY_ROAD_2F` | (26, 7) | `HiddenItems` | `FULL_RESTORE` | 480 |
| `UNUSED_MAP_6F` | (14, 11) | `HiddenItems` | `MAX_ELIXER` | 484 |
| `BILLS_HOUSE` | (1, 4) | `BillsHousePC` | `SPRITE_FACING_UP` | 488 |
| `VIRIDIAN_CITY` | (14, 4) | `HiddenItems` | `POTION` | 492 |
| `SAFARI_ZONE_WEST_REST_HOUSE` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 496 |
| `SAFARI_ZONE_WEST_REST_HOUSE` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 497 |
| `SAFARI_ZONE_EAST_REST_HOUSE` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 501 |
| `SAFARI_ZONE_EAST_REST_HOUSE` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 502 |
| `SAFARI_ZONE_NORTH_REST_HOUSE` | (0, 4) | `PrintBenchGuyText` | `SPRITE_FACING_LEFT` | 506 |
| `SAFARI_ZONE_NORTH_REST_HOUSE` | (13, 3) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 507 |
| `ROUTE_15_GATE_2F` | (1, 2) | `Route15GateLeftBinoculars` | `SPRITE_FACING_UP` | 511 |
| `MR_FUJIS_HOUSE` | (0, 1) · (1, 1) · (7, 1) | `PrintMagazinesText` | `SPRITE_FACING_DOWN` | 515–517 |
| `CELADON_MANSION_ROOF_HOUSE` | (3, 0) · (4, 0) | `PrintBlackboardLinkCableText` | `LinkCableHelp` | 521–522 |
| `CELADON_MANSION_ROOF_HOUSE` | (3, 4) | `PrintNotebookText` | `TMNotebook` | 523 |
| `FIGHTING_DOJO` | (3, 9) · (6, 9) | `PrintFightingDojoText` | `SPRITE_FACING_UP` | 527–528 |
| `FIGHTING_DOJO` | (4, 0) | `PrintFightingDojoText2` | `SPRITE_FACING_UP` | 529 |
| `FIGHTING_DOJO` | (5, 0) | `PrintFightingDojoText3` | `SPRITE_FACING_UP` | 530 |
| `INDIGO_PLATEAU_LOBBY` | (15, 7) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 534 |
| `CINNABAR_LAB_FOSSIL_ROOM` | (0, 4) · (2, 4) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 538–539 |
| `BIKE_SHOP` | (1, 0) · (2, 1) · (1, 2) · (3, 2) · (0, 4) · (1, 5) | `PrintNewBikeText` | `ANY_FACING` | 543–548 |
| `ROUTE_11` | (48, 5) | `HiddenItems` | `ESCAPE_ROPE` | 552 |
| `ROUTE_12` | (2, 63) | `HiddenItems` | `HYPER_POTION` | 556 |
| `SILPH_CO_11F` | (10, 12) | `OpenPokemonCenterPC` | `SPRITE_FACING_UP` | 560 |
| `ROUTE_17` | (15, 14) | `HiddenItems` | `RARE_CANDY` | 564 |
| `ROUTE_17` | (8, 45) | `HiddenItems` | `FULL_RESTORE` | 565 |
| `ROUTE_17` | (17, 72) | `HiddenItems` | `PP_UP` | 566 |
| `ROUTE_17` | (4, 91) | `HiddenItems` | `MAX_REVIVE` | 567 |
| `ROUTE_17` | (8, 121) | `HiddenItems` | `MAX_ELIXER` | 568 |
| `UNDERGROUND_PATH_NORTH_SOUTH` | (3, 4) | `HiddenItems` | `FULL_RESTORE` | 572 |
| `UNDERGROUND_PATH_NORTH_SOUTH` | (4, 34) | `HiddenItems` | `X_SPECIAL` | 573 |
| `UNDERGROUND_PATH_WEST_EAST` | (12, 2) | `HiddenItems` | `NUGGET` | 577 |
| `UNDERGROUND_PATH_WEST_EAST` | (21, 5) | `HiddenItems` | `ELIXER` | 578 |
| `CELADON_CITY` | (48, 15) | `HiddenItems` | `PP_UP` | 582 |
| `SEAFOAM_ISLANDS_B3F` | (9, 16) | `HiddenItems` | `MAX_ELIXER` | 586 |
| `VERMILION_CITY` | (14, 11) | `HiddenItems` | `MAX_ETHER` | 590 |
| `CERULEAN_CITY` | (15, 8) | `HiddenItems` | `RARE_CANDY` | 594 |
| `ROUTE_4` | (40, 3) | `HiddenItems` | `GREAT_BALL` | 598 |

## Fiches de référence 1G

[Colosseum](cartes/Colosseum.md) · [TradeCenter](cartes/TradeCenter.md)
