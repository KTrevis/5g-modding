# Couverture de l’API Lua pour Kanto

**La couverture complète du scénario reste à démontrer.** Le SDK suffit pour les dialogues simples, le oui/non, les déplacements ordinaires, les objets et une partie des combats. Il manque des commandes Lua directes pour plusieurs interactions. Avant d’ajouter une commande, vérifier si le compilateur peut produire l’événement attendu ou si un script 5G accessible fournit déjà l’action et son résultat.

Audit du 20 décembre 2026 sur `aed4e24b8`. Voir le [parcours](../progression.md), les [interactions partagées](../interactions-partagees.md) et les [essais de sauvegarde du premier audit](../audit-eidos.md).

## Périmètre vérifié

- [Index des 223 cartes](cartes.md). Chaque carte source a une ligne et un lien vers sa fiche. Les trois analyses relèvent des besoins sur 223 cartes pour le terrain, 145 pour les combats et les Pokémon, 221 pour les services. Les catégories se recoupent.
- [Inventaire v7](api-v7.md). Les 49 entrées d’état et 83 services publics sont classés individuellement. Sur les 83 services, 10 ont un appel direct, 5 une adaptation, 11 une fonction voisine et 57 aucune liaison identifiée. Plusieurs concernent le réseau ou d’autres usages hors scénario.
- [Contrôle du SDK](verifier.py). Le chargeur expose 71 fonctions dans `Mod.Game` et accepte les 83 noms d’événements. Un abonnement valide ne garantit ni l’émission sur une carte importée, ni la possibilité de provoquer l’action.
- [Essais de chargement et de reprise](runtime.md). Les mesures synthétiques isolent les limites du SDK. Les essais en jeu ont utilisé un exécutable de bureau existant sur des données de test. Aucune partie complète n’a été exécutée.

## Décisions par priorité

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

## Faut-il relever la limite de 32 fichiers ?

**Oui, elle est modifiable dans Eidos.** Le tableau de surveillance est fixe. Le motif historique du choix de 32 reste inconnu. Pour le prochain lot, regrouper les scripts par domaine et conserver les dialogues anglais dans le catalogue. Le test charge 223 cartes et 918 références de PNJ dans un même mod.

Deux autres limites ont été reproduites indépendamment. Avec ces références, 223 quêtes minimales passent et 322 dépassent le budget d’instructions. Un journal synthétique de 223 entrées atteint 69 118 octets pour 65 536 disponibles. Ces nombres dépendent du contenu. Réserver le journal aux quêtes utiles au joueur et conserver les victoires ordinaires dans l’état du mod. Voir les [mesures et commandes de reproduction](runtime.md).
