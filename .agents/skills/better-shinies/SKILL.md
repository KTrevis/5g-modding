---
name: better-shinies
description: Créer, retoucher, comparer ou restaurer des shinies personnalisés par famille pour le mod Better Shinies d’Eidos. Utiliser aussi pour poursuivre une génération, traiter les retours sur les palettes ou intégrer une sélection validée. Ne concerne pas le taux de rencontre shiny.
---

# Better Shinies

Exécuter les commandes depuis la racine. Lire [le guide du mod](../../../mods/better-shinies/README.md) pour le format et les dépendances. Les espèces de base vont de 1 à 649. Les formes avec une palette distincte exigent un traitement séparé.

## Préparer le lot

- Vérifier le catalogue actif, les propositions en cours et les consignes déjà validées. Préserver les versions successives sous `build-atlas/shinies/<lot>/`. Garder les sprites extraits et les pages qui les contiennent en local.
- Pour une génération, travailler par lots d’environ 25 à 35 espèces, sans couper les familles. Terminer tout le périmètre demandé. Pour une retouche, limiter les changements aux espèces demandées. Vérifier la cohérence avec les autres branches et générations.
- Examiner les vues normales et officielles avant de choisir un thème. Exemple pour Tortipouss, Boskara et Torterra.

```sh
python3 .agents/skills/better-shinies/scripts/slots.py 387 388 389
python3 mods/better-shinies/preview.py --only 387 388 389
```

Le script donne les indices décimaux et le nombre de pixels visibles dans chaque pose. Un indice peut servir à la fois aux pupilles et aux contours. Pour localiser une zone ambiguë, tester une couleur témoin sur cet indice dans une copie temporaire, puis l’enlever.

## Concevoir par famille

1. Donner à chaque famille une idée visuelle précise. Nommer la matière, la lumière ou le motif, puis décider où ils apparaissent. Consulter dans `palettes.json` le feuillage cuivré de Germignon, le quartz et les rubis de Ténéfix ou l’armure de Drackhaus reprise sur les ailes de Drattak.
2. Choisir les nuances à la main pour les zones du sprite. Vérifier les indices à chaque évolution. Éviter les dégradés génériques réutilisés entre familles et le tri automatique par luminosité. L’automatisation sert à inspecter, comparer et tester.
3. Protéger la lisibilité des yeux, des contours, du ventre et des petits motifs. Contrôler les ombres et reflets après conversion DS à 5 bits par canal. Distinguer le résultat du normal et du shiny officiel à taille réelle.
4. Conserver un excellent shiny officiel quand c’est pertinent. Pour reprendre exactement ses couleurs, utiliser une référence `[espèce, indice]` comme Maskadra vers Arakdo. La source est la palette **officielle** avant ce mod. Pour partager une teinte personnalisée, recopier sa valeur hexadécimale.

## Tester et itérer

Conserver un JSON cumulatif de propositions. Une règle remplace tous les indices personnalisés de l’espèce. Partir de la dernière règle pour une correction partielle. L’indice 0 est transparent. Les indices omis gardent le shiny officiel.

```sh
lot=build-atlas/shinies/essai
mkdir -p "$lot"
# Après avoir écrit les règles dans ce fichier
python3 mods/better-shinies/preview.py --changes "$lot/propositions.json" --only 387 388 389 --build
cp -R build-atlas/shinies/atelier/changes/index.html build-atlas/shinies/atelier/changes/mod "$lot/"
```

- `--only` limite l’affichage. Le module compilé inclut tout le catalogue et les propositions. L’export de l’éditeur ne couvre que les espèces affichées et ne sauvegarde rien automatiquement.
- Pour restaurer un shiny, supprimer sa règle. Si elle est déjà dans le mod actif, partir d’une copie **complète** du catalogue avec toutes les retouches, retirer la règle et utiliser `--catalog "$lot/catalogue.json" --only … --build`. Une omission dans `--changes` seul conserve la règle active. Inclure les restaurations dans les numéros affichés. Remplacer les libellés génériques par les noms français.
- Chaque génération de l’aperçu ciblé réutilise `build-atlas/shinies/atelier/changes/`. Copier la page et le dossier `mod` dans le lot avant de lancer un autre aperçu. Ne pas modifier le mod principal pendant les essais.

Faire deux passes visuelles et corriger les résultats faibles avant présentation.

1. Comparer les trois colonnes de face. Chercher les teintes trop proches, les répétitions entre familles, les ruptures entre évolutions et les détails qui disparaissent. Essayer une autre direction pour les cas faibles.
2. Revoir les versions corrigées de face et de dos. Vérifier les aplats de dos, les couleurs partagées et les ombres inversées. Tester les cas sensibles en combat dans Eidos. Utiliser le mod isolé et une capture dans le dossier du lot.

```sh
printf 'mash field A 35\nwait battle_map 1\nshot preview\nquit\n' > "$lot/steps"
EIDOS_UI_SCRIPT="$PWD/$lot/steps" EIDOS_DEBUG_PARTY=387s:35 EIDOS_DEBUG_BATTLE="wild 389s 35" \
  ./play-test --mods "$PWD/$lot/mod" --window --layout one --screenshot-dir "$PWD/$lot"
```

Inspecter la capture. Inverser les espèces si nécessaire. Distinguer les contrôles de l’atelier des combats réellement observés.

## Présenter puis intégrer

- Montrer directement dans le chat uniquement les nouveautés, retouches et restaurations du tour, en ordre Pokédex, **Normal | Shiny officiel | Nouveau shiny**, avec Face et Dos. Dans T3 Code, vérifier la page ciblée avec `html_preview`, puis l’afficher avec `html_render`. Fractionner les grandes listes si nécessaire. Signaler les officiels conservés et les limites de vérification.
- Après les retours, repartir du dernier lot cumulatif. Préserver les choix validés. Si une demande dit « même thème », rechercher la référence exacte avant de choisir les couleurs.
- Après validation, intégrer uniquement la sélection approuvée dans `mods/better-shinies/palettes.json` en conservant les autres règles et l’ordre national. Mettre à jour si nécessaire les noms officiels dans `preview.py`, les régions et thèmes dans `preview.html`, la couverture dans `test.mjs`, les chiffres du README et la version du manifeste de `mods/quality-of-life`. Le module et la table des suiveurs sont livrés par QoL.
- Exécuter `./mods/better-shinies/build.sh`, `python3 mods/better-shinies/test.py` et `python3 mods/better-shinies/preview.py --all`. Vérifier les IDs, les restaurations et le diff. À catalogue et ordre identiques, comparer le WASM au module testé avec `cmp`. Conserver le module recompilé avec ses sources.
