# Pokémon Kanto 5G

See the [Kanto promo skill](../.agents/skills/kanto-promo/SKILL.md) for the approved edit, isolated renders, Discord end card and YouTube checks. The commands below reproduce the original campaign and can overwrite its local files.

English trailer. The Remotion composition is `Kanto5G`, 113 seconds at 1920 × 1080 and 60 fps. Run from this directory.

```sh
npm ci
npm run dev
npm run lint
npx remotion render Kanto5G out/Kanto-5G-v13.mp4 --concurrency=5 --crf=16 --jpeg-quality=95
```

## Editing

The timeline is in `src/Composition.tsx`. Shot start, length and source offset are in seconds. Music is separate from the muted video. Adjust the clip speed with `speed`.

| Time | Material |
| --- | --- |
| 00:00 | GB Sounds into HeartGold, Pallet Town, Oak |
| 00:14 | Starter case and Blue |
| 00:25 | Kanto, rebuilt in Gen V. Followed at 00:27.2 by six running shots |
| 00:40 | Eight leaders with VS intros, battle poses, overworld sprites and badges |
| 00:53 | Shinies reimagined, five synchronized comparisons |
| 01:05 | Rebuilt Game Corner, jackpot, Porygon |
| 01:14 | Safari Zone, binoculars, Articuno |
| 01:23 | Lavender and Silph |
| 01:26 | Elite Four rooms in order, two seconds each |
| 01:34 | League battle |
| 01:41 | Sevii and Moltres |
| 01:47 | Closing title, [Kanto 5G Discord](https://discord.gg/JbwcPaezHH) and [Project Holon](https://github.com/Project-Holon) credit |
| 01:51 | 2027 |

The Elite Four rooms use the layouts at commit `31973738e`. The new single-screen Eidos captures use prepared League progression. The hidden window produced 2560 × 1440 images at 60 ticks per second. Take every other frame from 900 through 1018 to match the field's 30 fps animation. Crop to 2112 × 1188 at (224, 88) before scaling down to 1920 × 1080 with Lanczos. The resulting `league756.mp4` through `league759.mp4` play at normal speed with no browser zoom.

## Local media

Keep `public/local` with the project. Its contents are excluded from Git. A local backup is in `../build-atlas/promo/media`. Copy the contents into `public/local` to restore the complete media set. A fresh checkout alone cannot render the trailer.

- `footage.py` restores missing clips from that backup or transcodes retained Eidos window captures. Capture sessions used hidden, single-screen play-test profiles with Plasma. Field shots crop the status bar. Source rates are 20 or 30 fps.
- `discord_qr.py` generates the Discord QR code using OpenCV. Keep the invite in sync with the text in `assets.py`.
- `assets.py` reads the Black font and sprite animation data, with Pillow and the Better Shinies preview module. Edit its text list to change the title cards. Keep the existing indices.
- `sounds.py` reads the Black game archive for cries and selection sounds. The HeartGold playback steps are below.
- The Game Corner footage comes from the updated room in the HGSS interiors worktree. A test controller timed the reel stops for 777. The exchange used a separate 9,999-coin test balance. The prize and slots ran in isolated profiles after the full campaign hit the Lua memory limit on the slot screen.
- The footage uses staged saves, map warps and test parties for the rival and leader battles. The shots are independent captures. Cuts and playback speed changes condense gameplay. The title is a custom typesetting of the game's glyphs.


## V6 edit

Run `python3 leaders.py` from this directory to decode the mod's VS heads and battle portraits. The overworld sheets come from the supplied HGSS library and the badge sprites from `maps/badges/kanto`. See the library credits in `../scenario/sprites/hgss/README.md`. The player side and VS mark are taken from the local Eidos introduction at 3.5 s in the original Brock clip. Refresh the frame with the command below.

```sh
ffmpeg -ss 3.5 -i public/local/brock.mp4 -frames:v 1 -y public/local/introFrame.png
```

The 11-second lineup begins at 42 s, after the two-second title. The Game Corner walk and the Pokémon Tower run play at 80% speed. The Tower run uses an isolated test map without trainers. The opening retains the scripted Oak scene. The legendary encounters use stationary captures. The last gameplay shot uses the Mt. Ember summit capture with Moltres in full view.

## V3 running shots

In Eidos the character runs east with B + Right. The route crosses Pewter City, Route 3, Mt. Moon, Route 25, Celadon City and Cinnabar Island. These shots use a test profile with wild encounters disabled. The six exploration shots begin 16 game frames into the run and last 128, 128, 128, 112, 144 and 128 timeline frames. The camera follows the player. A straight cut changes the location on a full stride. All six source clips run at 1×. The clips sample every other Eidos frame.

The zone labels and seven English captions use the Black font. Edit their text in `assets.py` and their timing in `src/Composition.tsx`.

## V2 and V3 audio

The existing `hg-*.wav` files are ready to use. To regenerate them, run `python3 music.py /path/to/gs_sound_data.sdat` in this directory. You can also pass a local HeartGold ROM ZIP with ndspy installed. The script checks the game sequences against the supplied Kanto catalog. It wraps the original archive for [NCSF123](https://github.com/CyberBotX/NCSF) and decodes each track to 48 kHz stereo. Fixed gain per track keeps the dynamics intact.

The local NCSF123 build is in `../build-atlas/promo/ncsftool` at revision `d80eccf5b552ff37994355b4ebc24bbdc73b717f`. To reproduce the local build, target net10.0 in the checkout's project files and run `dotnet build NCSF123 -c Release` there. The development machine has the .NET 10 SDK.

## YouTube Shorts

Run `python3 shorts.py` with the same Python environment as `assets.py` and the approved V13 MP4 in `out/`. This extracts the existing mix and builds the vertical captions. Run `npx remotion render ShortRun out/shorts/Run.mp4 --concurrency=4 --jpeg-quality=96 --crf=15` for the first cut. The other composition suffixes are Shiny, Starter, Gyms, Arcade and League.

Run `python3 shorts-plan.py 2026-12-25T18:00` with the desired Paris start time to create the proposed schedule and metadata in `out/shorts/planning.csv`. The CSV does not publish videos. Check the trailer channel and confirm scheduling in YouTube Studio.

## Reusable 16:9 outro

Use [Kanto5G-Outro.mp4](public/Kanto5G-Outro.mp4) for horizontal promos. This silent H.264 clip contains the complete V13 ending from 107 to 113 seconds. It runs for 360 frames at 1920 × 1080 and 60 fps. The first 240 frames show the animated logo, Discord invitation, QR code and Project Holon credit. The last 120 frames show 2027.

In Remotion, place the clip in a 360-frame Sequence at 60 fps with `<OffthreadVideo muted src={staticFile("Kanto5G-Outro.mp4")} />`. Keep the full frame and continue the promo mix beneath it. The asset works from a fresh checkout without the local trailer master. For vertical videos, use the existing DiscordCard composition.

## Trainer Tower

Run from `kanto-promo` with FFmpeg, Python, Pillow, NumPy, OpenCV and the local DS extraction used by `assets.py`. The 72-second horizontal edit uses the 1280×720 single-screen captures at 60 fps. Keep the numbered floor directories and shot names listed in `trainer_tower.py`. The walking and lightning shots are on 2F. The edit replaces the cleared-floor count beside the live clock with the current floor from 2F through 9F. The game still counts completed floors.

```sh
python3 trainer_tower.py out/previews/tour-v4 out/tower-review.mp4 --mix out/previews/tour-v5/Kanto-5G-Trainer-Tower-60fps.mp4
```

The captures and synchronized mix stay local. Omit `--mix` for a silent render. Choose a new output name for each render. The shared outro includes the QR code.
