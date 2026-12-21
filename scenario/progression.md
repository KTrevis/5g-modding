# Progression de Kanto

[Inventaire des sprites de terrain et de combat](sprites/README.md) · [Correspondances HGSS par placement](sprites/hgss.csv)

Les fiches suivent Rouge et Bleu, de la nouvelle partie à la Caverne Azurée. L'ordre proposé sert à lire le parcours. Les badges du milieu du jeu et les détours peuvent se faire dans un autre ordre. Chaque fiche distingue les événements 1G des contrôles à effectuer en 5G. Les notes sont en français. Les [223 fiches de carte](cartes/README.md) contiennent les dialogues anglais. Les identifiants cliquables mènent aux répliques et à leurs variantes. Voir aussi les [interactions partagées](interactions-partagees.md) et les [choix de dialogue](cartes/choix.md).

## Vérification de fidélité à Rouge et Bleu

- [Montage Eidos de 3 min 36](../build-atlas/fidelite/Kanto.mp4). Les prises sont muettes, à vitesse normale. Le montage coupe des tours de combat et les interactions répétées. Les liens ci-dessous ouvrent les prises locales complètes.
- [PC](../build-atlas/fidelite/pc/pc.mp4), [Chen](../build-atlas/fidelite/chen/chen.mp4) et [Aspicot](../build-atlas/fidelite/aspicot/aspicot.mp4). Le PC mémorise les Potions déposées et retirées. La première Potion reste disponible sur les anciennes sauvegardes qui ne l’ont pas retirée. Le vieil homme montre la capture sur la carte avec ses propres ressources.
- [Première cabine de l’Océane](../build-atlas/fidelite/cabine/cabine.mp4), [Coupe](../build-atlas/fidelite/coupe/coupe.mp4), [spectre sans Scope](../build-atlas/fidelite/fantome/fantome.mp4) et [Force](../build-atlas/fidelite/force/force.mp4). Les quinze autres combats du navire ont été simulés en Lua. Les seize placements ont été vérifiés dans Eidos.
- Journaux du Manoir du [5 juillet](../build-atlas/fidelite/journal/journal.mp4), du [10 juillet](../build-atlas/fidelite/journal2/journal2.mp4), du [6 février](../build-atlas/fidelite/journal3/journal3.mp4) et du [1er septembre](../build-atlas/fidelite/journal4/journal4.mp4). Ils relient la découverte de Mew en Guyana à la perte de contrôle de Mewtwo.
- [Giovanni](../build-atlas/fidelite/boss/boss.mp4) explique son projet de reconstruction de la Team Rocket. Après la CT, lui reparler pour assister à sa dissolution et à son départ. [Blue et Chen](../build-atlas/fidelite/champion/champion.mp4) rétablissent le rôle de la confiance et de l’affection envers les Pokémon. Les dialogues anglais restent adaptés.
- La fuite retire [Électhor](../build-atlas/fidelite/electhor/electhor.mp4), [Artikodin](../build-atlas/fidelite/artikodin/artikodin.mp4), [Sulfura](../build-atlas/fidelite/sulfura/sulfura.mp4) et [Mewtwo](../build-atlas/fidelite/mewtwo/mewtwo.mp4). Les simulations contrôlent la persistance.
- Chaque prise utilise une copie de la sauvegarde de démonstration et un départ par téléportation. Le partenaire de test est Mewtwo niveau 100. Le choix du starter est Bulbizarre. Les badges, la victoire facultative de la Route 22, l’étape 5 de la Ligue et le titre sont préparés selon la scène. Les prises ne constituent pas une partie continue.

## Parcours de lecture

