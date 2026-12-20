# Combats, Pokémon et progression

**Décision.** Tester d'abord les duels sur les lignes 5G existantes. Les six tailles d'équipe requises ont des candidats. Les points les moins couverts sont le déclenchement des rencontres fixes, le don d'un Pokémon avec enregistrement au Pokédex, les échanges, le Safari et la séquence de fin. Ne pas confondre l'événement qui annonce une action avec la commande qui la lance.

## Périmètre et méthode

- Les 223 noms de `data/maps/objects` de pokered à la [révision du parcours](../progression.md) ont une [fiche locale](../cartes/README.md). L'inventaire relève 145 cartes avec au moins un besoin de ce domaine. Les catégories se recoupent, sans présumer que toutes les interactions sont obligatoires ou accessibles.
- Pour chaque fiche, relever les équipes `OPP_*` et les services du script correspondant, y compris `CeruleanCity_2.asm`. Compléter par les scènes spéciales et les appels partagés, dont les prix du casino, le PC de Léo, les assistants et la Ligue.
- Pour les rencontres aléatoires, aligner les 248 positions des tables 1G `data/maps/map_header_pointers.asm` et `data/wild/grass_water.asm`. Ignorer les taux nuls. Compter séparément les lieux de `data/wild/super_rod.asm`. Cette dernière table ne décrit pas toutes les cases où les autres cannes fonctionnent.
- Les preuves côté Lua reposent sur les [types](../../eidos/sdk/lua/types/game.lua), les [événements et champs réellement liés](../../eidos/sdk/lua/generated.inc), les [services](../../eidos/sdk/lua/services.inc), les [objets Lua](../../eidos/sdk/lua/objects.lua) et les appels C. Les fonctions natives citées sont des pistes à tester. Leur présence dans Aletheia ne prouve ni leur disponibilité dans chaque compilation ni leur appel direct depuis Lua.
- Les comptages et le contrôle des sources sont statiques. Les essais en jeu antérieurs sont décrits dans [l'audit initial](../audit-eidos.md). Les tests proposés ci-dessous restent à exécuter sauf mention explicite.

## 1. Dresseurs et défaite

**74 cartes, 356 compositions, dont 293 à plusieurs membres.** Les variantes du [rival](../rival.md) comptent séparément. Les deux combats de la Route 22 partagent une carte.

| Taille | Compositions dans les fiches | Lignes 5G candidates dans l'extraction locale |
| --- | ---: | ---: |
| 1 | 63 | 224 |
| 2 | 138 | 181 |
| 3 | 85 | 102 |
| 4 | 41 | 40 |
| 5 | 22 | 5 |
| 6 | 7 | 22 |

L'archive locale `a/0/9/2` contient 616 entrées. Le filtre de [bw_lua_trainer_duel](../../eidos/sdk/mod_state.c) en retient 574 en lisant les métadonnées. Il exige un ID positif, une ligne de 20 octets, un troisième octet nul et un quatrième entre 1 et 6. Le tableau compte des candidats réutilisables. Il ne valide ni les gains ni les données de l'équipe associée.

| Besoin | Preuve et portée | Décision et test |
| --- | --- | --- |
| Repérage et défi | [build_trainer_spotted](../../eidos/sdk/mod_event_field.c) fournit la distance et les ID, avec refus possible. `encounter.trainer` décrit le format en lecture seule. | Tester une cible native et un acteur créé en Lua séparément. Vérifier la détection sur les axes, l'obstacle, le refus après victoire et la revanche après défaite. |
| Équipe adverse | [fire_trainer_mons](../../eidos/sdk/mod_event_battle.c) parcourt la première équipe adverse. `battle.trainer_mon` modifie espèce, forme, niveau, objet, talent et quatre capacités. L'index de membre commence à **0**. Un refus peut retirer le membre si `POKEPARTY_RemoveMember` est disponible et qu'il reste au moins un autre membre. Le suivant reprend l'index. | Aucun ajout de membre via ce crochet. Choisir d'abord une ligne de la bonne taille. Tester 1, 2 et 6 membres, puis une réduction de 6 à 2. Contrôler les PV, les statistiques, les PP et les objets hérités. Vérifier séparément le gain et l'IA. |
| Identité d'un combat | [npc:battle et Q.register](../../eidos/sdk/lua/quest.lua) rapprochent le résultat de `trainer_id[1]`. `battleTrainer` accepte les deux issues, `defeatTrainer` attend `OUTCOME_WIN`. | Deux objectifs actifs qui partagent un ID de modèle risquent d'avancer sur le même duel. Tester deux PNJ distincts avec le même ID. Conserver une identité de scène et une victoire persistante par PNJ. |
| Défaite | [run_duel](../../eidos/sdk/mod_state.c) utilise l'option 1 qui évite le retour automatique au Centre. [state_whiteout](../../eidos/sdk/mod_state.c) expose `Whiteout()` en différé. `HealParty()` intervient sur le terrain libre. | Le [premier duel](../../mods/kanto/blue.lua) soigne après les deux issues. Tester le cas ordinaire où la défaite doit interrompre la scène, prélever l'argent une seule fois et ramener au dernier Centre. Vérifier aussi la destination en zone personnalisée. |
| Résultat et récompense | [build_battle_end](../../eidos/sdk/mod_event_battle.c) fournit issue, adversaires, tours et type sauvage. `BattleTrainer(n)` et `BattleWild()` interrogent un combat en cours. | Ne pas marquer une récompense au lancement. Vérifier le retour au terrain, la défaite, la victoire avec sac plein et la récupération ultérieure sans nouveau combat. |

**Priorité immédiate.** Résoudre la [perte du starter](../rival.md#risque-de-sauvegarde-5g) avant d'évaluer les huit duels. Une extension native de création d'équipe devient pertinente si les essais montrent que les paramètres hérités ou les identifiants empêchent de distinguer les adversaires.

## 2. Rencontres et Safari

| Besoin | Couverture observée | Vérification ou extension |
| --- | --- | --- |
| Rencontres aléatoires | 55 cartes avec table terrestre active, 3 avec table aquatique active et 33 avec groupe Super Rod. [encounter.slot et encounter.wild](../../eidos/sdk/lua/generated.inc) agissent sur les tirages existants. Un seul plan déclare explicitement `grass_encounters` dans le dossier des plans, la [Route 1](../../maps/plans/route-1.json). | Distinguer une table absente d'un tirage à modifier. Vérifier saison, type de sol, eau, pêche et interruption des rencontres pendant une scène. L'absence de propriété JSON ne prouve pas l'absence de données natives héritées. |
| Rencontres fixes | 7 cartes concernées, dont [la Centrale](../cartes/PowerPlant.md), les Routes 12 et 16, les trois autres lieux légendaires et le [spectre](../cartes/PokemonTower6F.md). [apply_encounter_static](../../eidos/sdk/mod_event_field.c) écrit espèce et niveau sur un Pokémon déjà préparé **sans reconstruire ses données ni recalculer ses statistiques**. | Aucun lanceur sauvage générique trouvé dans Lua. Essayer un script 5G identifié. Sinon évaluer [FIELD_ENCOUNT_SetupWildBattle](../../aletheia/src/game/ov021/field_encount.c) et [EVENT_BATTLE_CreateScriptedBattle](../../aletheia/src/game/ov010/event_battle.c). Vérifier que les statistiques et les capacités correspondent au niveau demandé. |
| Captures et cas spéciaux | [catch.attempt](../../eidos/sdk/mod_event_battle.c) peut refuser la Ball ou changer le taux. `catch.result` et `battle.end` décrivent le résultat. La [Tour](../lavanville.md) et la [démonstration de Jadielle](../cartes/ViridianCity.md) ont des règles supplémentaires. | Tester capture, fuite, K.O., défaite, équipe pleine et cases de PC saturées. Vérifier les deux Ronflex indépendamment. Refuser une Ball ne gère ni l'apparence du spectre, ni les restrictions d'actions, ni une démonstration automatique. |
| Safari | [Portique](../cartes/SafariZoneGate.md) et quatre zones actives. Argent et pas sont observables. Pas de service Safari dédié repéré dans le SDK Lua. | Tester le paiement, les pas forcés et la persistance du compteur hors des refuges. Prototyper le mode sans équipe active et les commandes spécifiques avant d'affirmer que le combat natif le permet. Vérifier dernière Ball, dernier pas, sortie volontaire et retour après sauvegarde. |

## 3. Pokémon, dons et services

| Besoin | Lua et limites | Appui natif et critères |
| --- | --- | --- |
| Équipe, soins et PC | [GetPartyMember, GetBoxMember et GetBattler](../../eidos/sdk/lua/objects.lua) utilisent des indices Lua à partir de 1. Les transferts et libérations sont différés. Les 16 cartes avec soins comprennent 12 guichets de Centre et quatre soins scénarisés. | [État des Pokémon](../../eidos/sdk/mod_state.h) et [commandes de test](../../eidos/tools/commands/party.lua). Relire les emplacements après transfert. Tester le dernier membre valide, le PC plein, les références invalidées et la différence entre PV restaurés et soin complet. |
| Starter, dons, ventes, prix et fossiles | `OpenStarterCase`, `starter.choices`, `TakeStarterChoice` puis `AddPartyMember`. [bw_lua_party_add](../../eidos/sdk/mod_state.c) échoue en combat ou à six membres. Il ne dépose rien au PC et n'appelle pas l'enregistrement au Pokédex. | Tester le [Dojo](../cartes/FightingDojo.md), [le fossile](../cartes/CinnabarLabFossilRoom.md), l'achat et les prix. Vérifier l'espèce obtenue, le propriétaire, le surnom, la validation de la récompense et la conservation du paiement en cas d'échec. Si nécessaire, exposer un don natif qui retourne sa destination et la cause d'échec. |
| Choix dans l'équipe et surnom | `mon.nickname` permet d'agir à l'ouverture du dialogue. Le Pokémon expose `otId`. [GetPlayer](../../eidos/sdk/lua/types/objects.lua) ne déclare pas l’ID du joueur pour comparer les propriétaires. Aucun appel Lua direct identifié pour ouvrir le sélecteur d’équipe ou le renommage. | [SCRCMD_POKEMON_FLD_SelectPartyMon](../../aletheia/src/game/ov021/scrcmd_pokemon_fld.c) et [SCRCMD_NicknameEventMain](../../aletheia/src/game/ov021/scrcmd_sub_proc_events.c). Tester annulation, Pokémon échangé et validation du nom chez le [spécialiste](../cartes/NameRatersHouse.md). |
| Échanges PNJ | [9 offres sur 8 cartes](../interactions-partagees.md#échanges-avec-les-pnj). `trade.ingame` est refusable, antérieur à la transaction. [build_trade_ingame](../../eidos/sdk/mod_event_mon.c) écrit systématiquement **0** dans `received_species`. | [SCRCMD_POKEMON_FLD_CheckTradeMon et StartTradeEvent](../../aletheia/src/game/ov021/scrcmd_pokemon_fld.c). Vérifier l'ID, le membre donné et le résultat effectif via `mon.receive` et relecture. Couvrir refus, mauvaise espèce, équipe pleine et deux offres indépendantes. Éviter la séquence destructive libération puis ajout. |
| Pension | [Daycare](../cartes/Daycare.md) demande un dépôt, la progression, un prix et une restitution. Les événements d'expérience et d'apprentissage ne déclenchent pas ces opérations. | [SCRCMD_PROC_CallDaycarePartyMenu, DepositDaycareMon, WithdrawDaycareMon et GetDaycareSlotPrice](../../aletheia/src/game/ov010/scrcmd_proc.c). Tester l'unique pensionnaire, le dernier membre, le prix insuffisant et la restitution après sauvegarde. Vérifier les écarts avec la Pension 5G et la production d'œufs. |
| Services Link | Les événements `trade.link` et `battle.link` existent. Ils ne suffisent pas à établir une connexion. | Vérifier le [transport natif](../../eidos/docs/link-play.md), les prérequis, l'annulation et le délai d'attente. Tester séparément les deux services optionnels. |

## 4. Pokédex, badges et fin

- **Pokédex.** [bw_lua_give_pokedex](../../eidos/sdk/mod_state.c) déverrouille le menu et inscrit les membres actuels. `SetPokedexRegions` sélectionne le catalogue. `DexCaught(id)` renvoie 1, 0 ou −1 en cas d'indisponibilité. Comparer explicitement à 1, car Lua considère aussi 0 comme vrai. Compter les espèces obtenues de Kanto pour les [trois assistants](../interactions-partagees.md#assistants-du-professeur) et le [diplôme](../apres-ligue.md). Tester les seuils 10, 30, 50 et 150, avant et après chargement. Les objectifs de quête sur captures comptent les événements reçus pendant leur activation.
- **Espèces vues et fiches individuelles.** `dex.register` observe les changements. [ZUKAN_SAVE_IsSeen et ZUKAN_SAVE_RegisterCaught](../../aletheia/src/game/arm9/zukan_save.c) existent en natif. Aucun équivalent public Lua direct identifié pour consulter les vues historiques, inscrire un don individuel ou ouvrir une fiche à la demande. Tester les [panneaux de Parmanie](../cartes/FuchsiaCity.md), le PC de Léo et les Pokémon remis après le déblocage du Pokédex.
- **Badges.** [bw_mod_v6_badge_set](../../eidos/sdk/mod_v6.c) accepte 0 à 7. Lire `BadgeHas` après écriture. L'[essai de réentrance](runtime.md) montre que le mod appelant peut manquer son propre événement `badge.get`. [Q.register](../../eidos/sdk/lua/quest.lua) s'appuie sur cet événement pour `obtainBadge`. Tester la victoire, la CT différée, l'absence de doublon et les [contrôles](../route-victoire.md) après redémarrage.
- **Ligue.** Les cinq combats, la défaite à chaque salle et la remise à zéro doivent être testés comme une série. [build_game_cleared](../../eidos/sdk/mod_event_session.c) annonce le début de la fin native. Il ne prouve ni la sauvegarde réussie ni le lancement des crédits. [EVENT_GAMECLEAR_Create](../../aletheia/src/game/ov010/event_gameclear.c) et `EVENT_GAMECLEAR_InitHallOfFameParam` existent en C. Vérifier le script de fin, ses conséquences 5G, le retour à Bourg Palette, l'accès à la caverne et une seconde victoire.
- **Réutilisation native.** [RunScript](../../eidos/sdk/lua/services.inc) accepte un identifiant de script et fournit un ticket. [script_frame](../../eidos/sdk/mod_v6.c) attend un terrain libre. Corréler `script.done` au ticket et relire le résultat métier. Cette voie exige un script 5G compatible vérifié, pas seulement la présence d'une fonction C.

## Ordre de validation

1. **Avant de multiplier les combats** — sauvegarde du choix, identité des dresseurs, défaite ordinaire, badge et relecture du Pokédex.
2. **Avant les premières scènes spécialisées** — don équipe pleine, sélection et échange, rencontre fixe, refus de capture et issue des spectres.
3. **Avant les zones tardives** — Safari, Pension et fin de Ligue. Tester la séquence de fin sur un profil jetable afin de contrôler les effets de bord. Traiter le Link séparément.
