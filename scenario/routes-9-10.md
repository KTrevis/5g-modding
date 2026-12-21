# Routes 9 et 10 · D’Azuria à Lavanville

## Parcours

1. Sortir d’Azuria vers l’est. La clôture de la [Route 9](../maps/plans/route-9.json) impose de passer par l’arbuste en (3,17). Il faut la CS01, le Badge Cascade et un Pokémon hors Œuf qui connaît Coupe. Refuser laisse le passage fermé. Confirmer retire l’arbuste et enregistre `cutRoute9`, y compris au retour.
2. Descendre le premier rebord. La CT30 est en contrebas à l’ouest. Suivre la piste vers l’est sur la ligne 22. Remonter en colonne 53, décaler d’une case à gauche en ligne 15, puis remonter en ligne 11. Le panneau en (30,16) rappelle la direction du fleuve.
3. Sur la [Route 10](../maps/plans/route-10.json), descendre vers la ligne 18, longer les herbes puis contourner le Centre par l’est. Son entrée est en (22,29). Le panneau en (16,30) explique que Flash est facultatif. L’entrée nord de la [Grotte](grotte.md) est en (17,28).
4. La sortie sud est en (6,79). Lire le panneau en (13,81). À l’est, descendre en colonne 16, puis rejoindre la colonne 11. À l’ouest, suivre les rebords jusqu’au virage de Wren. Les deux chemins rejoignent [Lavanville](lavanville.md) par les colonnes 9 à 11. La rive de la Centrale reste facultative.

Les coordonnées sont locales aux plans. Ajouter (192,64) pour la zone 514 et (256,64) pour la zone 509 dans la matrice 281.

## Objets

| Route | Case | Interaction | Sauvegarde |
| --- | --- | --- | --- |
| 9 | (14,26) | Ball visible, CT30 Téléport | `route9Teleport` |
| 9 | (23,14) | Paroi à l’ouest du rebord, Huile | `route9Ether` |
| 10 | (13,30) | Clôture à l’ouest du panneau nord, Super Potion | `route10SuperPotion` |
| 10 | (10,83) | Paroi à l’est de Glen, Huile Max | `route10MaxEther` |

Interagir face à la case. Un sac plein préserve l’objet. Une remise réussie désactive le ramassage après sauvegarde et rechargement.

## Dresseurs

- Les fiches [Route 9](cartes/Route9.md) et [Route 10](cartes/Route10.md) donnent les équipes et les événements de référence `EVENT_BEAT_ROUTE_9_TRAINER_0` à `_8` et `EVENT_BEAT_ROUTE_10_TRAINER_0` à `_5`. Les dialogues anglais et les lignes de vue sont propres aux plans du mod.
- La Route 9 réunit Ivy, Ashby, Dale, Cleo, Flint, Bert, Wes, Doug et Pip. Leurs victoires utilisent `beatRoute9Trainer1` à `beatRoute9Trainer9`.
- La Route 10 réunit Watts sur la rive de la Centrale, Glen et Reed au sud, Luz et Gran au nord et Wren près de Lavanville. Leurs victoires utilisent `beatRoute10Trainer1` à `beatRoute10Trainer6`.
- Entrer dans le champ de vision ou parler au dresseur déclenche le combat. Une défaite ou une égalité autorise un nouvel essai. Après la victoire, parler au dresseur permet de relire sa réplique finale.
- Les états sont indépendants des combats de la Grotte, de la Centrale et de la Tour.

## Vérification

Depuis la racine, lancer `lua mods/kanto/tests/east.lua` et `lua mods/kanto/tests/parcel.lua`. Le premier teste les conditions de Coupe, les panneaux, les quatre objets, les lignes de vue, les quinze équipes, la défaite, l’égalité et le rechargement. Le second contrôle l’intégration des quêtes de Kanto.
