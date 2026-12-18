# Route 18

- [Extérieur](plans/route-18.json) en zone 542, blocs 896 et 897. Départ en [40, 19].
- [Poste](plans/route-18-poste.json) en zone 543, bloc 898. Le modèle 40961 a deux accès latéraux et un toit plus large que dans l’atlas.
- Le plan PokéMaps de Rouge Feu et Vert Feuille commence en [2144, 4864]. Une case mesure 16 pixels. Le rectangle de 64 × 32 cases exclut les bords droit et inférieur.
- L’atlas ne fournit aucun intérieur pour ce poste. Le rez-de-chaussée reprend le mobilier de Kenon. Le [premier étage](plans/route-18-poste-etage.json) est une création originale en zone 720, bloc 1360.

```sh
./pokemaps-cli screenshot gen3-kanto --bounds 2144,4864,3168,5376 --grid 16 --with-interiors
```

## Poste de la Route 18

- Les six passages latéraux gardent leurs indices de 0 à 5. Les trois lignes du tapis restent libres.
- Au RDC, partir de [10, 10] vers la droite. L’escalier en [11, 10] relie le passage 6 du RDC au passage 0 de l’étage. Pour redescendre, partir de [12, 10] vers la gauche.
- La position de l’escalier et l’aménagement de l’étage sont déduits. La salle de lecture reprend les dimensions du RDC, ses matériaux et ses deux fenêtres. Deux bibliothèques occupent le coin sud-ouest. Un passage libre entoure la table et les deux chaises.

## Raccords

- Au nord, la chaussée arrive de la Route 17 en X 30 à 38 et tourne vers l’ouest pour retrouver la piste en X 10 à 18.
- À l’est, les lignes 18 à 20 rejoignent les lignes 50 à 52 de Parmanie.
- Les deux rebords en Z 8 laissent le passage en X 14 pour remonter vers la Route 17.
- Les seuils ouest et est du poste sont en X 42 et 50, Z 18 à 20. Ils correspondent aux cases X 1 et 15, Z 6 à 8 du poste.
- Depuis la sortie est, descendre en [51, 22] puis tourner à gauche pour atteindre les hautes herbes en X 42 à 47 et Z 23 à 26.
- Les récifs utilisent la texture transparente `km154_074` sur l’eau. Les placer tous comme objets 3D provoquait un plantage d’Eidos au déchargement du bloc ouest.
