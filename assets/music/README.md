# Kanto music

[Map assignments](maps.csv) use the **HeartGold** sequence ID. Look it up in
[the catalog](hgss.csv) for the original symbol, bank, ordered wave archives
and playback settings. The local library (`mods/kanto/wb_sound_data.sdat/hgss`)
contains the full BGM block (1000–1361), including jingles, GB Sounds,
test sequences, silence and technical markers. Each file uses
its original numeric ID. To extract again with ndspy 4.2 installed, run
`python3 assets/music/import_hgss.py path/to/HeartGold.zip` (Japanese IPKJ,
ZIP or NDS). Extraction updates the library, catalog and Oak’s lab files.

Only selected tracks load in game. In [sdat.txt](../../mods/kanto/wb_sound_data.sdat/sdat.txt),
`HG_1046` means HeartGold 1046, for example. Its **Black** ID is 2120,
counting sequence declarations from 2076. The casino and Oak's lab reuse
2102 and 2111. For a new track, append any missing waves and bank, preserving
wave order (700 is already OAKS_LAB_WAV), then append the sequence with
player 0. Put the Black ID in the plan's `music` field, add the HeartGold ID
to maps.csv and run `./scripts/maps/kenon-map sync`. Restart Eidos after audio changes.

## Assignment choices

The original day-theme assignments were documented from French map headers. Rebuilding the audio only requires IPKJ. Map numbers follow
[pret's map constants](https://github.com/pret/pokeheartgold/blob/master/include/constants/maps.h).
All four Black seasons use the same theme.

- Routes 2, 10 and 16 use their main HGSS map where the mod joins sections.
  Separate gates and houses can use the other section's theme. Route 17
  uses the cycling track. Route 23 extends Indigo Plateau.
- Oak's lab keeps its dedicated lab theme. Lavender Tower uses Lavender's
  theme like the House of Memories. Pokémon Mansion uses Burned Tower.
- Both day cares use Route 34. The ships use S.S. Aqua, the Rocket bases
  use Mahogany HQ, and the Safari Park uses the Safari field and house cues.
- Sevii has no direct HGSS region. Shared facilities use their counterparts.
  Icefall Cave uses Ice Path, Tanoby uses the Ruins of Alph, and Trainer
  Tower uses Battle Tower. Other island maps retain their template music.

## Professor Oak on Route 1

The [intro script](../../mods/kanto/zones/pallet/intro.lua) plays HeartGold's Professor Oak
theme (1067) at sequence 2093. Pallet Town resumes at the boundary (2120).
Sequences 2076–2092 use field silence (1001) to keep later IDs stable.

## Professor Oak's Lab

[Oak's lab](../../maps/plans/oaks-lab.json) uses sequence 2111 in all seasons.
The Japanese HeartGold archive supplies `SEQ_GS_OHKIDO_RABO` (1103, volume 89),
bank 700 and wave archive 700. These native DS files are stored as
`oaks-lab.sseq`, `oaks-lab.sbnk` and `oaks-lab.swar`.

## Poké Flute

On Routes 12 and 16, sequence 2104 uses the supplied HeartGold radio
Poké Flute (`SEQ_GS_HUE`, 1102). It shares bank and wave archive 700
with Oak's lab. The script fades back to route music as Snorlax cries.

## Party healing

The 2110 sequence (`PARTY_RESTORED`) uses the provided `pokemon-restored.mp3` file from 115 to 540 ms in mono PCM16 at 32,768 Hz, with a gain of 3. None of the 726 Pokémon Black effects rendered with the audio tool of the repository reproduced the three rising tones of the MP3. The sequence plays a single note with its own `party-restored.sbnk` bank, without loop.

## Kanto encounter music

The [encounter script](../../mods/kanto/systems/trainers/encounter_music.lua) checks that the map belongs to Kanto before changing the music. It uses Kanto variants for female trainers (HGSS 1113), male trainers (1114) and suspicious characters (1115). The grunts use the Rocket theme common to both regions (1112). The variants of Johto (1107 to 1109) remain available in the catalogue.

The four sequences are added to positions 2153 to 2156 and use the laboratory's bank 700. Black's native sequences retain their identifiers and data. The [Lua](../../mods/kanto/tests/encounter_music.lua) test checks associations and regional boundaries.

## Blue

[Blue's encounters](../../mods/kanto/systems/trainers/rival_music.lua) play HeartGold's rival theme (`SEQ_GS_E_RIVAL1`, 1088) by name from the installed [HGSS library](../heartgold/audio_library.md). No sequence is added to `sdat.txt`. Source checkouts do not load that library, so they fall back to Black's rival theme (1087).

His duels use `SEQ_GS_VS_RIVAL` (1119) from the same library, except the League battle, which keeps its native theme. Without the library, every duel keeps its native theme.

## Red

The two versions of the Champion’s theme come from the local HeartGold library. In the laboratory, in front of the northern gate of the Viridian Forest and at the bow of the S.S. Anne, [the encounter](../../mods/kanto/systems/trainers/rival_music.lua) launches the GB Sounds version (1336, bank 701, sequence 2157). When Red leaves or in case of refusal, the script restores the previous music on the same map.

The [duals of Red](../../mods/kanto/zones/mt_silver/red_duel.lua) select the DS version (1124, bank 722, sequence 2158) with the optional `music` parameter of the combat profile. The other trainers retain their native theme. The winning sequence remains that of the game.

## Mt. Silver

Sequences 2159 (`HG_1078`) and 2160 (`HG_1001`) are added after the previous ones. The caves and mountainsides use 2159, the summit uses 2160. Route 28 and the foot of the mountain use 2145. Black's own sequences are unchanged.
