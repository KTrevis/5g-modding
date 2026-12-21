# Portraits de combat

[Retour à l’inventaire](README.md) · [106 entrées de la table Noir](combat-bw.csv)

Les [quatre choix de portraits de face](README.md#créations-de-fans) concernent les classes 1G 17, 22, 44 et 46. Ils sont indépendants des correspondances HGSS et des sprites de terrain.

Un identifiant de classe décrit le combat. Il ne désigne ni un sprite de terrain ni directement un fichier graphique. Les colonnes HGSS donnent la classe et un exemple de dresseur qui l’utilise. Les candidats Noir sont des pistes par métier ou par rôle. Les numéros restent propres à chaque jeu.

La colonne « Décl. » compte les objets qui déclarent directement `OPP_*`. Les combats déclenchés par script, notamment les variantes de Blue, ne se déduisent pas de ce seul nombre. Voir [l’audit des équipes](../audit-lua/combats.md).

| ID 1G | Classe | Portrait | Décl. | Classe HGSS | Dresseur HGSS | Classe Noir | Correspondance HGSS | Remarque |
| ---: | --- | --- | ---: | --- | ---: | --- | --- | --- |
| 1 | `YOUNGSTER` | YoungsterPic | 12 | 2 `YOUNGSTER` | 8 | 2 | Même classe |  |
| 2 | `BUG_CATCHER` | BugCatcherPic | 13 | 6 `BUG_CATCHER` | 4 | — | Même classe |  |
| 3 | `LASS` | LassPic | 18 | 3 `LASS` | 22 | 3 | Même classe |  |
| 4 | `SAILOR` | SailorPic | 8 | 46 `SAILOR` | 39 | — | Même classe |  |
| 5 | `JR_TRAINER_M` | JrTrainerMPic | 9 | 4 `CAMPER` | 26 | — | Proche | Campeur, rôle proche |
| 6 | `JR_TRAINER_F` | JrTrainerFPic | 23 | 5 `PICNICKER` | 27 | — | Proche | Pique-niqueuse, rôle proche |
| 7 | `POKEMANIAC` | PokemaniacPic | 7 | 68 `POKE_MANIAC` | 23 | — | Même classe |  |
| 8 | `SUPER_NERD` | SuperNerdPic | 9 | 78 `SUPER_NERD` | 40 | — | Même classe |  |
| 9 | `HIKER` | HikerPic | 15 | 9 `HIKER` | 25 | 74 | Même classe |  |
| 10 | `BIKER` | BikerPic | 15 | 65 `BIKER` | 19 | 72 | Même classe |  |
| 11 | `BURGLAR` | BurglarPic | 6 | 63 `BURGLAR` | 14 | — | Même classe |  |
| 12 | `ENGINEER` | EngineerPic | 2 | 59 `WORKER` | — | 26/44 | Proche | Ouvrier, métier différent |
| 13 | `UNUSED_JUGGLER` | JugglerPic | 0 | — | — | — | Hors parcours | Sans équipe, portrait du Jongleur |
| 14 | `FISHER` | FisherPic | 11 | 11 `FISHERMAN` | 18 | 29 | Même classe |  |
| 15 | `SWIMMER` | SwimmerPic | 15 | 42 `SWIMMER_M` | 16 | 84 | Même classe |  |
| 16 | `CUE_BALL` | CueBallPic | 9 | 57 `ROUGHNECK` | — | 57 | Proche | Voyou, silhouette à comparer |
| 17 | `GAMBLER` | GamblerPic | 6 | — | — | — | Sans candidat | Aucun équivalent HGSS confirmé |
| 18 | `BEAUTY` | BeautyPic | 14 | 36 `BEAUTY` | 5 | — | Même classe |  |
| 19 | `PSYCHIC_TR` | PsychicPic | 4 | 49 `PSYCHIC_M` | 42 | — | Même classe |  |
| 20 | `ROCKER` | RockerPic | 2 | 52 `GUITARIST` | 41 | — | Proche | Guitariste, accessoire différent |
| 21 | `JUGGLER` | JugglerPic | 7 | 31 `JUGGLER` | 7 | 32 | Même classe | Arlequin 5G différent du Jongleur |
| 22 | `TAMER` | TamerPic | 5 | — | — | — | Sans candidat | Aucun dompteur confirmé |
| 23 | `BIRD_KEEPER` | BirdKeeperPic | 15 | 69 `BIRD_KEEPER_GS` | 29 | — | Même classe |  |
| 24 | `BLACKBELT` | BlackbeltPic | 9 | 14 `BLACK_BELT` | 17 | 51 | Même classe |  |
| 25 | `RIVAL1` | Rival1Pic | 2 | 110 `LEADER_BLUE` | 261 | 103 | Même personne | Blue plus âgé, duel du laboratoire déjà adapté en 5G |
| 26 | `PROF_OAK` | ProfOakPic | 0 | — | — | — | Hors parcours | Combat inutilisé, classe téléphonique exclue |
| 27 | `CHIEF` | ChiefPic | 0 | — | — | — | Hors parcours | Sans équipe, même image que Scientist |
| 28 | `SCIENTIST` | ScientistPic | 13 | 113 `SCIENTIST_GS` | 468 | 46/52 | Même classe |  |
| 29 | `GIOVANNI` | GiovanniPic | 3 | 124 `ROCKET_BOSS` | 700 | — | Même personne |  |
| 30 | `ROCKET` | RocketPic | 40 | 55 `TEAM_ROCKET` | 12 | — | Même classe | Sbire masculin, aucune équivalence Plasma retenue |
| 31 | `COOLTRAINER_M` | CooltrainerMPic | 6 | 24 `ACE_TRAINER_M` | 28 | 49/50 | Même classe |  |
| 32 | `COOLTRAINER_F` | CooltrainerFPic | 4 | 25 `ACE_TRAINER_F` | 36 | 49/50 | Même classe |  |
| 33 | `BRUNO` | BrunoPic | 1 | 112 `ELITE_FOUR_BRUNO` | 418 | — | Même personne |  |
| 34 | `BROCK` | BrockPic | 1 | 98 `LEADER_BROCK` | 253 | 104 | Même personne | Portrait HGSS fourni |
| 35 | `MISTY` | MistyPic | 1 | 103 `LEADER_MISTY` | 254 | — | Même personne |  |
| 36 | `LT_SURGE` | LtSurgePic | 1 | 104 `LEADER_LT_SURGE` | 255 | — | Même personne |  |
| 37 | `ERIKA` | ErikaPic | 1 | 105 `LEADER_ERIKA` | 256 | — | Même personne |  |
| 38 | `KOGA` | KogaPic | 1 | 89 `ELITE_FOUR_KOGA` | 247 | — | Même personne | Koga au Conseil des Quatre |
| 39 | `BLAINE` | BlainePic | 1 | 108 `LEADER_BLAINE` | 259 | — | Même personne |  |
| 40 | `SABRINA` | SabrinaPic | 1 | 107 `LEADER_SABRINA` | 258 | — | Même personne |  |
| 41 | `GENTLEMAN` | GentlemanPic | 5 | 34 `GENTLEMAN` | 37 | 76 | Même classe |  |
| 42 | `RIVAL2` | Rival2Pic | 0 | 110 `LEADER_BLUE` | 261 | 103 | Même personne | Blue plus âgé, pas de variante intermédiaire identifiée |
| 43 | `RIVAL3` | Rival3Pic | 0 | 110 `LEADER_BLUE` | 261 | 103 | Même personne | Blue champion 1G, champion d’arène dans HGSS |
| 44 | `LORELEI` | LoreleiPic | 1 | — | — | — | Sans candidat | Absente des classes de combat HGSS |
| 45 | `CHANNELER` | ChannelerPic | 16 | 82 `MEDIUM` | 46 | — | Proche | Médium, fonction proche |
| 46 | `AGATHA` | AgathaPic | 1 | — | — | — | Sans candidat | Absente des classes de combat HGSS |
| 47 | `LANCE` | LancePic | 1 | 86 `CHAMPION` | 244 | — | Même personne | Lance champion. Autre classe 123, dresseur 675 |

## Bilan et limites

- Sur les 44 classes du parcours, 21 ont la même classe dans HGSS et 13 correspondent à la même personne. Ces 34 lignes incluent trois versions de Blue pour une seule classe HGSS. Une identité commune ne garantit ni l’âge ni la tenue.
- Six lignes sont des rapprochements à examiner. Pour les deux classes HGSS 57 et 59, seule la constante est confirmée. Aucune entrée dans la liste des 738 dresseurs ne prouve leur utilisation.
- Quatre classes restent sans candidat HGSS retenu. Il s’agit du joueur de jeux d’argent, du dompteur, d’Olga et d’Agatha. Des créations de fans sont documentées pour [le joueur de jeux d’argent et le dompteur](fans-combat.md) et [les deux membres du Conseil](fans-conseil.md).
- Trois lignes hors parcours complètent la table 1G. Le Jongleur inutilisé et le Chief réemploient respectivement les graphismes du Jongleur et du Scientifique. Les équipes du professeur sont marquées inutilisées.
- Le joueur conserve ses vues de combat natives 5G. Les informations sur Red servent à identifier les références historiques et les adversaires. Red apparaît aussi comme adversaire HGSS, classe 109 et dresseur 260. La liste des portraits de dos HGSS ne fournit pas de dos nommé Red. Côté 1G, distinguer `RedPicFront`, `RedPicBack`, `OldManPicBack` pour la démonstration de capture, et les deux images de réduction du prologue. Aucun d’eux ne figure parmi les 47 classes.
- Les portraits de Pokémon et les effets spéciaux de combat sortent du périmètre des personnages.

Le [journal de DS Trainers 2.0](https://forums.pokemmo.com/index.php?%2Ftopic%2F75816-ds-trainers%2F=&comment=2056977&do=findComment) crédite aussi duncapham pour les portraits de l’ingénieur et du rocker. Ces deux rôles n’avaient qu’une analogie dans les classes HGSS. Les mêmes réserves de réutilisation que pour le dompteur s’appliquent.

## Vérification de Noir

Le [schéma Kenon](../../kenon/core/src/schemas.json) et les [adresses par version](../../kenon/core/src/addresses.json) donnent les clés de lecture de Noir US (IRBO). La table à `0x020A023C` contient 106 lignes pour 95 graphismes distincts. La banque de noms 191 ne fournit que 105 noms. La ligne 105 renvoie au graphisme 0 et ne porte aucun nom dans cette banque. Le [catalogue](combat-bw.csv) indique les groupes de huit membres de l’archive de face `a/0/7/2`. Les classes partageant un graphisme partagent aussi ses modifications.

Dans le [duel du laboratoire](../../mods/kanto/blue.lua), la classe 103 renvoie au graphisme 93. Le mod remplace les membres 744, 745 et 751. Ces trois fichiers diffèrent de Noir. Ils correspondent aux deux ressources graphiques et à la palette. Le rôle et les fichiers sont vérifiés. Le rendu, l’animation et les trois variantes de Blue restent à contrôler visuellement. Le code terrain 202 ne suffit pas à valider ce portrait.

## Sources

- Rouge/Bleu [classes](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/constants/trainer_constants.asm), [pointeurs des portraits](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/trainers/pic_pointers_money.asm), [équipes](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/data/trainers/parties.asm), [images partagées et dos](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/gfx/pics.asm) et [prologue](https://github.com/pret/pokered/blob/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7/gfx/player.asm).
- HGSS [classes et dos](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/include/constants/trainer_class.h), [dresseurs et classes réellement affectées](https://github.com/pret/pokeheartgold/blob/da82c9d3c31ead534cc587721d8ab383fc608006/files/poketool/trainer/trainers.json).
