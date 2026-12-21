# Route 23

[Parcours de la Ligue](route-victoire.md) · [Plan original](../maps/plans/route-23.json) · [Contrôles](../mods/kanto/route23.lua) · [Référence anglaise](cartes/Route23.md)

## Plan et raccords

La zone 750 utilise les blocs 1480 à 1482, avec une origine en (0,32) dans la matrice 577. Les coordonnées ci-dessous sont locales. Les scripts ajoutent 32 à Z pour les gardes et les interactions. Le sentier suit un défilé à deux niveaux de falaises. Sept clôtures traversent le défilé. Deux îlots rocheux encadrent la traversée. Une crête sépare les deux accès à la grotte. Les seuls passages entre les deux secteurs passent par la Route Victoire.

| Indice | Case | Destination | Retour dans la zone 750 |
| --- | --- | --- | --- |
| 0 | (16,91) | Poste 749, passage 1 | (16,90) |
| 1 | (16,22) | RDC 751, sortie 0 | (16,23) |
| 2 | (10,8) | Premier étage 752, sortie 0 | (10,9) |
| À pied | (20,0) | [Plateau Indigo](plateau-indigo.md) 754, bord sud (20,31) | (20,0) |

Le panneau en (14,24) rappelle Force. Le passage en (20,3) mène au plateau. La clôture en (21,3) indique la direction de la Ligue. Le départ de prévisualisation Kenon est en (10,9) pour valider la partie isolée. Depuis Jadielle, le joueur arrive par le poste.

## Contrôles et sauvegarde

Le poste 749 contrôle Roche. Les gardes natifs de Noir (sprite 72, déjà utilisé aux postes de Safrania) alternent entre les colonnes 15 et 17. Les scripts emploient des dialogues anglais originaux.

| Badge | Indice natif | Z du garde et du déclencheur en X = 16 |
| --- | --- | --- |
| Cascade | 1 | 85 |
| Foudre | 2 | 77 |
| Prisme | 3 | 69 |
| Âme | 4 | 61 |
| Marais | 5 | 44 |
| Volcan | 6 | 36 |
| Terre | 7 | 28 |

- La case (16,Z−1) reste bloquée tant que le garde ne valide pas le badge. Le refus automatique ramène le joueur en (16,Z+1). Parler directement au garde permet aussi de présenter le badge.
- Les sept booléens Q1 `route23Pass1` à `route23Pass7` sont absents des anciennes sauvegardes. Une réussite les active séparément. Chaque entrée réapplique les collisions en vérifiant aussi les badges natifs. Le retour ne relance aucun contrôle validé.
- Les deux contrôles proches de l’eau se font à terre. Le contrôle Âme précède la berge car Surf nécessite ce badge. Le moteur gère l’embarquement, le trajet et le débarquement entre les lignes 57 et 47. Le filtre de [capacités](../mods/kanto/field_moves.lua) couvre les zones 428 à 753 et exige aussi la CS03 et un Pokémon connaissant Surf.
- [Route Victoire](../mods/kanto/victory.lua) réinitialise ses énigmes lors de la sortie de la grotte. Aucun objet du jeu ne change.

## Sources et vérifications

Révisions locales conformes à [progression](progression.md). Dans pokered, voir `scripts/Route23.asm` (Route23DefaultScript, Route23GuardsYCoords, Route23SetVictoryRoadBoulders), `data/maps/objects/Route23.asm` et `text/Route23.asm` (_Route23YouDontHaveTheBadgeYetText, _Route23OhThatIsTheBadgeText, _Route23GoRightAheadText, _Route23VictoryRoadGateSignText). Le fichier `data/maps/Route23/map.json` de pokefirered sert au relevé des accès. Le tracé, les distances et les dialogues sont propres à ce mod.

- `lua mods/kanto/tests/route23.lua` simule les refus, la validation, la sauvegarde, le rechargement, le retour et les conditions de Surf. Les 40 scripts Lua passent, y compris parcel.
- `python3 -m unittest maps/test_route23.py` vérifie la séparation des secteurs, les sept fermetures et le passage obligatoire sur l’eau. Kenon a validé, compilé et synchronisé les plans.
- Eidos a montré les sept refus, le dialogue de côté avec retour à la pose, le parcours du poste au RDC, Surf dans les deux sens, le retour au poste, les deux portes de la grotte dans les deux sens et, en vague 11, la traversée nord dans les deux sens. La sauvegarde sur disque reste non vérifiée dans Eidos.
- [Intégrale](../build-atlas/vague10/route23/Route-23-integrale.mp4) de 153,1 s et [extrait](../build-atlas/vague10/route23/Route-23.mp4) de 67,4 s. Captures muettes à 10 images/s, sans accélération, décodées par FFmpeg. Les scènes utilisent une copie de sauvegarde avec introduction terminée, CS03 et un Pokémon de test connaissant Surf. Les refus utilisent des badges incomplets. Le trajet complet commence au nord du poste avec les huit badges. Le retour sud utilise les sept validations préactivées. Les variantes et les deux côtés de la grotte démarrent à des positions préparées. La traversée intérieure relève du lot Route Victoire.
