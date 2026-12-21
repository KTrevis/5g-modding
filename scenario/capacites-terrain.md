# Capacités de terrain à Kanto

[Retour au parcours](progression.md) · [Autorisations et animation](../mods/kanto/field_moves.lua) · [Destinations de Vol](../mods/kanto/fly.lua)

## Références et comportement

Dans Rouge et Bleu, `engine/menus/start_sub_menus.asm` → `.choseOutOfBattleMove` distribue les contrôles entre `.cut`, `.strength`, `.flash`, `.surf` et `.fly`. `engine/items/town_map.asm` → `BuildFlyLocationsList` consulte les villes visitées. Kanto conserve les cinq badges du [tableau de progression](progression.md). Les dialogues ajoutés dans le mod sont des textes originaux en anglais.

Dans Noir, [le menu d’équipe](../aletheia/src/game/ov091/pokelist.c) recherche les capacités de terrain apprises. Les [contrôles du terrain](../aletheia/src/game/ov010/move_pokemon.c) sélectionnent ensuite le script de la capacité ou le voyage. Le nom de certaines fonctions décompilées peut induire en erreur. La commande 15 du menu correspond à Vol, à l’indice 4 des contrôles et au cas 15 de `EVENT_FIELD_PROCLINK_ReturnPokeList` qui ouvre normalement la carte d’Unys.

- Eidos consulte `move.known` lors de la recherche devant le joueur, dans les scripts et dans le menu d’équipe. Dans ce dernier, le site 2 contrôle une capacité déjà connue. L’absence de la CS ou du badge masque la commande. Ce mécanisme ne change aucune attaque en combat.
- Pour Coupe, Force et Flash, les interactions Kanto vérifient les conditions, ignorent les œufs et nomment le premier équipier compétent. Après confirmation, `StartFieldMoveCutIn` lance [l’animation native](../aletheia/src/game/ov021/fld3d_ci.c) de ce Pokémon. L’animation terminée, Coupe libère la case de l’arbre. Force déplace le rocher avec `Q.walk`. Le jeu n’active une dalle ou une chute qu’après avoir contrôlé l’arrivée du rocher.
- Flash passe par la CT70 de Noir et le badge Roche. Le masque d’obscurité est levé dès le début de l’animation pour laisser voir le Pokémon. Les deux étages partagent le même état tant que le joueur reste dans la Grotte.
- Surf conserve le dialogue, l’animation et le déplacement natifs sur les rives navigables. La CS03 et le badge Âme restent nécessaires.
- Vol ouvre la même carte native que dans Unys depuis le menu d’équipe. Kanto fournit [le fond et les repères de Kenon](../maps/README.md), les descriptions et les arrivées. Le jeu gère le curseur, la sélection, le zoom, le retour, la confirmation et les animations de départ et d’arrivée. Si les ressources régionales manquent, le mod propose une liste de secours.

## Vérification des capacités

- `moves.canUseFieldMove` vérifie le badge et la machine pour chaque capacité gérée par Kanto. Le moteur conserve sa décision dans les zones sans règle.
- `moves.user` applique cette règle avant de chercher un Pokémon hors Œuf qui connaît la capacité. Le menu de secours de Vol revérifie le membre choisi.
- Les limites de la carte sont communes à [Kenon et Eidos](../maps/region-limits.json). Le champ `native` désigne la carte de la cartouche. Chaque région déclare les zones dont elle est propriétaire.

## Carte Dresseur et badges

- Le [registre de Kanto](../mods/kanto/region.lua) associe les zones de Kenon au Pokédex, aux badges, aux autorisations de terrain et aux destinations de Vol.
- La carte Dresseur ouvre le boîtier de la région du joueur. Les portraits des champions passent en couleur à l’obtention de leur badge. Kanto utilise les bustes VS du mod. Unys lit les portraits du boîtier de la version du jeu chargée.
- Avec plusieurs régions accessibles, L et R font défiler les boîtiers. Le choix reste local à la carte Dresseur. Il ne modifie ni les droits de Vol ni les badges utilisés sur le terrain.
- Le [test en écran unique](../eidos/tests/kanto_card.py) compare le contenu du boîtier avant et après chaque changement. L’option `--second-region` ajoute Unys dans une copie temporaire. Le test standard garde Kanto seule.

## Voyages entre régions

