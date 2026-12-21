# Caverne Azurée

[Après la Ligue](apres-ligue.md) · [Panthéon](pantheon.md) · [Rencontre du sous-sol](mewtwo.md)

## Entrée et reprise

Dans Rouge et Bleu, `scripts/CeruleanCity.asm` appelle `CeruleanCitySuperNerd3Text`. Le texte anglais se trouve dans `text/CeruleanCity.asm` sous `_CeruleanCitySuperNerd3Text`. Le Panthéon masque le personnage avec `TOGGLE_CERULEAN_CAVE_GUY` dans `scripts/HallOfFame.asm`.

En 5G, [le garde](../mods/kanto/cerulean_cave.lua) reprend le sprite 72 de l’agent d’Azuria. Il bloque la seule case devant la porte 11, en (17,12) sur le plan, soit (145,76) en matrice 281. Son dialogue anglais est original. Seul le titre permanent `Q.data.leagueChampion` le fait disparaître. Huit badges seuls ne suffisent pas. Une nouvelle tentative à la Ligue ne rétablit pas le garde.

- Depuis la rive ouest de la Route 24, entrer dans l’eau à hauteur de (162,41). Longer le pont vers le sud puis suivre le coude à l’ouest. Débarquer juste à l’est de l’entrée d’Azuria (145,75).
- [Surf](../mods/kanto/field_moves.lua) exige le Badge Âme, la CS03 et un Pokémon qui connaît la capacité. Les plans de la Route 24, d’Azuria, du RDC et du sous-sol autorisent la navigation.
- Les plans de `main` (db959dea1) conservent leurs cases et leurs décors. Le compilateur local utilise `surfable` pour `surfable_water`. Les plateaux et les échelles surélevées partagent une hauteur de 16 unités. Les trois matrices commencent en (0,0).

## Parcours

| Plan | Zone et matrice | Blocs | Accès |
| --- | --- | --- | --- |
| [RDC](../maps/plans/grotte-azuree.json) | 763 · 590 | 1580 et 1581 | Sortie (45,26) vers Azuria |
| [Étage](../maps/plans/grotte-azuree-etage.json) | 764 · 591 | 1582 et 1583 | Six échelles vers le RDC |
| [Sous-sol](../maps/plans/grotte-azuree-ss1.json) | 765 · 592 | 1584 et 1585 | (17,10) vers le RDC (13,11) |

Au RDC, rejoindre la rive nord-est depuis l’entrée, traverser le bassin vers l’ouest puis descendre au sud-ouest. Débarquer en (23,20). Monter les marches en (17,22) et longer le bord ouest jusqu’à (13,11). Le détour par l’étage est facultatif.

Les couples RDC ↔ étage sont (22,5) ↔ (25,8), (46,5) ↔ (45,8), (14,7) ↔ (17,10), (17,18) ↔ (19,18), (36,14) ↔ (35,14) et (42,13) ↔ (38,13).

Au sous-sol, emprunter les marches (25,8), contourner la salle par le nord puis l’est, remonter par (41,23) et descendre par (30,15). Suivre la galerie vers (32,23), puis (29,23). Utiliser Surf depuis (29,24) vers l’ouest. Débarquer en (19,20) et monter vers l’îlot. La rencontre en (19,17) appartient au [lot Mewtwo](mewtwo.md).

## Objets

Les huit objets visibles suivent `data/maps/objects/CeruleanCave{1F,2F,B1F}.asm` de pokered. Les deux objets cachés viennent de `data/events/hidden_events.asm`. Les plans fournis suivent une géographie différente de la 1G. Les positions ont été adaptées aux galeries et aux rochers, après comparaison avec `data/maps/CeruleanCave_{1F,2F,B1F}/map.json` de pokefirered.

| Niveau | Objets visibles | Rochers à examiner |
| --- | --- | --- |
| RDC | Full Restore (18,25), Max Elixir (50,6), Nugget (24,5) | Rare Candy (32,17) |
| Étage | PP Up (45,16), Ultra Ball (21,22), Full Restore (30,9) | Aucun |
| Sous-sol | Ultra Ball (37,16), Max Revive (44,6) | Ultra Ball (48,9) |

Les [dix champs Q1](../mods/kanto/cerulean_cave_fields.lua) sont indépendants. Le ramassage valide le champ uniquement après ajout au sac. Le joueur peut réessayer si le sac est plein. Aucun objet du catalogue n’a changé.

## Vérification de la vague 12

- [Simulation Lua](../mods/kanto/tests/cerulean_cave.lua) du garde de côté, du rétablissement de sa pose, de la sauvegarde, des conditions de Surf et des dix ramassages avec échec puis reprise. Les 47 scripts Lua passent.
- Kenon a contrôlé, compilé et publié les plans. Les 237 entrées antérieures de l’index sont identiques. Les tests Rust couvrent les hauteurs, les retours et la connexité. 106 tests passent et 3 sont ignorés. Les 9 tests Python passent.
- Eidos a montré le refus de côté, la sauvegarde au Panthéon et la reprise sur disque à Bourg Palette. Après déplacement de test à Azuria, le passage est libre. Une autre prise suit la rivière depuis la Route 24 jusqu’au RDC. Les deux parcours intérieurs rejoignent le sous-sol puis l’îlot avec les directions du joueur pilotées par script. Les sept échelles fonctionnent dans les deux sens. Les dix messages de gain et le retour à Azuria sont visibles.
- [Extrait de 76 s](../build-atlas/vague12/caverne/Caverne-extrait.mp4) et [intégrale de 5 min 30 s](../build-atlas/vague12/caverne/Caverne-integrale.mp4). Les deux MP4 muets sont décodés intégralement par FFmpeg. Écran supérieur à 12 captures/s, export à 30 images/s, sans accélération.
- Limites des prises : copies de profil, Panthéon préparé à l’étape 6, autres prises avec badges, CS03, Surf et titre préactivé sauf pour le garde. Dresseur de la Route 24 déjà battu. Départs préparés par tronçon, par échelle et par objet. Le trajet depuis Bourg Palette, le sac plein et la reprise de chaque objet sur disque ne sont pas filmés. Le combat figure dans le lot Mewtwo.
