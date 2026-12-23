# Kanto music

[maps.csv](maps.csv) pairs each [map plan](../../maps/plans) filename without its
extension with an MP3 path relative to this directory. Shared themes have one
source file. The index covers mainland Kanto and its offshore routes and caves.
Each plan's `music` field sets all four seasons in the compiled zone header.
Plans without that field keep the template's music. Routes 4 and 20 each
have separate east and west plans.

The [sound archive declarations](../../mods/kanto/wb_sound_data.sdat/sdat.txt)
assign sequence IDs starting at 2076 in declaration order. Append new tracks
to keep existing IDs stable. Each theme has one looping wave archive.
All themes reuse the sustained note and instrument from Pallet Town.
The shared `pallet_town.sseq` enables tie once, then jumps back to the same
note every six ticks. A live channel keeps playing its wave without a new
attack. A pause (for example during battle) releases the channel, so the next
note restarts the wave from the beginning. Looping over rests leaves it silent.
Eidos loads these files when it starts. Restart the game after changing them.

[Professor Oak](events/professor-oak.mp3) is an event track (disc 1, track 05).
The [intro script](../../mods/kanto/intro.lua) requests sequence 2093 on Route 1.
It does not replace the area's regular music in the map index.

The MP3s come from discs 1 and 2 of the [Pokémon Let's Go soundtrack](https://downloads.khinsider.com/game-soundtracks/album/pokemon-let-s-go-pikachu-and-let-s-go-eevee).
The original track titles remain in the ID3 tags. The assignments follow the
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
The French HeartGold archive supplies `SEQ_GS_OHKIDO_RABO` (1103, volume 89),
bank 700 and wave archive 700. These native DS files are stored as
`oaks-lab.sseq`, `oaks-lab.sbnk` and `oaks-lab.swar` outside the MP3 index.

## Poké Flute

Run `python3 scenario/music/poke_flute.py` from the repository root to rebuild
the original wake-up melody for Routes 12 and 16. Sequence 2104 plays the
generated wave on the field music player and loops only its silent tail.
The script restores the previous track before the battle starts.

## Soin de l’équipe

La séquence 2110 (`PARTY_RESTORED`) utilise le fichier fourni `pokemon-restored.mp3` de 115 à 540 ms en mono PCM16 à 32 768 Hz, avec un gain de 3. Aucun des 726 effets de Pokémon Noir rendus avec l’outil audio du dépôt ne reproduisait les trois montées du MP3. La séquence joue une seule note sur l’instrument de Bourg Palette, sans boucle.