- Le scénario enregistre uniquement Kanto. Aucun trajet ni changement de zone ne débloque Unys. Les touches L et R ne changent donc pas de région.
- Le moteur conserve le [registre multirégion](../eidos/docs/lua-quests.md). Le pilote Eidos injecte une deuxième région dans une copie temporaire du mod pour vérifier les vols dans les deux sens.
- Les vidéos suivantes illustrent le moteur avec des régions de test. Elles ne représentent pas la progression du scénario.
- Quand le changement de région est permis, le nom de la région apparaît entre L et R. L’indicateur utilise la police de la carte. Il se trouve dans l’en-tête en [écran unique](../build-atlas/carte/regions-lr/one.mp4) et près du zoom en [double écran](../build-atlas/carte/regions-lr/cross.mp4). Les deux essais partent de Bourg Palette avec Renouet déjà débloquée sur une copie de la démo.
- [Aller-retour dans Eidos](../build-atlas/carte/regions/round.mp4) avec transfert de test de Bourg Palette vers Renouet, puis deux vols dans la même partie. [Départ verrouillé](../build-atlas/carte/regions/locked.mp4), [consultation depuis le Sac](../build-atlas/carte/regions/bag.mp4), [blocage temporaire](../build-atlas/carte/regions/policy.mp4) et [troisième région de test](../build-atlas/carte/regions/third.mp4) complètent le contrôle. La troisième carte réutilise le fond de Kanto et un repère de la Ligue. Les captures sont muettes et à vitesse réelle sur une copie de la démo avec équipe, badge et CS préparés.

## Destinations de Vol

Le champ `flyTowns` conserve un bit stable par destination. Bourg Palette est disponible dès le départ. Entrer dans une ville débloque sa destination. La ville actuelle reste consultable mais ne peut pas servir de destination. Les cartes des intérieurs, du Parc Safari, des grottes et des îles Sevii ne déclenchent pas ce sélecteur. Les coordonnées de matrice placent le joueur une case au sud de la maison, du Centre Pokémon ou de la Ligue. Vérifier [les origines](../maps/zones.json) et les portes des [plans](../maps/plans) avant de déplacer une arrivée.

## Vérifications

- [Le parcours de sauvegarde](../eidos/tests/kanto_journey.py) utilise deux lancements en écran unique sur le même profil temporaire. Après le duel contre Calvin, le test attribue le badge Foudre et déclenche la sauvegarde du Panthéon. À la relance, il vérifie le duel, le badge et les visites, puis utilise Vol jusqu’au Plateau Indigo.

- Le retour au terrain après l’animation est limité à 600 contrôles. En cas d’échec, le script abandonne le déplacement ou la modification d’obstacle. [Le test Lua](../mods/kanto/tests/field_moves.lua) maintient volontairement le terrain indisponible. [Coupe devant l’arène de Carmin](../build-atlas/vague-dette/scenes/cut.mp4) montre la réussite en écran unique, sans son et à vitesse réelle. Le badge Cascade, la CS01 et le Pokémon connaissant Coupe sont préparés sur une copie de la démo.

- En écran unique, [Kanto seule](../build-atlas/vague-regions/audit/kanto.mp4) conserve le même boîtier après R. Le [test à deux régions](../build-atlas/vague-regions/audit/carte.mp4) injecte Unys dans une copie du mod et vérifie le retour au boîtier initial avec L.
- Le [test du badge Foudre et de Vol](../build-atlas/vague-regions/audit/vol.mp4) demande deux fois le même badge puis recharge le registre. Il vérifie que Roucarnage peut utiliser Vol, que Surf reste masqué et que le joueur arrive au Plateau Indigo. La copie de la démo contient la CS02 et les onze destinations visitées. Les trois captures sont muettes et à vitesse réelle.

- `lua mods/kanto/tests/field_moves.lua` vérifie les cinq autorisations sur les trois points d’entrée, les œufs, l’attente de l’animation, le refus et l’annulation de Vol, puis le choix du bon équipier. Les tests de la Grotte, de la Route Victoire, des Îles Écume, du Safari et de Carmin couvrent les effets propres aux cartes.
- Le [pilote Eidos](../eidos/tests/kanto_pilot.py) vérifie que Roucarnage peut utiliser Vol et ne voit pas Surf sans autorisation. Depuis Bourg Palette, il sélectionne deux fois le Plateau Indigo en (62, 83) et vérifie l’arrivée en (16, 12) dans la zone 754.
- [Carte et Vol dans Eidos](../build-atlas/carte/vol/kanto.mp4) montre le vol vers la Ligue, le zoom, le retour, le refus pour une ville non visitée, le vol vers Jadielle et la carte depuis le Sac. Les essais utilisent une copie de la démo avec équipe, badge, CS et visites préparés. La vidéo est muette, à vitesse réelle.

### Archives avant l’intégration de la carte native

- [Les cinq capacités](../build-atlas/vague-tech/cs/capacites.mp4) ont été filmées dans Eidos sur une copie de la démo. L’équipe, les CS et les badges ont été préparés pour chaque essai. Les onze destinations sont déclarées visitées pour l’essai de Vol. Les captures sont muettes et à vitesse réelle. [Surf depuis le menu d’équipe](../build-atlas/vague-tech/cs/surfmenu.mp4) complète le test de la rive.
- [Contrôles complémentaires](../build-atlas/vague-tech/cs/verifications.mp4) avec la dernière destination, l’annulation, le refus sans badge, les deux autres types de rocher et les onze cases testées par arrivée directe. Les trajets complets depuis le menu ont été filmés pour Jadielle et le Plateau Indigo. Les autres villes ont fait l’objet d’un contrôle de position. Les autres arbres et rives n’ont pas tous été filmés.
