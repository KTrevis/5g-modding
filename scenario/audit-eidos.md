# Audit d’Eidos pour les quêtes de Kanto

Les mesures après extension concernent la [révision moteur `100310677`](audit-lua/README.md#révision-moteur). La documentation peut être consultée indépendamment du déploiement de ces extensions.

**Mise à jour.** Les [tests de progression](../mods/kanto/tests/parcel.lua) et [de restauration](../eidos/tests/dev_cli.py) couvrent les corrections des deux premiers risques. Voir le [bilan actuel](audit-lua/README.md). Les constats ci-dessous décrivent la révision auditée.

Complément du 20 décembre — [couverture Lua par carte et par fonction](audit-lua/README.md). L’[essai des badges](audit-lua/runtime.md) montre que le mod appelant peut manquer son propre événement.

Audit du 20 décembre 2026 sur la révision `15d715ae2`. Le périmètre couvre le [parcours](progression.md), les [223 cartes](cartes/README.md), le mod Kanto, le SDK Lua, les services natifs utilisés et les outils de test.

**Décision recommandée — conserver le gestionnaire de quêtes actuel.** Corriger en premier la sauvegarde de Kanto et la restauration des tests. Le SDK prend déjà en charge les scènes courtes. Avant d'étendre le contenu à toutes les zones, valider le découpage des dialogues, les équipes de plusieurs membres et le contrôle des obstacles.

## 1. Risques reproduits

### Le choix du starter disparaît au rechargement

Le [format de Kanto](../mods/kanto/main.lua) stocke un seul champ pour le choix initial, le premier duel et le colis. Le [calcul de l'équipe adverse](../mods/kanto/starter.lua) utilise ce choix. Le premier duel fonctionne car le choix est encore en mémoire. Les [rencontres suivantes](rival.md) ont besoin de cette information après redémarrage.

J'ai chargé les deux fonctions réelles du mod et appliqué `decode(encode(état))` à chacun des trois choix, pour quatre étapes. Les neuf pertes concernent le choix du starter. La progression du duel et du colis reste lisible.

| Étape | Valeur enregistrée | Choix conservés |
| --- | --- | --- |
| Avant le duel | `1:1`, `1:2` ou `1:3` | 3 sur 3 |
| Duel terminé | `1:done` | 0 sur 3 |
| Colis en poche | `1:carrying` | 0 sur 3 |
| Colis livré | `1:delivered` | 0 sur 3 |

**À faire dans le mod.** Garder l'espace `kanto-lab`. Introduire une version qui stocke séparément le choix, les phases et les événements indépendants. Lire encore les anciens formats, dont `waiting`. Une ancienne sauvegarde qui ne contient plus le choix ne permet pas de le déduire avec certitude. Prévoir une valeur inconnue et une procédure de récupération explicite. Ne pas déduire le choix du premier membre de l'équipe.

**Critère de sortie.** Les douze cas conservent les trois informations. Après un redémarrage complet, vérifier aussi les anciennes sauvegardes, un starter déposé au PC, une nouvelle partie et deux profils distincts.

### Restauration des points de contrôle

Le [client eidosctl](../eidos/tools/eidosctl) copiait seulement la sauvegarde du jeu lors du premier audit. Le [stockage du mod](../eidos/docs/mod-state.md) utilise un fichier séparé. La [documentation de la CLI](../eidos/docs/dev-cli.md) décrit le nouveau format. L'expérience suivante a utilisé un profil jetable en zone 391.

| Opération | Argent | Choix dans le mod | Duel terminé |
| --- | ---: | --- | --- |
| Créer A | 3 000 | 3 | Non |
| Valider le duel dans l'état de test et créer B | 255 | 3 en mémoire, absent du format enregistré | Oui |
| Restaurer A puis relire l'état | 3 000 | Absent | Oui |

Le retour de l'argent à 3 000 confirme la restauration native. Le duel encore terminé prouve que le retour en arrière n'a pas rétabli l'état du mod. Ce défaut de test est indépendant du choix perdu par le format de Kanto.

**Correction.** Le client capture la sauvegarde et les fichiers de stockage SDK de toutes les extensions du profil jetable après les écritures. Il retire aussi un fichier absent du point de contrôle mais apparu depuis. Le [test en jeu](../eidos/tests/dev_cli.py) vérifie deux progressions et le retour à la première. Les variables temporaires du mod et ses fichiers privés restent hors du point de contrôle.

### Les longs dialogues peuvent être tronqués

Le [pont Lua](../eidos/sdk/lua/game.h) accepte un tampon de 513 octets, terminateur compris. La [file de messages](../eidos/sdk/mod_message.c) s'arrête à [128 unités](../eidos/sdk/mod_message.h). Le [service Lua](../eidos/sdk/lua/access.h) peut signaler une soumission réussie même si la fin du texte manque. Le journal de débogage affiche le texte avant la coupe.

J'ai compté les caractères des 2 441 blocs non vides du catalogue, hors menus complémentaires, après avoir remplacé les suites d'espaces et retours à la ligne par une espace. **108 dépassent 128 caractères**, dont 76 sans variable entre chevrons. Le maximum est de 378. Ces chiffres mesurent les sources avant substitution, pas les messages déjà affichés par le mod.

**À faire dans le mod.** Résoudre les noms et valeurs avant de mesurer le texte. Séparer les longs échanges en plusieurs messages aux limites de phrases. Conserver la question et ses choix ensemble. Laisser le moteur gérer les lignes. Tester 127, 128 et 129 caractères, les accents et les noms longs. Contrôler la fin affichée à l'écran.

## 2. Capacités et limites par domaine

« Disponible » désigne une API identifiée dans les sources. « En jeu » désigne une action observée sur la copie de test. Une fonction absente de l'interface Lua publique peut exister dans un script natif.

| Besoin | Capacité vérifiée | Reste à traiter |
| --- | --- | --- |
| Quêtes et dépendances | [Q.define et Q.register](../eidos/sdk/lua/quest.lua) vérifient les identifiants, les cycles et les objectifs. Départ par PNJ, entrée en zone ou pas. Journal disponible. | Les prérequis déclaratifs sont cumulatifs. Prévoir une condition Lua pour les alternatives. Garder les simples conversations hors du journal. |
| Sauvegarde | [Q.state](../eidos/docs/lua-quests.md) accepte un schéma de champs scalaires ou un format personnalisé. Un état par mod, 64 Kio. | Les nouveaux compteurs automatiques doivent être déclarés si Kanto garde son schéma explicite. Le codeur doit aussi les écrire. Tester les erreurs de lecture et les migrations. |
| PNJ et scènes | [Acteurs](../eidos/engine/lua_ui/README.md) natifs ou temporaires, visibilité, interaction, orientation, marche, course et attente. Retour au laboratoire observé en jeu. | Réappliquer la visibilité à chaque visite. Un acteur retiré peut être recréé. Limites partagées de 32 contrôles, dont 16 avatars. Vérifier la réapparition dans une même zone. |
| Déplacements | [walkTo](../eidos/sdk/lua/types/quest.lua) suit Z puis X. Les séquences d'acteurs signalent un blocage. | Aucun calcul de chemin dans ce raccourci. Contrôler les retours de marche, les collisions et les deux approches d'une scène. Un changement de zone annule la scène. |
| Panneaux et objets cachés | [npc.talk](../eidos/sdk/mod_event_field.c) dépend d'une cible native. Les pas et les positions sont lisibles. | Tester une interaction A face à une case vide. Choisir entre événement natif, objet interactif invisible et extension ciblée. Un simple pas ne remplace pas l'appui sur A. |
| Texte et choix | `Q.say`, `Q.ask`, choix du starter et [catalogue de chaînes](../eidos/docs/mod-strings.md). | Garder les textes du joueur en anglais. Le mod actuel contient encore du français. Vérifier la saisie des noms, les sélections multiples et la substitution des variables. Aucun menu générique à plusieurs réponses dans Q. |
| Objets et récompenses | Sac, retrait, argent, soins et Pokédex accessibles. Retrait et livraison du colis observés en jeu. | Une livraison et une récompense déclarative par quête, objet ou Pokédex. Programmer séparément les dons multiples. Tester le sac plein et les reprises. Préserver les objets existants et utiliser un nouvel ID pour toute adaptation. |
| Pokémon et PC | [Équipe et boîtes](../eidos/sdk/lua/types/objects.lua), ajout, dépôt et retrait. Les transferts peuvent être différés. | `AddPartyMember` ne met pas à jour le Pokédex. Vérifier le don quand l'équipe est pleine, le stockage, l'enregistrement de l'espèce et l'absence de doublon. |
| Dresseurs et rival | [Duel natif](../eidos/sdk/mod_state.c) sur une ligne de combat simple valide de 1 à 6 membres. [battle.trainer_mon](../eidos/sdk/lua/types/game.lua) modifie chaque membre existant. Défaite puis retour au terrain observés. | Un refus peut [réduire l’effectif](audit-lua/combats.md) sous conditions. Le crochet ne permet aucun ajout. Sélectionner une ligne compatible avec chaque taille ou ajouter une API si nécessaire. Sur 356 équipes documentées, 293 ont plusieurs membres. Tester les gains, la revanche et la défaite ordinaire. Le duel scénarisé évite le retour automatique au Centre. |
| Badges | [BadgeSet](../eidos/sdk/mod_v6.c), BadgeHas, BadgeCount et événement badge.get. En jeu, les indices 0 et 7 ont donné deux badges. L'indice 8 a été rejeté. | Les bits appartiennent au jeu 5G. Vérifier l'ordre régional, l'affichage, les effets de bord, les doublons et la remise différée de la CT. |
| Rencontres | [encounter.wild et encounter.static](../eidos/sdk/lua/types/game.lua) permettent de modifier une rencontre déjà déclenchée. | Aucun équivalent direct de StartTrainerDuel pour démarrer à volonté une rencontre sauvage fixe identifié dans le SDK Lua. Tester un script natif puis la persistance après capture, fuite, K.O. et défaite. |
| Capacités de terrain | [field.move](../eidos/docs/mod-backlog.md) contrôle des emplacements d'action. Les badges et capacités peuvent être lus séparément. | Cet événement ne couvre pas l'utilisation depuis le menu d'équipe. Vérifier Coupe, Surf, Force, Vol et Flash depuis chaque entrée. Pour Coupe, vérifier la collision réelle après retrait de l'obstacle. |
| Portes et énigmes | `map.warp` permet de changer une destination. [tp](../eidos/sdk/lua/types/objects.lua) rejoint le départ de zone. Les scripts natifs peuvent être appelés par identifiant. | Les types Lua ne déclarent aucune fonction générique pour modifier une collision ou une tuile. Tester porte fermée, ouverture, retour et chargement. Pour les rochers, distinguer la réinitialisation de salle de la progression durable. |
| Commerces et services | Sac, argent et événement shop.buy. [Services à couvrir](interactions-partagees.md) documentés. | Vérifier les stocks par vendeur, le passage vendeur de quête → boutique, la Pension et les échanges. Le Safari demande aussi un compteur de pas, un stock de Balls, un mode de combat et une sortie contrôlée. |
| Son et séquences de fin | ShowReward accepte un jingle de 1300 à 1330 ou le silence. game.cleared signale le démarrage de la fin native. | Vérifier séparément musique de zone, caméra, fondu et lancement du Panthéon. Un événement de notification n'établit pas que Lua peut lancer la séquence. |

## 3. Capacité de chargement et couverture des cartes

Le [chargeur Lua](../eidos/sdk/lua/runtime.c) acceptait 32 fichiers chargés par mod lors de cet audit. Le [nouveau plafond](audit-lua/runtime.md) est de 512 fichiers, entrée comprise, de 65 536 octets chacun au maximum. Il limite l'état Lua à 4 Mio et installe un contrôle à 200 000 instructions. Les modules se chargent localement pendant l'initialisation. Kanto charge actuellement sept fichiers totalisant 13 149 octets.

- **Organisation recommandée.** Garder les fiches Markdown par carte. Grouper la logique Lua par région ou fonction et charger les répliques par clé avec `Mod.GetString`. Un module par carte dépasserait la limite de 32. Mesurer la mémoire et le temps de chargement sur un lot représentatif avant d'augmenter les limites.
- **Journal.** Le [journal](../eidos/docs/lua-quests.md) a son propre plafond de 64 Kio par mod et par instantané. Vérifier la taille avec les quêtes terminées visibles. La limite est indépendante de la sauvegarde.
- **Cartes.** Le [registre 5G](../maps/zones.json) contient 201 zones distinctes. Les 223 cartes 1G et ces zones ne se correspondent pas une à une. L'Océane se répartit par exemple sur plusieurs cabines. Aucun pourcentage de complétude ne se déduit de ces deux nombres.
- **Accès manquants.** Les Routes 19 à 23, les îles Écume, Cramois’Île, la Route Victoire, la Ligue et la Caverne Azurée ne figurent pas sous ces noms dans le registre. Le [guide des cartes](../maps/README.md) confirme que la sortie ouest de Jadielle s'arrête à la lisière et que les portes à carte magnétique de la Sylphe restent ouvertes. Traiter ces manques dans les plans et les événements de carte.

## 4. Vérifications et limites

| Contrôle | Résultat |
| --- | --- |
| SDK compilé dans ce worktree | 9 tests CTest `^lua_` sur 9 réussis, dont le registre et Kanto. Les deux tests Lua directs passent aussi. |
| Validation des interfaces | `python3 tools/apigen.py --check` et `uv run --script tools/check_lua_mod.py ../mods/kanto` réussis depuis Eidos après construction de la prévisualisation du SDK. |
| Construction complète | `python3 eidos/tools/play_build.py` échoue dans [aletheiagen.py](../eidos/tools/aletheiagen.py) avec `no region named 'twl'`. Le premier exécutable local essayé ne fournissait pas Mod.Quest. Les essais suivants ont utilisé un exécutable déjà compilé dans le worktree à la révision `adf6c7d3b`. Son arbre source Eidos est identique à la révision auditée. Le binaire n'a pas été reconstruit ici. |
| [Test de la CLI](../eidos/tests/dev_cli.py) | Le script prépare trois mods et en attend deux. Après correction du nombre seul, l'attente de patrol-1 expire car le premier mod actif est Kanto. Avec trois mods attendus et sélection explicite de patrol, le test complet passe, y compris chargement à chaud et déplacements vers 473 et 455. |
| [Test de quête en jeu](../eidos/tests/lua_quest.py) | Le script initialise momIntroCompleted au lieu de metChen. Le professeur est absent. En initialisant metChen et en conservant l'unique membre de l'équipe, le duel passe. Le test attend ensuite le colis au point d'arrivée (7, 18), hors des cases (9, 16) et (9, 17). Après une marche jusqu'à (8, 16) puis un pas à droite hors scène, les trois marqueurs duel, retrait et livraison sont obtenus. |
| Portée des essais | Les adaptations de test sont restées en mémoire. Les profils et mods de test étaient des copies jetables. Une défaite a été observée en jeu. La victoire, les 223 cartes et les branches tardives n'ont pas fait l'objet d'un parcours complet en jeu. |

## 5. Ordre de travail proposé

1. **Fiabiliser les tests.** Corriger les deux scénarios d'intégration, valider le démarrage depuis un nouveau worktree et isoler les profils. Exiger que la restauration A → B → A restitue simultanément le mod, les badges, l'argent et le sac.
2. **Versionner la progression.** Couvrir les douze cas de sauvegarde et les anciennes valeurs. Ajouter un don unique et un dresseur indépendant, puis vérifier leur état après sortie et redémarrage.
3. **Valider une zone représentative.** Tester sur les cartes déjà présentes une interaction de décor, une conversation longue, un duel à plusieurs membres, une défaite, un badge et une récompense différée. Mesurer les budgets Lua et journal.
4. **Décider des extensions natives après essais ciblés.** Priorité aux obstacles et aux capacités de terrain, puis aux rencontres fixes et aux services particuliers. Vérifier d'abord les scripts natifs existants. Planifier les zones manquantes en parallèle.
