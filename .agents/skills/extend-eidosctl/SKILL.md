---
name: extend-eidosctl
description: Ajouter ou modifier une commande eidosctl pour inspecter ou modifier Eidos en jeu. Choisir entre une commande Lua, une extension du SDK et une fonction de pilotage de session. Tester la commande sur une partie isolée.
---

# Étendre eidosctl

Exécute les commandes depuis la racine du dépôt. Consulte le [guide de la CLI](../../../eidos/docs/dev-cli.md) et les [commandes existantes](../../../eidos/tools/commands).

## Choisir où intervenir

- Pour une action de jeu, cherche d’abord la fonction dans `eidos/sdk/lua/types/` et son implémentation dans `eidos/sdk/lua/objects.lua`. Réutilise `Mod.Game`. Ajoute une sous-commande au domaine existant si possible.
- Si une capacité manque aux mods, étends le SDK en suivant [les règles LuaLS](../../../eidos/AGENTS.md). Suis le chemin de `AddPartyMember` pour une opération native. Mets à jour la source des fichiers générés, puis lance `python3 tools/apigen.py` et `python3 tools/apigen.py --check` depuis `eidos/`. Vérifie avec LuaLS un appel valide et une erreur de type. Recompile les couches modifiées.
- Pour le pilotage de session, consulte `eidos/tools/eidosctl` et `eidos/host/dev_cli.c`. Garde la sélection de session, les verrous et les délais dans le client. Le moteur traite les requêtes sur le fil du jeu. Préserve la socket Unix privée.
- Pour enchaîner des actions sur plusieurs ticks, utilise `scenario` et `Dev.Call`. Seul le scénario local de confiance dispose de `Dev`. Une commande exécutée dans le jeu doit rendre la main pour laisser avancer la simulation.

## Ajouter une commande Lua

Crée `eidos/tools/commands/<nom>.lua`. Utilise un nom qui respecte `[a-z][a-z0-9_-]*`. Vérifie dans le client que le nom ne désigne pas déjà une commande intégrée. Le client relit le fichier à chaque appel et le découvre dans `--help`. Aucun enregistrement ni recompilation pour un ajout Lua seul.

Exemple de commande temporaire `zone.lua` qui vérifie la zone du joueur.

```lua
local expected = math.tointeger(args[1])
assert(#args == 1 and expected and expected >= 0 and expected <= 65535,
       "zone ID (0..65535)")
local player = Mod.Game.GetPlayer()
assert(player.position, "player outside field")
return {zone = player.zone, matches = player.zone == expected}
```

- `args` contient les chaînes après le nom de commande. Valide les paramètres avant toute écriture. Une erreur Lua ne restaure pas les mutations précédentes.
- Retourne une seule valeur JSON. Extrais les champs des objets du SDK dans des tables simples. Utilise des clés texte ou une liste dense à partir de 1. Une table vide devient `[]`. Utilise `assert` pour un échec et `return` pour le résultat. Le client produit l’enveloppe JSON.
- Sélectionne le mod avec `--mod` avant la commande pour les données locales au mod, notamment les PNJ.

## Vérifier en jeu

- Consulte `./eidosctl sessions`. Lance ta propre copie avec `./eidosctl start` dans un worktree libre. Utilise son ID avec `--session` pour chaque action. Sans ID, la CLI peut sélectionner la seule partie active d’un autre worktree.
- Sur la sauvegarde de démo, attends le terrain avec `./eidosctl --session "$id" wait 'Mod.Game.GetPlayer().position ~= nil'`. Pour l’exemple, vérifie que `zone 391` renvoie `matches=true`, que `zone 390` renvoie `false` et que `zone invalide` échoue.
- Pour une écriture, relis l’état réel. Si le SDK diffère l’action, utilise `step` en pause ou `wait` en cours de jeu. Arrête uniquement ta session de test avec `./eidosctl --session "$id" stop`.
- Documente la commande dans le guide. Ajoute une régression dans [le test d’intégration](../../../eidos/tests/dev_cli.py) et lance `python3 eidos/tests/dev_cli.py`. Ce test copie les commandes et les mods de démonstration. Distingue les résultats vérifiés des contrôles impossibles à exécuter.
