# Kanto music

[Map assignments](maps.csv) use the **HeartGold** sequence ID. Look it up in
[the catalog](hgss.csv) for the original symbol, bank, ordered wave archives
and playback settings. The [native library](../../mods/kanto/wb_sound_data.sdat/hgss)
contains the full BGM block (1000–1361), including jingles, GB Sounds,
test sequences, silence and technical markers. Each file uses
its original numeric ID. To extract again with ndspy 4.2 installed, run
`python3 scenario/music/import_hgss.py path/to/HeartGold.zip` (Japanese IPKJ,
ZIP or NDS). Extraction updates the library, catalog and Oak’s lab files.

Only selected tracks load in game. In [sdat.txt](../../mods/kanto/wb_sound_data.sdat/sdat.txt),
`HG_1046` means HeartGold 1046, for example. Its **Black** ID is 2120,
counting sequence declarations from 2076. The casino and Oak's lab reuse
2102 and 2111. For a new track, append any missing waves and bank, preserving
wave order (700 is already OAKS_LAB_WAV), then append the sequence with
player 0. Put the Black ID in the plan's `music` field, add the HeartGold ID
to maps.csv and run `./kenon-map sync`. Restart Eidos after audio changes.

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

## Previous Let's Go soundtrack

[lets-go.csv](lets-go.csv) preserves the old MP3 assignments. IDs 2076–2093
remain available to scripts. Each MP3 theme has one looping wave archive.
These MP3 themes reuse the sustained note and instrument from Pallet Town.
The shared `pallet_town.sseq` enables tie once, then jumps back to the same
note every six ticks. A live channel keeps playing its wave without a new
attack. A pause (for example during battle) releases the channel, so the next
note restarts the wave from the beginning. Looping over rests leaves it silent.
Eidos loads these files when it starts. Restart the game after changing them.

[Professor Oak](events/professor-oak.mp3) is an event track (disc 1, track 05).
The [intro script](../../mods/kanto/intro.lua) requests sequence 2093 on Route 1.
It does not replace the area's regular music in the map index.

The MP3s come from discs 1 and 2 of the [Pokémon Let's Go soundtrack](https://downloads.khinsider.com/game-soundtracks/album/pokemon-let-s-go-pikachu-and-let-s-go-eevee).
The original track titles remain in the ID3 tags. The previous assignments follow the
[Red and Blue map music table](https://github.com/pret/pokered/blob/master/data/maps/songs.asm)
with two choices for this project. Routes 16–18 use Pokémon Road and routes
19–21 use The Sea across the entire map.

| Routes | Source file | Album track |
| --- | --- | --- |
| 1–2 | route-1.mp3 | 1-09 |
| 3–10, 22 | route-4.mp3 | 1-28 |
| 11–15 | route-11.mp3 | 1-39 |
| 16–18 | route-17.mp3 | 2-11 |
| 19–21 | route-19.mp3 | 2-16 |
| 23 and Indigo Plateau | route-23.mp3 | 2-19 |
| 24–25 | route-24.mp3 | 1-36 |

Viridian and Saffron share Pewter's theme. Fuchsia shares Cerulean's theme.
Rock Tunnel and Victory Road use the Mt. Moon theme. Diglett's Cave and
Seafoam Islands use Viridian Forest. Cerulean Cave uses Team Rocket Hideout,
which shares its original dungeon theme.

## Professor Oak's Lab

[Oak's lab](../../maps/plans/oaks-lab.json) uses sequence 2111 in all seasons.
The Japanese HeartGold archive supplies `SEQ_GS_OHKIDO_RABO` (1103, volume 89),
bank 700 and wave archive 700. These native DS files are stored as
`oaks-lab.sseq`, `oaks-lab.sbnk` and `oaks-lab.swar` outside the MP3 index.

## Poké Flute

On Routes 12 and 16, sequence 2104 uses the supplied HeartGold radio
Poké Flute (`SEQ_GS_HUE`, 1102). It shares bank and wave archive 700
with Oak's lab. The script fades back to route music as Snorlax cries.

## Soin de l’équipe

La séquence 2110 (`PARTY_RESTORED`) utilise le fichier fourni `pokemon-restored.mp3` de 115 à 540 ms en mono PCM16 à 32 768 Hz, avec un gain de 3. Aucun des 726 effets de Pokémon Noir rendus avec l’outil audio du dépôt ne reproduisait les trois montées du MP3. La séquence joue une seule note sur l’instrument de Bourg Palette, sans boucle.

## Repérage à Kanto

Le [script de rencontre](../../mods/kanto/encounter_music.lua) vérifie que la carte appartient à Kanto avant de changer la musique. Il utilise les variantes de Kanto pour les dresseuses (HGSS 1113), les dresseurs (1114) et les personnages suspects (1115). Les sbires utilisent le thème Rocket commun aux deux régions (1112). Les variantes de Johto (1107 à 1109) restent disponibles dans le catalogue.

Les quatre séquences sont ajoutées aux positions 2153 à 2156 et utilisent la banque 700 du laboratoire. Les séquences natives de Noir conservent leurs identifiants et leurs données. Le [test Lua](../../mods/kanto/tests/encounter_music.lua) vérifie les associations et la limite régionale.
