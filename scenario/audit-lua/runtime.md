# Chargement, quêtes et sauvegarde

[Synthèse](README.md) · [Inventaire v7](api-v7.md) · [Mesures exécutables](verifier.py)

## Une fiche par carte ne nécessite pas un fichier Lua par carte

Le [chargeur](../../eidos/sdk/lua/runtime.c) suit les chemins, empreintes et références Lua dans le tableau fixe `Watch.files`. L'entrée compte parmi les fichiers. Le cache réutilise un module déjà chargé. `changed` relit les fichiers suivis tous les 12 ticks, sauf report du rechargement. Le code confirme ces mécanismes. Il ne documente pas le choix historique du nombre 32.

| Mesure dans le chargeur du SDK | Dernier essai réussi | Premier refus testé |
| --- | --- | --- |
| Fichiers Lua distincts, entrée comprise | 32 | 33, erreur `too many Lua modules` |
| Taille d'un fichier en octets | 65 536 | 65 537 |
| Abonnements simples d'un mod vide | 128 | 129 |
| Abonnements supplémentaires après chargement du Lua actuel de Kanto dans le mod de test | 110 | 111 |

Le test de `require("maps.route")` échoue même si le fichier existe. Le chargeur accepte un nom local de 1 à 120 caractères parmi lettres ASCII, chiffres, tiret et soulignement. Il résout le module à la racine du mod pendant l'initialisation. La limite de 4 Mio concerne l'état Lua, indépendamment du tableau de fichiers en C.

Le [tableau des abonnements](../../eidos/sdk/lua/bindings.h) est commun à `Mod.On`, `Mod.OnScript` et aux abonnements internes. Les deux entrées privées du [gestionnaire de quêtes](../../eidos/sdk/lua/bindings.c) y comptent aussi. Kanto et le gestionnaire en consomment déjà 18 dans cette configuration. Une référence créée par `Q.map` utilise une table Lua, sans réserver un abonnement natif par carte.

**Décision.** Utiliser les tables par zone de Q et des modules par domaine pour le prochain lot. Conserver les textes anglais dans un [catalogue](../../eidos/docs/mod-strings.md) avec des clés stables. Si le besoin est d'éditer un fichier par carte, traiter ensemble les chemins relatifs, la croissance dynamique du tableau, la détection des modifications et la validation par [check_lua_mod.py](../../eidos/tools/check_lua_mod.py), qui copie les modules de premier niveau. Tester un rechargement qui échoue puis réussit. Augmenter seulement le nombre de fichiers ne traite ni le coût de surveillance ni les budgets suivants.

## Mesure de charge

Le [test](verifier.py) instancie 223 références de cartes avec chacune un gestionnaire de pas et répartit 918 références de PNJ avec un dialogue vide. Il ajoute des définitions synthétiques avec un objectif de victoire par quête. Ces références ne créent aucun modèle 3D. Le test ne charge pas les dialogues de la campagne.

| Quêtes synthétiques | Chargement |
| ---: | --- |
| 0, 100, 223 | Accepté |
| 322 | Interrompu par `Lua script instruction limit` |

Le seuil entre les deux derniers essais dépend du code exécuté. Le [budget](../../eidos/sdk/lua/runtime.c) vaut 200 000 instructions par appel protégé concerné. Le gestionnaire de quêtes, la mise à jour des acteurs et le callback de trame reçoivent chacun leur budget. Un chargement réussi ne valide pas le coût de chaque pas, sauvegarde ou interaction.

**Conséquence.** Un simple dresseur n'a pas besoin d'une quête dans le journal. Préférer un état de victoire indexé par rencontre. Éviter un abonnement global par PNJ. Mesurer aussi `advance` et `interaction` de [quest.lua](../../eidos/sdk/lua/quest.lua), qui parcourent les définitions. Pour les objectifs d'inventaire automatiques, le gestionnaire interroge le sac sur le terrain disponible. Si les mesures le justifient, indexer les objectifs actifs par événement et par acteur.

## Journal et interface

Le [rendu actuel](../../eidos/sdk/lua/journal.lua) inclut les entrées archivées, leurs descriptions, objectifs et récompenses. Le [pont de publication](../../eidos/sdk/lua/bindings.c) refuse tout instantané supérieur à 65 536 octets. Le budget est distinct de la sauvegarde. Les titres des rubriques et les statuts du journal sont codés en français dans la bibliothèque embarquée. Un catalogue anglais du mod ne les remplace pas.

Le test appelle le vrai générateur de journal avec des entrées terminées, un titre de 25 caractères ASCII, une description de 120, un objectif de 50 et une récompense de 20. Il mesure le résultat avant publication.

| Entrées | Taille en octets | Compatible avec le plafond |
| ---: | ---: | --- |
| 100 | 31 357 | Oui |
| 223 | 69 118 | Non |
| 322 | 99 511 | Non |

Ces tailles décrivent une charge artificielle. Avant d'augmenter le plafond, mesurer le journal réel avec toutes les archives. Si les archives deviennent trop volumineuses, transmettre une page de titres puis le détail sélectionné. Prévoir un test d'ouverture après dépassement. Une erreur dans un abonnement retire ce gestionnaire de la liste des callbacks actifs.

## Réentrance et badges

**Résultat en jeu.** Un mod qui accorde un badge ne doit pas compter sur son propre abonnement `badge.get` pour valider la progression. Deux mods temporaires ont incrémenté chacun leur compteur dans `Mod.On("badge.get", ...)`. Dans la zone 391, le premier a appelé `BadgeSet(0)` depuis `Q.onReady`. Le second observait uniquement. Une seconde attribution a été envoyée par la CLI dans le contexte du premier mod.

