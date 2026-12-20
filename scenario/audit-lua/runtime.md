# Chargement, quêtes et sauvegarde

Les mesures après extension concernent la [révision moteur `100310677`](README.md#révision-moteur). La documentation peut être consultée indépendamment du déploiement de ces extensions.

[Synthèse](README.md) · [Inventaire v7](api-v7.md) · [Mesures exécutables](verifier.py)

## Une fiche par carte ne nécessite pas un fichier Lua par carte

Le [chargeur](../../eidos/sdk/lua/runtime.c) conserve les chemins, empreintes et références Lua dans un tableau qui grandit à la demande. Le plafond passe de 32 à 512 fichiers, entrée comprise. Le cache réutilise un module déjà chargé. Tous les 12 ticks, le chargeur relit jusqu’à 32 fichiers en rotation. Un tour complet prend au plus 192 ticks à pleine capacité hors report du rechargement.

| Mesure dans le chargeur du SDK | Dernier essai réussi | Premier refus testé |
| --- | --- | --- |
| Fichiers Lua distincts, entrée comprise | 512 | 513, erreur `too many Lua modules` |
| Taille d’un fichier en octets | 65 536 | 65 537 |
| Abonnements simples d’un mod vide | 128 | 129 |
| Abonnements supplémentaires après chargement du Lua actuel de Kanto dans le mod de test | 109 | 110 |

`require("maps.route")` charge `maps/route.lua` pendant l’initialisation. Le nom complet accepte jusqu’à 120 caractères ASCII. Chaque segment contient des lettres, chiffres, tirets ou soulignements. Les segments vides, chemins bruts et liens symboliques sont refusés. Le [validateur](../../eidos/tools/check_lua_mod.py) conserve l’arborescence. Le [test du chargeur](../../eidos/sdk/lua/test_runtime.c) vérifie la croissance pendant un appel imbriqué, le cache et le rechargement après une dépendance cyclique.

Le [tableau des abonnements](../../eidos/sdk/lua/bindings.h) est commun à `Mod.On`, `Mod.OnScript` et aux abonnements internes. Kanto et le gestionnaire en consomment 19 dans cette configuration, dont un pour la saisie de texte. Une référence créée par `Q.map` utilise une table Lua, sans réserver un abonnement natif par carte. La limite mémoire reste à 4 Mio par état Lua.

## Mesure de charge

Le [test](verifier.py) instancie 223 références de cartes avec chacune un gestionnaire de pas et répartit 918 références de PNJ avec un dialogue vide. Il ajoute des définitions synthétiques avec un objectif de victoire par quête. Ces références ne créent aucun modèle 3D. Le test ne charge pas les dialogues de la campagne.

| Quêtes synthétiques | Chargement |
| ---: | --- |
| 0, 100, 223 | Accepté |
| 322, 512 | Accepté |

Le [budget](../../eidos/sdk/lua/runtime.c) passe à 1 000 000 d’instructions pour l’initialisation et les événements de nouvelle partie, chargement, début de sauvegarde et ouverture du menu. Les gestionnaires ordinaires gardent 200 000 instructions. Une boucle infinie au chargement reste interrompue.

**Conséquence.** Un simple dresseur n'a pas besoin d'une quête dans le journal. Préférer un état de victoire indexé par rencontre. Éviter un abonnement global par PNJ. Mesurer aussi `advance` et `interaction` de [quest.lua](../../eidos/sdk/lua/quest.lua), qui parcourent les définitions. Pour les objectifs d'inventaire automatiques, le gestionnaire interroge le sac sur le terrain disponible. Si les mesures le justifient, indexer les objectifs actifs par événement et par acteur.

## Journal et interface

Le [rendu actuel](../../eidos/sdk/lua/journal.lua) inclut les entrées archivées, leurs descriptions, objectifs et récompenses. Le [pont de publication](../../eidos/sdk/lua/bindings.c) refuse tout instantané supérieur à 262 144 octets. Le budget est distinct de la sauvegarde. Les titres des rubriques et les statuts du journal sont codés en français dans la bibliothèque embarquée. Un catalogue anglais du mod ne les remplace pas.

Le test appelle le vrai générateur de journal avec des entrées terminées, un titre de 25 caractères ASCII, une description de 120, un objectif de 50 et une récompense de 20. Il mesure le résultat avant publication.

| Entrées | Taille en octets | Compatible avec le plafond |
| ---: | ---: | --- |
| 100 | 31 357 | Oui |
| 223 | 69 118 | Oui |
| 322 | 99 511 | Oui |

Ces tailles décrivent une charge artificielle. Mesurer le journal réel avec toutes les archives. Si les archives deviennent trop volumineuses, transmettre une page de titres puis le détail sélectionné. Prévoir un test d'ouverture après dépassement. Une erreur dans un abonnement retire ce gestionnaire de la liste des callbacks actifs.

## Réentrance et badges

**Résultat en jeu.** Un mod qui accorde un badge ne doit pas compter sur son propre abonnement `badge.get` pour valider la progression. Deux mods temporaires ont incrémenté chacun leur compteur dans `Mod.On("badge.get", ...)`. Dans la zone 391, le premier a appelé `BadgeSet(0)` depuis `Q.onReady`. Le second observait uniquement. Une seconde attribution a été envoyée par la CLI dans le contexte du premier mod.

| Action | Badge présent après l'action | Compteur du mod appelant | Compteur de l'observateur |
| --- | --- | ---: | ---: |
| `BadgeSet(0)` au premier terrain prêt | Oui, retour 0 | 0 | 1 |
| `BadgeSet(1)` par évaluation CLI | Oui, retour 0 | 0 | 2 |

Le [runtime](../../eidos/sdk/lua/runtime.c) marque les callbacks actifs avec `busy`. La [distribution des événements](../../eidos/sdk/lua/bindings.c) saute une instance occupée. Le [gestionnaire](../../eidos/sdk/lua/quest.lua) avance `obtainBadge` sur réception de l'événement. Ce dernier ne constitue donc pas une confirmation fiable pour les attributions synchrones du même mod.

**Correction du gestionnaire.** Pour `obtainBadge`, le gestionnaire mémorise une absence constatée à l’activation et vérifie le badge sur le terrain. Les sauvegardes sans cette information conservent le comportement événementiel. Le test en jeu `lua_extensions.py` vérifie l’attribution par le mod lui-même.

**Action pour les autres scripts.** Relire `BadgeHas` après la mutation et au chargement, puis valider l'étape une seule fois. Préserver la distinction entre « posséder déjà » et « recevoir pendant la quête ». Tester une remise par script natif, une remise par Lua et une deuxième interaction. Étendre ce contrôle aux autres écritures synchrones avant de conclure qu'elles présentent le même problème.

## Cycle de vie et scripts natifs

- `Q.run` refuse une deuxième scène simultanée. Une transition de zone annule la scène. Les écritures déjà faites restent acquises. Enregistrer un point de reprise avant de rendre la main au moteur. Tester deux déclencheurs sur la même case et l'arrivée directement sur une case de déclenchement.
- `Q.map(zone):onEnter` accumule les fonctions. `Mod.Game.OnZoneEnter` limite le mod à une fonction par zone. `npc:onTalk` remplace le gestionnaire précédent. `Mod.OnFrame` remplace le callback de trame. Voir [objects.lua](../../eidos/sdk/lua/objects.lua), [quest.lua](../../eidos/sdk/lua/quest.lua) et [runtime.c](../../eidos/sdk/lua/runtime.c).
- `Mod.Game.RunScript(id)` demande un script de terrain déjà présent. La [file native](../../eidos/sdk/mod_v6.c) contient 32 places en attente. Le lancement exige dix trames consécutives de terrain disponible. La requête mémorise le script, le ticket et l'espace de noms, sans identifiant de zone. Suivre `script.done` par ticket et tester le changement de carte avant exécution. La fin de la tâche ne prouve pas l'effet métier.
- `Mod.OnScript` intercepte un opcode de terrain ou de combat connu. Le mod peut modifier les opérandes ou remplacer la commande. Vérifier le contexte avant interception et les effets sur les autres cartes. Cette interception ne crée pas un nouveau script de carte. Voir le [guide SDK](../../eidos/engine/lua_ui/README.md).
- Le moteur repousse le rechargement automatique durant une scène. Un rechargement manuel reste possible. `Mod.Session` ne recopie que les scalaires avec des clés texte. Les références d'acteurs et coroutines ne traversent pas ce changement.

## Persistance et reprise

Les corrections suivantes complètent le [premier audit](../audit-eidos.md).

1. Si la lecture échoue, [Q.state](../../eidos/sdk/lua/quest.lua) désactive l’écriture jusqu’au prochain chargement ou départ de partie.
2. `Mod.Storage.InStep()` indique la cohérence du mod courant. Les [checkpoints](../../eidos/tools/eidosctl) regroupent la sauvegarde et ses fichiers de mods. Les fichiers étrangers restent en place.
3. [Kanto](../../mods/kanto/main.lua) enregistre séparément le choix initial, le duel et le colis en Q1. Les [douze combinaisons](../../mods/kanto/tests/parcel.lua) passent. La migration ne peut pas récupérer un choix déjà effacé.

La [couche native](../../eidos/sdk/mod_savedata.c) prépare les données pendant `save.begin` puis décide de l'écriture à `save.done`. Conserver les 64 Kio du mod pour les états persistants, sans dupliquer les textes ou les équipes statiques.

## Reproduire les mesures

Depuis la racine, sur la version auditée avec le SDK de bureau et le support Lua UI disponibles, exécuter les commandes suivantes.

```sh
cmake -S eidos -B eidos/build-sdk -DEIDOS_BOOT=OFF -DEIDOS_LUA_UI=ON
cmake --build eidos/build-sdk --target lua_ui_preview
python3 scenario/audit-lua/verifier.py
```

Le contrôle crée uniquement des mods temporaires. Il vérifie les limites observées et signale tout changement de contrat, y compris une augmentation volontaire des limites. Il ne lance pas le jeu. Le test des badges a été mené séparément sur une copie de la sauvegarde de démo avec le même exécutable de bureau que le premier audit. Il demande deux mods chargés dans la même session.
