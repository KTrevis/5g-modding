# Du prologue au dernier duel

## Nouvelle partie

Dans le [mod Kanto](../mods/kanto/intro.lua), le joueur prend directement le contrôle dans sa chambre. La Potion reste disponible dans le PC. Chen intervient sur la Route 1. Le rival s’appelle Blue par défaut et les sauvegardes existantes conservent le nom choisi.

### Référence Rouge et Bleu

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

[starter.lua](../mods/kanto/starter.lua) calcule le choix adverse à partir de `starterChoice1g`. Le format Q1 de [main.lua](../mods/kanto/main.lua) conserve ce choix indépendamment du premier duel et du colis. Les [tests de sauvegarde](../mods/kanto/tests/parcel.lua) couvrent les trois choix à quatre étapes.

Les anciennes valeurs `done`, `waiting`, `carrying` et `delivered` ne contiennent plus le choix. La migration conserve la progression et laisse ce champ inconnu. Au [pont d’Azuria](../mods/kanto/cerulean.lua), le rival demande alors quel Pokémon le joueur a choisi à Bourg Palette. Le script enregistre la réponse avant le combat, même si ce Pokémon a quitté l’équipe.

## Bandeau VS

Le [bandeau de Blue](sprites/compat-combat.md) apparaît au laboratoire, au pont d’Azuria et à bord de l’Océane. Son nom est fixe dans les textes de Noir. Si une sauvegarde contient un autre nom, le jeu utilise une introduction ordinaire pour conserver ce nom pendant le duel. Les trois introductions avec Blue ont été contrôlées dans Eidos.

## Fiches de référence 1G

[Prologue anglais](cartes/text_2.md#oakspeechtext1) · [Laboratoire](cartes/OaksLab.md) · [Route 22](cartes/Route22.md) · [Azuria](cartes/CeruleanCity.md) · [Océane](cartes/SSAnne2F.md) · [Tour](cartes/PokemonTower2F.md) · [Sylphe](cartes/SilphCo7F.md) · [Maître](cartes/ChampionsRoom.md)