| Action | Badge présent après l'action | Compteur du mod appelant | Compteur de l'observateur |
| --- | --- | ---: | ---: |
| `BadgeSet(0)` au premier terrain prêt | Oui, retour 0 | 0 | 1 |
| `BadgeSet(1)` par évaluation CLI | Oui, retour 0 | 0 | 2 |

Le [runtime](../../eidos/sdk/lua/runtime.c) marque les callbacks actifs avec `busy`. La [distribution des événements](../../eidos/sdk/lua/bindings.c) saute une instance occupée. Le [gestionnaire](../../eidos/sdk/lua/quest.lua) avance `obtainBadge` sur réception de l'événement. Ce dernier ne constitue donc pas une confirmation fiable pour les attributions synchrones du même mod.

**Action.** Relire `BadgeHas` après la mutation et au chargement, puis valider l'étape une seule fois. Préserver la distinction entre « posséder déjà » et « recevoir pendant la quête ». Tester une remise par script natif, une remise par Lua et une deuxième interaction. Étendre ce contrôle aux autres écritures synchrones avant de conclure qu'elles présentent le même problème.

## Cycle de vie et scripts natifs

- `Q.run` refuse une deuxième scène simultanée. Une transition de zone annule la scène. Les écritures déjà faites restent acquises. Enregistrer un point de reprise avant de rendre la main au moteur. Tester deux déclencheurs sur la même case et l'arrivée directement sur une case de déclenchement.
- `Q.map(zone):onEnter` accumule les fonctions. `Mod.Game.OnZoneEnter` limite le mod à une fonction par zone. `npc:onTalk` remplace le gestionnaire précédent. `Mod.OnFrame` remplace le callback de trame. Voir [objects.lua](../../eidos/sdk/lua/objects.lua), [quest.lua](../../eidos/sdk/lua/quest.lua) et [runtime.c](../../eidos/sdk/lua/runtime.c).
- `Mod.Game.RunScript(id)` demande un script de terrain déjà présent. La [file native](../../eidos/sdk/mod_v6.c) contient 32 places en attente. Le lancement exige dix trames consécutives de terrain disponible. La requête mémorise le script, le ticket et l'espace de noms, sans identifiant de zone. Suivre `script.done` par ticket et tester le changement de carte avant exécution. La fin de la tâche ne prouve pas l'effet métier.
- `Mod.OnScript` intercepte un opcode de terrain ou de combat connu. Le mod peut modifier les opérandes ou remplacer la commande. Vérifier le contexte avant interception et les effets sur les autres cartes. Cette interception ne crée pas un nouveau script de carte. Voir le [guide SDK](../../eidos/engine/lua_ui/README.md).
- Le moteur repousse le rechargement automatique durant une scène. Un rechargement manuel reste possible. `Mod.Session` ne recopie que les scalaires avec des clés texte. Les références d'acteurs et coroutines ne traversent pas ce changement.

## Persistance et reprise

Le [premier audit](../audit-eidos.md) reproduit la perte du choix initial lors de neuf allers-retours sur douze et le mélange de deux progressions après restauration d'un checkpoint. Les constats restent pertinents. Trois contrôles supplémentaires suivent de la lecture du code.

1. **Lecture en erreur.** [Q.state](../../eidos/sdk/lua/quest.lua) utilise `Mod.Storage.Load() or ""`. Le [contrat](../../eidos/sdk/lua/types/eidos.lua) distingue échec et chaîne vide de nouvelle partie. Un échec de lecture peut donc ressembler à un départ à zéro. Tester un fichier défectueux dans une copie de profil. Éviter la réécriture silencieuse avant récupération.
2. **Cohérence.** [state_in_step](../../eidos/sdk/mod_loader.c) existe côté C. Le champ commun de [save.load](../../eidos/sdk/mod_event_session.c) ne donne pas le résultat propre au mod. Exposer une lecture par mod si le diagnostic doit se faire dans Lua. Corriger indépendamment les [checkpoints](../../eidos/tools/eidosctl) pour capturer le profil complet.
3. **Schéma.** Le format Q1 stocke les scalaires déclarés. Le [format spécifique Kanto](../../mods/kanto/main.lua) remplace cette sérialisation. Ajouter les compteurs automatiques au schéma et au codeur, vérifier les identifiants stables et les anciennes sauvegardes. Une déclaration oubliée peut bloquer `Q.register`. Une valeur omise du codeur peut disparaître seulement au redémarrage.

La [couche native](../../eidos/sdk/mod_savedata.c) prépare les données pendant `save.begin` puis décide de l'écriture à `save.done`. Conserver les 64 Kio du mod pour les états persistants, sans dupliquer les textes ou les équipes statiques.

## Reproduire les mesures

Depuis la racine, sur la version auditée avec le SDK de bureau et le support Lua UI disponibles, exécuter les commandes suivantes.

```sh
cmake -S eidos -B eidos/build-sdk -DEIDOS_BOOT=OFF -DEIDOS_LUA_UI=ON
cmake --build eidos/build-sdk --target lua_ui_preview
python3 scenario/audit-lua/verifier.py
```

Le contrôle crée uniquement des mods temporaires. Il vérifie les limites observées et signale tout changement de contrat, y compris une augmentation volontaire des limites. Il ne lance pas le jeu. Le test des badges a été mené séparément sur une copie de la sauvegarde de démo avec le même exécutable de bureau que le premier audit. Il demande deux mods chargés dans la même session.
