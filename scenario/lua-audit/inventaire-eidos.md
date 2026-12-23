# Ajouts locaux à Eidos et Aletheia

> Cet inventaire décrit la révision antérieure aux migrations. Les noms d’API et les chemins de cette révision sont historiques. Voir le [bilan des trois passes](migration-mods.md) pour l’état actuel.


Le système de quêtes, le journal et le support Lua sont des ajouts de notre dépôt. Le commit local `d8e6cabee` a introduit les quêtes, le journal et les Pokédex régionaux ensemble. La couche Lua existait déjà dans notre historique au commit `f9debb449`.

## Périmètre et vérification

- Base officielle [Eidos 9a6364ebb](https://github.com/Project-Holon/eidos/tree/9a6364ebb90fc5f6f0681d077da28e2807ad47b2) et [Aletheia c020493bea](https://github.com/Project-Holon/aletheia/tree/c020493bea2ef3659bd181583a186bfb600e4a7d), épinglées dans le [README du projet](../../README.md#source-history).
- Contrôle complémentaire sur la [branche officielle Eidos au commit 99d1ed5ea](https://github.com/Project-Holon/eidos/tree/99d1ed5eab680330a0ed695a81afb1ceb1d6ed46). Aucun des deux arbres officiels Eidos ne contient les répertoires `sdk/lua` et `engine/lua_ui`, ni les symboles `Mod.Quest`, `LUA_JOURNAL` ou `quest_journal`.
- Comparaison Git des arbres commités. Chaque sous-répertoire local est comparé à la racine du dépôt officiel correspondant. Les chiffres incluent les tests, la documentation et les sources générées. Une ligne Lua et sa copie embarquée en C comptent donc deux fois. Les travaux non commités sont exclus.
- [Liste exhaustive des écarts par fichier](ecarts-amont.csv). La dernière colonne marque les chemins modifiés aussi par Project Holon entre les deux révisions Eidos. Les 25 chemins communs indiquent où relire une future fusion. Ils ne prouvent aucun conflit.

| Arbre local | Fichiers ajoutés | Modifiés | Supprimés | Lignes ajoutées | Retirées |
| --- | ---: | ---: | ---: | ---: | ---: |
| Eidos sur main `e327c83b8` | 103 | 165 | 0 | 26 294 | 1 138 |
| Eidos sur cette branche `929aca402` | 103 | 163 | 0 | 26 323 | 1 072 |
| Aletheia sur les deux révisions | 1 | 9 | 0 | 237 | 21 |

La branche locale main inclut en plus la suppression des raccourcis vers l’équipe depuis le menu pause. Les deux lignes Eidos représentent deux versions du même projet et ne s’additionnent pas. Les cartes, le contenu de Kanto, les éditeurs et les lanceurs à la racine sont hors des totaux.

## Ce que fournit déjà Project Holon

Le [guide officiel](https://github.com/Project-Holon/eidos/blob/99d1ed5eab680330a0ed695a81afb1ceb1d6ed46/docs/modding.md) décrit les mods de données, les archives NARC, les extensions natives, les événements, les règles, les accès à l’état du jeu et les données de mod par sauvegarde. Ces fondations existaient avant notre couche Lua.

L’événement [menu.open](https://github.com/Project-Holon/eidos/blob/9a6364ebb90fc5f6f0681d077da28e2807ad47b2/sdk/api/v7/events.json#L517) existe déjà. Il signale l’ouverture et permet de la refuser. Le [menu des mods](https://github.com/Project-Holon/eidos/blob/99d1ed5eab680330a0ed695a81afb1ceb1d6ed46/sdk/mod_menu.c) gère les extensions installées et leurs réglages. Aucun des deux ne permet à un mod Lua d’ajouter un bouton dans le menu pause officiel.

## Inventaire fonctionnel des écarts

Les chemins ci-dessous sont relatifs à Eidos. Le CSV donne les fichiers de chaque répertoire.

| Domaine | Ajout ou adaptation locale | Points d’entrée |
| --- | --- | --- |
| Exécution Lua | Lua 5.4, environnement isolé par mod, modules locaux, budgets, rechargement à chaud, état de session, branchement aux événements et scripts natifs | [runtime.c](../../eidos/sdk/lua/runtime.c), [bindings.c](../../eidos/sdk/lua/bindings.c), [lua_bridge.c](../../eidos/host/lua_bridge.c) |
| Chargement | Manifeste JSON en plus du texte, point d’entrée Lua, préférences et adaptation du chargement des tables et ressources | [mod_manifest_file.c](../../eidos/sdk/mod_manifest_file.c), [mod_loader.c](../../eidos/sdk/mod_loader.c), [vfs_narc.c](../../eidos/sdk/vfs_narc.c) |
| Interface Lua | Panneaux Yoga, console, aperçu, écrans en pixels et dessin temporaire sur le terrain | [lua_ui](../../eidos/engine/lua_ui/README.md), [frame.c](../../eidos/engine/ui/core/frame.c) |
| Scènes et acteurs | Déclencheurs sur carte, PNJ natifs ou créés, déplacement, orientation, caméra, dialogues, choix, saisie et reprise des scènes | [objects.lua](../../eidos/sdk/lua/objects.lua), [actors.inc](../../eidos/sdk/lua/actors.inc), [quest.lua](../../eidos/sdk/lua/quest.lua) |
| Quêtes | Déclarations, prérequis, objectifs, compteurs, récompenses, état persistant, lecture des quêtes débloquées | [quest.lua](../../eidos/sdk/lua/quest.lua#L638) |
| Journal | Publication à l’ouverture, icône et textes, ligne dédiée avant Sauvegarder, touche Y, onglets, liste et défilement | [journal.lua](../../eidos/sdk/lua/journal.lua), [menu.c](../../eidos/engine/ui/field/menu.c), [quest_journal.inc](../../eidos/engine/ui/quest_journal.inc) |
| Sauvegarde | Sérialisation des données de scénario, migration, récupération des écritures interrompues, remontée des erreurs au mod | [mod_savedata.c](../../eidos/sdk/mod_savedata.c), [mod_event_session.c](../../eidos/sdk/mod_event_session.c), [quest.lua](../../eidos/sdk/lua/quest.lua#L47) |
| Services de jeu | Appels Lua pour le premier Pokémon, les dons, les échanges, les soins, le PC, la pension, les boutiques, l’audio et les téléportations | [mod_state.c](../../eidos/sdk/mod_state.c), [game.h](../../eidos/sdk/lua/game.h) |
| Combats et rencontres | Dresseurs définis en Lua, duels, rencontres fixes, tutoriel, fantôme, Safari, pêche avec plusieurs cannes, capacités de terrain | [trainer.inc](../../eidos/sdk/lua/trainer.inc), [mod_table.c](../../eidos/sdk/mod_table.c), [correctifs des overlays](../../eidos/stubs/ov/) |
| Régions | Carte et Vol personnalisés, centres de retour, Pokédex régionaux, carte Dresseur et badges | [regions.c](../../eidos/engine/ui/regions.c), [dex_data.c](../../eidos/sdk/dex_data.c), [badges.c](../../eidos/engine/ui/badges.c), [region_assets.c](../../eidos/sdk/region_assets.c) |
| Rendu et contrôles | Interpolation du décor, caméra de terrain et de combat, éclairage des grottes, courants, course en bascule, vitesse du texte et gestion de l’avance rapide | [hw3d.c](../../eidos/engine/g3d/hw3d.c), [settings.c](../../eidos/engine/platform/settings.c), [platform.c](../../eidos/engine/platform/platform.c) |
| Démarrage et développement | Nouvelle partie personnalisée, reprise à chaud, compilation locale, console distante, sessions, points de reprise, génération des types et tests automatisés | [new_game.c](../../eidos/demo/new_game.c), [eidosctl](../../eidos/tools/eidosctl), [apigen.py](../../eidos/tools/apigen.py), [tests](../../eidos/tests/) |
| Aletheia | Adaptations des événements de combat, des structures de carte Dresseur, de l’échange, du Safari et des animations de capture | [ov010](../../aletheia/src/game/ov010/), [ov021](../../aletheia/src/game/ov021/fld_trade.c), [ov093](../../aletheia/src/game/ov093/), [ov094](../../aletheia/src/game/ov094/btlv_mcss.c) |

## Dépendances du journal

[main.lua](../../mods/kanto/main.lua) initialise `Mod.Quest()`, charge les modules et appelle `Q.register()`. Les quatre déclarations directes de `Q.define` sont [intro](../../mods/kanto/intro.lua#L134), [starter](../../mods/kanto/starter.lua#L65), [blue](../../mods/kanto/blue.lua#L74) et [parcel](../../mods/kanto/parcel.lua#L42). Elles forment une chaîne. Le reste de l’aventure peut avancer sans produire une nouvelle ligne dans le journal.

Sur la révision `929aca402`, une recherche statique hors tests relève 71 fichiers Lua de Kanto contenant `Q.`, dont 52 avec `Q.map(` et 33 avec `Q.run(`. Ces groupes se recouvrent. Par exemple, [le Conseil des Quatre](../../mods/kanto/elite_four.lua) utilise les scènes, les cartes et les données de progression sans déclarer de quête.

À l’ouverture du menu, [le SDK](../../eidos/sdk/lua/quest.lua#L883) appelle `Q.journal()`, transforme les entrées en données d’affichage et les transmet au chargeur. Le [menu natif](../../eidos/engine/ui/field/menu.c#L980) attend son état interactif avant de lire ces données. Ce point peut expliquer une apparition tardive. Aucun temps de rendu n’a été mesuré dans cet inventaire.

### Découpage recommandé

1. Garder les services de jeu et l’accès au menu pause dans le moteur. Exposer une API indépendante du contenu des quêtes.
2. Séparer dans le SDK les fonctions de scène et de sauvegarde du registre de quêtes. Préserver les appels existants de Kanto pendant la migration.
3. Déplacer la présentation du journal dans un mod optionnel. Lui transmettre une copie des entrées publiques, avec le nom du mod source pour distinguer deux quêtes de même identifiant.
4. Vérifier séparément Kanto sans journal, le journal sans quête, deux fournisseurs de quêtes et une entrée de menu sans lien avec les quêtes.

Ce découpage est une proposition. L’inventaire décrit le code commité avant la refonte.
