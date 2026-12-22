# From prologue to final duel

## New part

In [mod Kanto](../mods/kanto/intro.lua), the player takes control directly in his room. The Potion remains available in the PC. Oak intervenes on Route 1. The rival is called Blue by default and the existing saves retain the chosen name.

### Reference Red and Blue

In `engine/movie/oak_speech/oak_speech.asm`, `OakSpeech` initializes the data and deposits a Potion in the PC. It is a separate donation from the sample of [Route 1](route-1.md). Routines `ChoosePlayerName` and `ChooseRivalName` of `engine/movie/oak_speech/oak_speech2.asm` manage the proposed names and the input.

- English in `data/text/text_2.asm` — [`_OakSpeechText1`](maps/text_2.md#oakspeechtext1), [`_IntroducePlayerText`](maps/text_2.md#introduceplayertext), [`_YourNameIsText`](maps/text_2.md#yournameistext), [`_IntroduceRivalText`](maps/text_2.md#introducerivaltext), [`_HisNameIsText`](maps/text_2.md#hisnameistext).
- Transition to [Pallet Town](pallet-town.md) — `scripts/RedsHouse2F.asm` → `RedsHouse2FDefaultScript`The player starts upstairs, turned upwards.
- Gen V — control separately check new part and cover. No new object must appear in the PC when reloading.

## The eight possible meetings

Read each block of `data/trainers/parties.asm` from 1. The game selects the variant via `wRivalStarter`. The encounter number alone is not enough. The player can miss the first fight of Route 22.

| Location | Script Gen I | Block and team lines | Level of the rival's initial partner |
| --- | --- | --- | --- |
| [Laboratory](pallet-town.md) | `scripts/OaksLab.asm` | `Rival1Data` 1–3 | 5 |
| [Route 22 optional](route-22-early.md) | `scripts/Route22.asm` | `Rival1Data` 4–6 | 8 |
| [Cerulean City](cerulean.md) | `scripts/CeruleanCity.asm` | `Rival1Data` 7–9 | 17 |
| [S.S. Anne](vermilion.md) | `scripts/SSAnne2F.asm` | `Rival2Data` 1–3 | 20 |
| [Pokémon Tower](lavender.md) | `scripts/PokemonTower2F.asm` | `Rival2Data` 4–6 | 25 |
| [Silph](saffron.md) | `scripts/SilphCo7F.asm` | `Rival2Data` 7–9 | 40 |
| [Route 22 before the League](victory-road.md) | `scripts/Route22.asm` | `Rival2Data` 10–12 | 53 |
| [Master](league.md) | `scripts/ChampionsRoom.asm` | `Rival3Data` 1–3 | 65 |

In each group of three, take the line according to rival **'s partner **. Constants are defined in `constants/pokemon_constants.asm`.

| Player choice | Choice of the rival | Group line |
| --- | --- | --- |
| Charmander | Squirt, `STARTER2` | 1 |
| Squirt | Bulbasaur, `STARTER3` | 2 |
| Bulbasaur | Charmander, `STARTER1` | 3 |

## Musique des huit duels

[Le thème de rencontre de Blue](../mods/kanto/rival_music.lua) démarre à sa première réplique, y compris si une ancienne sauvegarde lui donne un autre nom. La séquence 1087 de Pokémon Noir (`SEQ_BGM_E_RIVAL`) laisse place à la musique native du combat. Au retour, le script rétablit la piste précédente uniquement si le joueur se trouve encore sur la même carte.

[Enregistrement des huit scènes dans Eidos](../build-atlas/rival/blue.mp4). Les tests utilisent des copies de sauvegarde avec un Pokémon à 1 PV et une arrivée directe sur chaque carte. Les tests Lua couvrent aussi les victoires et les anciennes sauvegardes.

## Gen V backup risk

[starter.lua](../mods/kanto/starter.lua) calculates the opposing choice from `starterChoice1g`. The Q1 format of [main.lua](../mods/kanto/main.lua) keeps this choice regardless of the first duel and package. The [backup tests](../mods/kanto/tests/parcel.lua) cover the three four-step choices.

The old values `done`, `waiting`, `carrying` and `delivered` no longer contain the choice. The migration keeps the progression and leaves this field unknown. At [Cerulean City Bridge](../mods/kanto/cerulean.lua), the rival then asks which Pokémon the player chose in Pallet Town. The script records the answer before the fight, even if this Pokémon left the team.

## Headband VS

The [Blue bandeau](sprites/compat-battle.md) appears in the laboratory, at the Cerulean City Bridge and aboard the S.S. Anne. Its name is fixed in Black's texts. If a backup contains another name, the game uses an ordinary introduction to keep that name during the duel. The three introductions with Blue were checked in Eidos.

## Gen I reference sheets

[English prologue](maps/text_2.md#oakspeechtext1) · [Laboratory](maps/OaksLab.md) · [Route 22](maps/Route22.md) · [Cerulean City](maps/CeruleanCity.md) · [S.S. Anne](maps/SSAnne2F.md) · [Tower](maps/PokemonTower2F.md) · [Silph](maps/SilphCo7F.md) · [Master](maps/ChampionsRoom.md)
