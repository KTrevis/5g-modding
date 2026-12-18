# Route 16

- La [route](plans/route-16.json) occupe la zone 536 et les blocs 872 à 875. La [maison](plans/route-16-maison.json) utilise la zone 537 et le bloc 876. Le [poste](plans/route-16-poste.json) utilise la zone 538 et le bloc 877.
- L’atlas local Rouge Feu et Vert Feuille donne le rectangle [1824, 1664, 2848, 2688[ à 16 pixels par case. Utiliser `./pokemaps-cli screenshot gen3-kanto --bounds 1824,1664,2848,2688 --with-interiors`. Le cadrage utile commence en [2144, 2112]. La mer remplit la marge hors carte au nord et à l’ouest.
- La maison reprend le plan `route-16-house/area`. La porte [32, 35] ramène en [32, 36]. Le tapis de sortie couvre [5, 10] à [7, 10].
- L’atlas ne fournit aucun intérieur du poste. Les deux passages indépendants reprennent les ouvertures extérieures, en X 43 et 48, aux lignes 35 à 37 et 42 à 44. Dans le poste, les tapis sont en X 3 et 14 aux lignes 4 à 6 et 10 à 12. Le passage nord rejoint la maison. Le passage sud rejoint la piste. Un escalier dessert l’étage créé dans Kenon (718). Les contrôles de bicyclette et les événements de scénario ne sont pas simulés.

## Raccords

- Le chemin est rejoint Céladopole aux lignes 42 à 44.
- Les pistes et les hautes herbes se prolongent sur la Route 17 au sud, entre les clôtures en X 23 et 44.

## Rendu du poste et du tapis

- `double_gate: [43, 34]` place le coin nord-ouest du poste sur un rectangle bloqué de 6 × 11 cases dans un même bloc. Le maillage comporte quatre auvents et deux pans de toit. Les passages restent définis dans `warps`.
- `room.tiled_carpet: true` répète le motif à 16 texels par case. Le tapis de la maison mesure 6 × 4 cases. Il utilise trois motifs de 32 × 32 texels en largeur et deux en profondeur. Les autres pièces conservent leur rendu par défaut.
