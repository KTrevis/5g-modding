# Sprites et portraits HeartGold dans Eidos

Le client installe l’index dans `heartgold/ipkj-v1/HGSS/hgss/sprites.json`.
Chaque identifiant désigne le numéro du membre graphique dans l’archive IPKJ
d’origine. Il reste stable quand la liste des mods change. L’import conserve
les archives brutes et les ressources Kanto installées auparavant.

## Personnage sur le terrain

Choisir un code de mod libre entre `0x3000` et `0x3EFF`. Reprendre le champ
`like` du membre dans l’index. Pour le membre 165 de `a/0/8/1`, ajouter cette
ligne à `eidos/tables/overworld.txt` dans le mod.

```text
0x3100 = hgss:165 like 0x0D
```

Utiliser ensuite le code `0x3100` pour le PNJ. Les références `hgss:` sont
réservées aux codes de mods pour préserver les personnages natifs.

Les 832 membres BTX0 sont disponibles sous `hgss/overworld/<id>.png`.
Les 175 personnages au format de marche standard ont douze poses.
Les 574 suiveurs ont huit poses à 32 pixels ou six à 64 pixels. Pour les
grands suiveurs, Noir affiche la troisième direction en miroir pour la
quatrième. Les 83 autres ressources utilisent leur première pose fixe.
Les animations spéciales restent dans les archives brutes. Vérifier les
appuis et l’orientation en jeu avant de publier un nouveau PNJ.

## Combat et bandeau VS

Créer `eidos/tables/hgss_portraits.txt` dans le mod. Chaque ligne donne le
type de portrait, l’emplacement cible dans Noir et le membre source IPKJ.

```text
battle 7 = 230
vs 6 = 100
```

- `battle` accepte les blocs 2 à 94 de `a/0/7/2`. Le bloc 7 remplace les
  membres 56, 57 et 63 par les fichiers `hgss/battle/230/{0,1,7}`. La table
  du jeu associe les classes de dresseur à ces blocs. Tous les dresseurs du
  même bloc voient la modification. Les 129 sources de `a/0/5/8` sont
  numérotées de 0 à 640 par pas de 5.
- `vs` accepte les emplacements 2 à 21 de `a/1/8/0`. L’emplacement 6
  remplace les membres 6 et 28 par les fichiers `hgss/vs/100/{0,22}`.
  L’index énumère 29 portraits de `a/1/0/9` avec palette et cellule associées.

Le convertisseur utilise la première cellule des portraits animés. Le
portrait double 510 partage la première palette de 16 couleurs. Les
placements spécifiques et les retouches des anciens portraits Kanto restent
actifs tant que le mod ne remplace pas leur emplacement.

## Mises à jour et vérifications

Les tables texte font partie du mod. Les correctifs d’image utilisent les
chemins `hgss/...` de la bibliothèque. Eidos lit la dernière version montée
pour chaque fichier et associe ensemble les images et la palette. Retirer
la ligne de la table pour revenir au portrait précédent au redémarrage.

Après `./game-assets prepare`, exécuter `scenario/heartgold/test_sprite_library.py`
avec le Python du cache HeartGold et les dépendances de `requirements.txt`.
