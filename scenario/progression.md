# Progression de Kanto

[Inventaire des sprites de terrain et de combat](sprites/README.md) · [Correspondances HGSS par placement](sprites/hgss.csv)

Les fiches suivent Rouge et Bleu, de la nouvelle partie à la Caverne Azurée. L'ordre proposé sert à lire le parcours. Les badges du milieu du jeu et les détours peuvent se faire dans un autre ordre. Chaque fiche distingue les événements 1G des contrôles à effectuer en 5G. Les notes sont en français. Les [223 fiches de carte](cartes/README.md) contiennent les dialogues anglais. Les identifiants cliquables mènent aux répliques et à leurs variantes. Voir aussi les [interactions partagées](interactions-partagees.md) et les [choix de dialogue](cartes/choix.md).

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
| 12 · Île | [Routes 19 et 20, îles Écume](iles-ecume.md) ou [Route 21 et Cramois’Île](cramois-ile.md) | Les deux accès convergent. La Clé Secrète du Manoir ouvre l'arène. |
| 13 · Huitième badge | [Retour à Jadielle, Routes 22 et 23, Route Victoire](route-victoire.md) | Réunir les sept autres badges, battre le dernier champion d'arène puis franchir les contrôles. |
| 14 · Ligue | [Plateau Indigo et Panthéon](ligue.md) | Enchaîner le Conseil et le Maître. L'enregistrement de la victoire libère l'accès à la caverne. |
| 15 · Objectifs facultatifs | [Caverne Azurée et diplôme](apres-ligue.md) | La caverne exige la victoire à la Ligue. Le diplôme dépend uniquement des espèces obtenues. |

## Capacités hors combat

Dans `engine/menus/start_sub_menus.asm`, le badge autorise l'utilisation. Il faut aussi un Pokémon qui connaît la capacité.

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

[main.lua](../mods/kanto/main.lua) charge [intro](../mods/kanto/intro.lua), [starter](../mods/kanto/starter.lua), [blue](../mods/kanto/blue.lua) et [parcel](../mods/kanto/parcel.lua). Les scripts existants contiennent encore du français. Les fiches décrivent aussi des scènes absentes du mod. Elles ne valident pas leur fonctionnement en jeu.

Avant d'ajouter un duel ultérieur, traiter la [perte du choix du starter au rechargement](rival.md#risque-de-sauvegarde-5g). Vérifier les accès dans les [plans locaux](../maps/README.md), en particulier la sortie ouest de Jadielle et les portes de la Sylphe.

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

Depuis la racine, `lua mods/kanto/tests/parcel.lua` exécute les [tests simulés](../mods/kanto/tests/parcel.lua). Les contrôles en jeu indiqués dans les fiches restent à faire.
