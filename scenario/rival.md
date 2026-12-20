# Du prologue au dernier duel

## Nouvelle partie

Dans `engine/movie/oak_speech/oak_speech.asm`, `OakSpeech` initialise les données et dépose une Potion dans le PC. C'est un don distinct de l'échantillon de la [Route 1](route-1.md). Les routines `ChoosePlayerName` et `ChooseRivalName` de `engine/movie/oak_speech/oak_speech2.asm` gèrent les noms proposés et la saisie.

- Anglais dans `data/text/text_2.asm` — [`_OakSpeechText1`](cartes/text_2.md#oakspeechtext1), [`_IntroducePlayerText`](cartes/text_2.md#introduceplayertext), [`_YourNameIsText`](cartes/text_2.md#yournameistext), [`_IntroduceRivalText`](cartes/text_2.md#introducerivaltext), [`_HisNameIsText`](cartes/text_2.md#hisnameistext).
- Transition vers [Bourg Palette](bourg-palette.md) — `scripts/RedsHouse2F.asm` → `RedsHouse2FDefaultScript`. Le joueur commence à l'étage, tourné vers le haut.
- Contrôle 5G — vérifier séparément nouvelle partie et reprise. Aucun nouvel objet ne doit apparaître dans le PC au rechargement.

## Les huit rencontres possibles

Lire chaque bloc de `data/trainers/parties.asm` à partir de 1. Le jeu sélectionne la variante via `wRivalStarter`. Le numéro de rencontre seul ne suffit pas. Le joueur peut manquer le premier combat de la Route 22.

| Lieu | Script 1G | Bloc et lignes d'équipe | Niveau du partenaire initial du rival |
| --- | --- | --- | --- |
| [Laboratoire](bourg-palette.md) | `scripts/OaksLab.asm` | `Rival1Data` 1–3 | 5 |
| [Route 22 facultative](route-22-debut.md) | `scripts/Route22.asm` | `Rival1Data` 4–6 | 8 |
| [Azuria](azuria.md) | `scripts/CeruleanCity.asm` | `Rival1Data` 7–9 | 17 |
| [Océane](carmin.md) | `scripts/SSAnne2F.asm` | `Rival2Data` 1–3 | 20 |
| [Tour Pokémon](lavanville.md) | `scripts/PokemonTower2F.asm` | `Rival2Data` 4–6 | 25 |
| [Sylphe](safrania.md) | `scripts/SilphCo7F.asm` | `Rival2Data` 7–9 | 40 |
| [Route 22 avant la Ligue](route-victoire.md) | `scripts/Route22.asm` | `Rival2Data` 10–12 | 53 |
| [Maître](ligue.md) | `scripts/ChampionsRoom.asm` | `Rival3Data` 1–3 | 65 |

Dans chaque groupe de trois, prendre la ligne selon le partenaire **du rival**. Les constantes sont définies dans `constants/pokemon_constants.asm`.

| Choix du joueur | Choix du rival | Ligne du groupe |
| --- | --- | --- |
| Charmander | Squirtle, `STARTER2` | 1 |
| Squirtle | Bulbasaur, `STARTER3` | 2 |
| Bulbasaur | Charmander, `STARTER1` | 3 |

## Risque de sauvegarde 5G

[starter.lua](../mods/kanto/starter.lua) calcule le choix adverse à partir de `starterChoice1g`. Dans [main.lua](../mods/kanto/main.lua), la valeur numérique cède sa place à `done`, `carrying` ou `delivered`. Au chargement, `tonumber(lab)` renvoie alors `nil`. Le premier duel reste validé mais ce champ ne permet plus de choisir l'équipe suivante.

Avant le deuxième duel, prévoir une sauvegarde qui conserve le choix indépendamment de la progression. Définir comment traiter les anciennes sauvegardes sans choix connu. Tester les trois variantes après redémarrage, avec et sans duel facultatif, même si le partenaire a quitté l'équipe.

## Fiches de référence 1G

[Prologue anglais](cartes/text_2.md#oakspeechtext1) · [Laboratoire](cartes/OaksLab.md) · [Route 22](cartes/Route22.md) · [Azuria](cartes/CeruleanCity.md) · [Océane](cartes/SSAnne2F.md) · [Tour](cartes/PokemonTower2F.md) · [Sylphe](cartes/SilphCo7F.md) · [Maître](cartes/ChampionsRoom.md)
