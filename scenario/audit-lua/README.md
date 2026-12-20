# Couverture de l’API Lua pour Kanto

**Périmètre de l’audit.** Les résultats des extensions se rapportent à la révision moteur `100310677`. La fusion de la documentation seule ne les active pas. Les liens vers le code local montrent la branche consultée. Pour retrouver les versions testées, utiliser les [références de l’audit](#révision-moteur).

| Domaine | API ajoutée ou corrigée | Vérification sur le jeu de bureau en zone 391 |
| --- | --- | --- |
| Menus et clavier | `Q.choose`, `Q.textInput`, `Mod.Game.Choose`, `TakeChoice`, `TextInput` | Deuxième ligne sélectionnée, annulation par B, saisie de A |
| Équipe et PC | `Mod.Game.GivePokemon`, `Q.choosePokemon` | Six dons dans l’équipe puis un au PC, lecture de la boîte et du Pokédex, sélection dans l’équipe |
| Boutique | `Q.shop` | Achat d’un lot de deux objets, vérification du sac et du solde |
| Combat | `Mod.Game.StartWildBattle`, `Q.wildBattle` | Rencontre imposée, victoire et retour au terrain |
| Terrain | `map:onInteract`, `npc:sightDistance`, `Mod.Game.SetTileBlocked` | Interaction sur la case visée, vue à deux cases, obstacle qui bloque la vue et le déplacement, retrait |
| Progression | `obtainBadge` | Quête terminée après attribution du badge par le même mod |

**Deuxième passe.** Les tests du terrain (`lua_warp.py`) couvrent les transitions et collisions. Les tests des services (`lua_extensions.py`) couvrent aussi le renommage, l’échange local, le stockage PC, l’achat et la vente au tarif natif, la Pension, la caméra, la musique et l’entrée au Panthéon avec sauvegarde. Les [tests de la CLI](../../eidos/tests/dev_cli.py) restaurent deux progressions distinctes.

**Limites.** La collision ne modifie pas le décor. L’échange local n’anime pas la transaction et ne déclenche pas d’évolution. La Pension accepte un pensionnaire. La boutique native utilise son catalogue standard. Les règles de combat du Safari et les mini-jeux du casino restent spécifiques au scénario. Les essais de fin de partie s’arrêtent après la sauvegarde.

Audit du 20 décembre 2026 sur `aed4e24b8`. Voir le [parcours](../progression.md), les [interactions partagées](../interactions-partagees.md) et les [essais de sauvegarde du premier audit](../audit-eidos.md).

## Périmètre vérifié

- [Index des 223 cartes](cartes.md). Chaque carte source a une ligne et un lien vers sa fiche. Les trois analyses relèvent des besoins sur 223 cartes pour le terrain, 145 pour les combats et les Pokémon, 221 pour les services. Les catégories se recoupent.
- [Inventaire v7](api-v7.md). Les 49 entrées d’état et 83 services publics sont classés individuellement. Sur les 83 services, 10 ont un appel direct, 7 une adaptation, 11 une fonction voisine et 55 aucune liaison identifiée. Plusieurs concernent le réseau ou d’autres usages hors scénario.
- [Contrôle du SDK](verifier.py). Le chargeur expose 93 fonctions dans `Mod.Game` et accepte les 83 noms d’événements. Un abonnement valide ne garantit ni l’émission sur une carte importée, ni la possibilité de provoquer l’action.
- [Essais de chargement et de reprise](runtime.md). Les mesures synthétiques isolent les limites du SDK. Les extensions ont été testées avec une nouvelle compilation de bureau sur des copies de la sauvegarde de démo. Aucune partie complète n’a été exécutée.

## Décisions initiales par priorité

Cette grille et les trois rapports thématiques décrivent l’état avant extension. Le tableau en tête de page indique les changements vérifiés depuis.

| Priorité et besoin | Couche à traiter | Essai qui tranche |
| --- | --- | --- |
| P0 · [Progression et badges](runtime.md) | Mod et outils de test. Versionner le choix initial et les événements indépendants. Restaurer ensemble la sauvegarde et le stockage du mod. Relire le badge après attribution. | Attribuer une fois, redémarrer et vérifier l’étape et la récompense. Le mod appelant a manqué son propre événement dans l’essai à deux mods. |
| P0 · [Panneaux, cases et vue des dresseurs](terrain.md) | Compilateur Kenon en premier. Renseigner les événements, les identifiants et la portée. Si la 5G ne transmet pas la cible à Lua, exposer la case visée et le résultat de l’interaction. | Sur une carte importée, distinguer deux panneaux voisins, bloquer la vue derrière un obstacle et neutraliser le défi après victoire. |
| P0 · [Choix et saisie](services.md) | Vérifier les scripts natifs. À défaut, exposer les menus et la saisie du moteur avec résultat asynchrone, annulation et libération des contrôles. | Choisir parmi trois options, annuler, rouvrir, saisir un nom puis le retrouver après reprise. |
| P0 · [Combats de dresseurs](combats.md) | Mod et données. Les six tailles d’équipe ont des candidats 5G. Tester ces lignes avant de créer une API de composition. | Comparer équipes de 1, 2 et 6 membres, statistiques et gains. Contrôler victoire, défaite, revanche et retour au terrain. |
| P0 · [Rencontres fixes et dons](combats.md) | Identifier un script exploitable ou exposer le lancement avec espèce, niveau, résultat et destination. | Distinguer capture, fuite et défaite. Vérifier équipe pleine, boîte pleine, Pokédex et absence de doublon après reprise. |
| P1 · [Obstacles, collisions et transitions](terrain.md) | Cartes et moteur. Vérifier les mécanismes 5G, puis exposer les changements de terrain et les transitions imposées qui restent inaccessibles. | Modifier un obstacle, traverser, quitter et revenir. Vérifier la collision et la durée de l’effet. Tester une transition interrompue. |
| P1 · [Boutiques, PC, échanges et mise en scène](services.md) | Réutiliser les services natifs validés. Ajouter des appels ciblés quand le lancement ou le résultat manque. | Vérifier paiement, refus, annulation, retour des contrôles et reprise de la musique. |
| P1 · [Safari, Pension et fin de Ligue](combats.md) | Évaluer les règles spécifiques séparément. Prévoir une logique de mod ou un nouveau comportement moteur si la 5G ne fournit aucun équivalent. | Tester l’expiration, la récupération d’un Pokémon et la sauvegarde après la fin sur un profil jetable. |

P0 désigne les essais à réaliser avant de généraliser les scripts. P1 désigne les essais à terminer avant les zones concernées. Pour chaque essai via `RunScript`, relever l’identifiant, le contexte, le ticket, la fin du script et le résultat métier. Une commande acceptée peut se terminer sans l’effet attendu.

## Chargement des modules

Le [chargeur](runtime.md) accepte maintenant 512 fichiers par mod et les sous-dossiers. Les essais à 512 et 513 fichiers vérifient la limite. Le test charge aussi 223 cartes et 918 références de PNJ dans un même mod.

Le chargement passe avec 512 quêtes synthétiques. Le journal de 322 entrées mesure 99 511 octets sur 262 144 disponibles. La taille dépend du texte et du nombre d’objectifs.

## Révision moteur

Les [types LuaLS](../../eidos/sdk/lua/types) et le [guide des quêtes](../../eidos/docs/lua-quests.md) décrivent la branche ouverte. Pour consulter les sources de la révision auditée dans le dépôt local, utiliser ces commandes en lecture seule.

```sh
git show 100310677:eidos/docs/lua-quests.md
git show 100310677:eidos/docs/dev-cli.md
git show 100310677:eidos/tests/lua_extensions.py
git show 100310677:eidos/tests/lua_warp.py
git show 100310677:eidos/sdk/lua/test_wild.c
```

## Rejouer les essais

Les essais ci-dessous et les mesures de `verifier.py` supposent que le moteur et les tests de `100310677` sont présents.

Depuis la racine, utiliser une sauvegarde de démo en zone 391 avec équipe et première boîte vides, sans premier badge. Le test copie la sauvegarde dans un profil temporaire distinct pour chaque scénario. Les touches sont programmées pour le clavier anglais et la position initiale de cette démo.

```sh
GAME="$(python3 eidos/tools/play_build.py)"
python3 eidos/tests/lua_extensions.py --game "$GAME" --save "$SAVE" --data "$DATA"
python3 eidos/tests/lua_warp.py --game "$GAME" --save "$SAVE" --data "$DATA"
GAME="$GAME" python3 eidos/tests/dev_cli.py
```

Le premier test vérifie treize scénarios isolés. Le deuxième contrôle la grille, la collision, le changement de zone et la transition vers la zone 473. Le troisième vérifie les commandes et les checkpoints sur une copie de la démo locale. Le stockage plein est simulé dans le test du service de don (`test_wild.c`). Les [tests du registre](../../eidos/tests/quest_registry.lua) couvrent aussi le remboursement, une référence périmée et la sauvegarde de l’état initial du badge.