| Étape | Fiches | Condition ou conséquence à suivre |
| --- | --- | --- |
| 1 · Départ | [Prologue et rival](rival.md) → [Bourg Palette](bourg-palette.md) | Noms, choix du starter et premier duel. Conserver le choix pour les rencontres suivantes. |
| 2 · Colis | [Route 1](route-1.md) → [Jadielle](jadielle.md) → [Laboratoire](bourg-palette.md#livraison) | Le Pokédex libère le passage nord. La Carte reste facultative. |
| 3 · Premier badge | [Route 22 facultative](route-22-debut.md) → [Route 2, Forêt de Jade et Argenta](argenta.md) | La victoire contre Pierre ferme la première fenêtre du rival à l'ouest. |
| 4 · Fossile | [Routes 3 et 4, Mont Sélénite](mont-selenite.md) | Le choix du fossile détermine la restauration possible au laboratoire de Cramois’Île. |
| 5 · Billet | [Azuria](azuria.md) ↔ [Routes 24 et 25, Léo](cap-azuria.md) | Récupérer le billet pour déplacer le garde. L'arène d'Ondine est indépendante de cette scène. |
| 6 · Coupe | [Routes 5 et 6](passages.md) → [Carmin et Océane](carmin.md) | Le billet permet d'embarquer. Obtenir Coupe avant le départ du navire. |
| 7 · Est | [Route 11, Cave Taupiqueur, Routes 9 et 10](grotte.md) | Détour possible pour Flash. Traverser la Grotte vers Lavanville. Revenir avec Surf pour la Centrale. |
| 8 · Repaire | [Routes 8 et 7](passages.md) → [Céladopole](celadopole.md) | Le souterrain contourne Safrania. La victoire au repaire permet de récupérer le Scope Sylphe. |
| 9 · Tour | [Lavanville et M. Fuji](lavanville.md) | Le sauvetage déplace le garde de la Sylphe. Récupérer séparément la Poké Flûte. |
| 10 · Occupation | [Gardes](passages.md) → [Safrania, dojo et Sylphe](safrania.md) | La boisson ouvre la ville. La libération de la Sylphe ouvre l'arène. Le dojo est facultatif. |
| 11 · Sud | [Routes 12 à 18](routes-12-18.md) → [Parmanie et Parc Safari](parmanie.md) | Réveiller un Ronflex pour passer par l'est ou l'ouest. Obtenir Surf et rapporter la Dent d'Or pour Force. |
| 12 · Île | [Routes 19 et 20, îles Écume](iles-ecume.md) ou [Route 21 et Cramois’Île](cramois-ile.md) | Les deux accès convergent. La Clé Secrète du [Manoir](manoir.md) ouvre l’[arène d’Auguste](arene-cramois.md). |
| 13 · Huitième badge | [Retour à Jadielle, Routes 22 et 23, Route Victoire](route-victoire.md) | Réunir les sept autres badges, battre le dernier champion d'arène puis franchir les contrôles. |
| 14 · Ligue | [Plateau Indigo et Panthéon](ligue.md) | Enchaîner le Conseil et le Maître. L'enregistrement de la victoire libère l'accès à la caverne. |
| 15 · Objectifs facultatifs | [Caverne Azurée et diplôme](apres-ligue.md) | La caverne exige la victoire à la Ligue. Le diplôme dépend uniquement des espèces obtenues. |

## Capacités hors combat

Dans `engine/menus/start_sub_menus.asm`, le badge autorise l'utilisation. Il faut aussi un Pokémon qui connaît la capacité. Le mod ne vérifie plus la présence de la CS dans le sac. Voir les [séquences et contrôles 5G](capacites-terrain.md).

| Capacité | Obtention | Badge |
| --- | --- | --- |
| Flash | [Assistant de la Route 2](grotte.md) | Roche · Argenta |
| Coupe | [Capitaine de l'Océane](carmin.md) | Cascade · Azuria |
| Vol | [Maison de la Route 16](routes-12-18.md) | Foudre · Carmin |
| Force | [Gardien de Parmanie](parmanie.md) | Prisme · Céladopole |
| Surf | [Maison Secrète du Safari](parmanie.md) | Âme · Parmanie |

## État du mod 5G

Consulter la [couverture de l’API Lua](audit-lua/README.md) et les [besoins par carte](audit-lua/cartes.md).

Voir l’[audit d’Eidos](audit-eidos.md) pour les capacités du SDK, les risques reproduits et les tests à fiabiliser.

Le [mod](../mods/kanto/main.lua) couvre les douze vagues jusqu’à la Caverne Azurée. Le journal suit le départ, le starter, le duel et le colis. Les [événements de Jadielle](../mods/kanto/viridian.lua), de la [Forêt de Jade](../mods/kanto/forest.lua) et d’[Argenta](../mods/kanto/pewter.lua) enregistrent aussi leurs propres indicateurs. Les dialogues sont en anglais. Le nom du joueur vient de la 5G.

- Le PC permet de déposer et de retirer des Potions. Le vieil homme montre la capture d’Aspicot sur la carte. La boutique conserve le catalogue 5G.
- Le [choix du starter](rival.md#risque-de-sauvegarde-5g) persiste avec les nouvelles sauvegardes. Si une ancienne partie ne contient plus ce choix, le jeu le demande avant le duel du pont.
- La CT34 de Kanto occupe le premier emplacement libre, TM96 dans le sac. L’objet 628 duplique la CT 361 sans modifier celle-ci. Le bit 101 de compatibilité autorise Patience pour les 145 espèces de Kanto compatibles en 1G. Chenipan, Chrysacier, Aspicot, Coconfort, Magicarpe et Métamorph restent exclus.
- Restent à vérifier en jeu les scènes complètes, les portraits des dresseurs, les retours après défaite et la reprise après sauvegarde. Le musée, Flash et l’échange de la Route 2 restent à traiter.

### Deuxième vague

- [Mont Sélénite](mont-selenite.md) — Les [routes 3 et 4 et la grotte](../mods/kanto/moon.lua) enregistrent les victoires, les ramassages, l’achat de Magicarpe et le fossile choisi.
- [Azuria](azuria.md) — Le [duel au pont, l’arène et le cambriolage](../mods/kanto/cerulean.lua) utilisent des états indépendants. Ondine peut remettre le badge avant ou après la rencontre avec Léo.
- [Cap d’Azuria](cap-azuria.md) — Le [pont, les routes 24 et 25 et Léo](../mods/kanto/cape.lua) mènent au billet. Seule sa remise déplace le garde devant la maison cambriolée.
- Les [objets](../mods/kanto/items.lua) 629 à 635 dupliquent des données natives. Le billet de l’Océane reprend le modèle 456. Les emplacements TM97 à TM102 enseignent respectivement Ultimapoing, Cyclone, Bulles d’O, Pistolet à O, Frappe Atlas et Cage Éclair. Les bits 102 à 107 reprennent les compatibilités des 151 espèces de Kanto. Tunnel utilise la CT28 native. Les objets d’origine restent intacts.
- Les essais Eidos couvrent des scènes séparées. La traversée intégrale à pied reste à vérifier. Pierre, Ondine et Major Bob ont chacun leur sprite de terrain, leur bandeau VS et leur portrait de combat. Les sbires utilisent les deux uniformes et portraits HGSS. Le recruteur du Pont Pépite garde sa tenue civile sur le pont et porte son uniforme en combat.

### Troisième vague

- [Passages](passages.md) — Les [Routes 5 et 6](../mods/kanto/passages.lua) donnent accès à la Pension, à l’échange de SPOT et au souterrain. Les quatre postes de Safrania partagent leur autorisation.
- [Océane](oceane.md) — Le [contrôle du billet](../mods/kanto/ship.lua) précède le duel du rival et la remise de Coupe. Le débarquement ferme le port si le capitaine a donné la CS01.
- [Carmin](carmin.md) — Le [pêcheur, le Fan Club et le magasin de cycles](../mods/kanto/harbor.lua) sont facultatifs. Le badge Cascade et un partenaire connaissant Coupe permettent de dégager la porte de l’arène. Les [deux verrous](../mods/kanto/vermilion.lua) donnent accès à Major Bob, au badge Foudre et à la CT24.
- Le bon de vélo 636 duplique les données du billet 629 et conserve son icône. Les objets natifs 420, 445, 450 et 351 servent à Coupe, à la canne, au vélo et à Tonnerre. Les objets d’origine restent intacts.
- Les contrôles Eidos couvrent des scènes séparées. La traversée continue de la Route 5 jusqu’au badge Foudre reste à vérifier.

### Quatrième vague

- [Détour par la Cave Taupiqueur](detour.md) — Depuis Carmin, les assistants des Routes 2 et 11 vérifient respectivement 10 et 30 espèces obtenues. Flash et le Cherch’Objet restent facultatifs.
- [Routes 9 et 10](routes-9-10.md) — Coupe ouvre le chemin depuis Azuria. La CT30 Téléport utilise le nouvel objet 637, une copie de la CT29 native. Le mod lui attribue la machine interne 103 et la capacité 100. Les espèces de Kanto compatibles avec la CT29 peuvent l’apprendre.
- [Traversée de la Grotte](traversee-grotte.md) — Les deux étages partagent leur éclairage jusqu’à la sortie vers la Route 10. Le chemin continue au sud vers Lavanville.
- [Centrale](grotte.md#centrale-facultative) — Le détour par la rivière attend Surf. Les rencontres de la Centrale ne conditionnent pas la suite.

### Cinquième vague

- [Routes 8 et 7](routes-8-7.md) — Depuis Lavanville, le souterrain est-ouest permet d’atteindre Céladopole sans avoir ouvert les postes de Safrania. Les deux arbustes de la Route 8 ne bloquent que l’accès aux herbes.
- [Céladopole](celadopole.md#cinquième-vague-dans-eidos) — Les boissons du magasin peuvent servir aux gardes ou à trois échanges sur le toit. La résidence, le restaurant et le don de Riposte restent indépendants.
- [Arène](arene-celadopole.md) — Coupe donne accès aux sept dresseuses et à Erika. Le badge Prisme et la CT21 ne sont pas nécessaires pour explorer le repaire.
- [Casino et repaire](repaire.md) — Le garde de l’affiche, la clé de l’ascenseur et les deux gardes du bureau précèdent le duel contre Giovanni. Après le duel, il faut encore ramasser le Scope Sylphe. La suite à Lavanville peut vérifier l’objet 639.

### Sixième vague

- [Entrée de la Tour](tour-entree.md) — Blue peut être affronté avant Céladopole. Les trois équipes de cinq Pokémon dépendent du starter.
- [Étages 3F à 6F](tour-etages.md) — Treize exorcistes, huit objets et quatre cases de soin au 5F.
- [Spectres et escalier](lavanville.md#sixième-vague-dans-eidos) — Le Scope Sylphe du repaire révèle Ossatueur. Seule la victoire libère le passage.
- [M. Fuji](tour-fuji.md) — Après les trois sbires, le retour au refuge déplace le garde de la Sylphe. Reparler à M. Fuji donne la Poké Flûte (644). La flûte servira sur les routes 12 et 16.

### Septième vague

- [Safrania et dojo](ville-safrania.md) — Le dojo et le don de M. Psy sont accessibles pendant l’occupation. Le choix de Kicklee ou de Tygnon est définitif après un don réussi.
- [Sylphe](sylphe.md) — Le sauvetage de M. Fuji ouvre les quatre accès. La Carte Magnétique du 5F ouvre les contrôles des étages. Le trajet vers la présidence passe par deux dalles, au 3F puis au 7F.
- [Blue et Giovanni](safrania.md#septième-vague-dans-eidos) — Le duel du 7F donne accès à la dernière aile. La victoire au 11F libère la ville. Lokhlass et la Master Ball sont deux dons distincts.
- [Arène de Safrania](arene-safrania.md) — Les téléporteurs conduisent à Morgane, au Badge Marais et à la CT46. La Copieuse échange une Poké Poupée contre la CT31.

### Huitième vague

- [Ronflex](routes-12-18.md) ouvre indépendamment les deux chemins. La Poké Flûte vient de M. Fuji.
- [Pontons](pontons.md) et [Piste Cyclable](piste.md) relient les routes 12 à 18 à Parmanie. Seule la piste exige la bicyclette.
- [Parmanie](parmanie.md) donne accès à la Super Canne, aux six dresseurs du labyrinthe, à Koga, au Badge Âme et à la CT06.
- [Parc Safari](safari.md) permet d’obtenir Surf dans la Maison Secrète et de rapporter la Dent d’Or au gardien pour Force. Le parc et l’arène sont indépendants.

### Neuvième vague

- La [Route 21](cramois-ile.md) relie Bourg Palette à Cramois’Île. L’autre accès passe par les [routes 19 et 20 et les îles Écume](iles-ecume.md) depuis Parmanie.
- Sur l’île, la porte 3 mène au [Manoir](manoir.md). Les statues et les chutes permettent d’atteindre la Clé Secrète au sous-sol. La restauration des fossiles au laboratoire est facultative.
- La porte 4 mène à [l’arène d’Auguste](arene-cramois.md). Le contrôle porte sur la présence de la clé dans le sac. Les six quiz précèdent le combat pour le Badge Volcan et la CT38.

### Dixième vague

- Le parcours du [huitième badge](route-victoire.md) relie [l’arène de Jadielle](arene-jadielle.md) à la [Route 22](route-22.md). Le duel facultatif avant Pierre partage ce chemin avec le retour après le Badge Terre.
- Le poste contrôle le Badge Roche. La [Route 23](route-23.md) contrôle les sept autres badges et impose une traversée avec Surf.
- Les deux secteurs de la Route 23 communiquent par les [trois étages de la Route Victoire](victoire-etages.md). La porte sud rejoint le RDC et la porte nord rejoint le premier étage.

### Onzième vague

- Les huit plans de la [Ligue](ligue.md) occupent les zones 754 à 761. Le [Plateau Indigo et son hall](plateau-indigo.md) relient la Route 23 au Conseil. Le joueur peut se soigner et faire ses achats avant de présenter ses huit badges.
- Les quatre salles du [Conseil](conseil.md) se traversent dans l’ordre. Une défaite ramène au hall. Une sauvegarde intermédiaire permet de reprendre devant le prochain adversaire.
- Le [duel contre le Maître](maitre.md) adapte l’équipe de Blue au starter. Après la victoire, Chen accompagne le joueur jusqu’au Panthéon.
- Au [Panthéon](pantheon.md), la sauvegarde confirmée valide le titre permanent. La reprise ramène le joueur devant sa maison à Bourg Palette.

### Douzième vague

- La [Caverne Azurée](caverne-azuree.md) ouvre après la sauvegarde du titre de Maître. Surf relie la Route 24 à Azuria puis donne accès aux galeries et à l’îlot du sous-sol.

Pour chaque raccord, comparer les origines de matrice avant et après compilation. Un déplacement de la matrice 255 change aussi les coordonnées absolues utilisées par les scènes du début. Rejouer les tests des deux côtés de chaque liaison.

## Références locales

Le skill personnel `$kanto-scenario` utilise deux clones partagés entre les worktrees sous `~/.local/share/5g-modding/references/`. Tous les chemins ASM des fiches partent de pokered. Les chemins de cartes JSON 3G partent de pokefirered.

| Dossier | Usage | Révision de référence |
| --- | --- | --- |
| [pokered](https://github.com/pret/pokered/tree/1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7) | Scénario et textes anglais de Rouge/Bleu | `1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7` |
| [pokefirered](https://github.com/pret/pokefirered/tree/ce6406d8c2eaf46d543c8a2606de0c3cb1951982) | Géographie de Rouge Feu/Vert Feuille | `ce6406d8c2eaf46d543c8a2606de0c3cb1951982` |

Pour réinstaller une référence absente, remplacer les deux valeurs par celles du tableau. Vérifier le résultat avant de comparer les fiches. Ne pas écraser un clone existant.

```sh
repo=pokered
revision=1982c0c7c5fee5ce28c6e3406cca1f4dc6b2b9c7
dest="$HOME/.local/share/5g-modding/references/$repo"
git clone --filter=blob:none --no-checkout "https://github.com/pret/$repo.git" "$dest" &&
  git -C "$dest" checkout --detach "$revision"
git -C "$dest" rev-parse HEAD
```

## Vérification

Depuis la racine, lancer les simulations avec `for test in mods/kanto/tests/*.lua; do lua "$test" || break; done`. Elles simulent les services du moteur.

Le [test de bureau](../eidos/tests/kanto_pilot.py) prend les arguments `--game`, `--save` et `--data`. Il utilise une copie de la sauvegarde de démo en zone 391. Il contrôle les objets 628 à 636 dans le sac, Patience sur Bulbizarre et les six nouvelles CT sur Mew. Magicarpe ne peut apprendre aucune des sept CT. Il vérifie aussi la continuité de l’escorte de Chen sur les deux voies. Il place ensuite le joueur devant le vendeur de la Route 1, vérifie le don unique de Potion et contrôle la présence de 14 acteurs sur cinq cartes. Les téléportations de cet essai ne valident pas les trajets à pied entre les zones.
