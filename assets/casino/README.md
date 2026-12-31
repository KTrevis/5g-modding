# Japanese HeartGold slots

The Kanto mod uses assets from the supplied Japanese HeartGold cartridge image (IPKJ). The [DS file index](https://ds-pokemon-hacking.github.io/docs/generation-iv/resources/hgss-file_structure/) identifies the slots archive as `a/1/2/7`. The separate `data/slot.narc` contains an older Clefairy game.

## Rebuild

Install `ndspy` and `numpy` in a Python virtual environment. Run the following from the repository root with the uncompressed image.

```sh
python3 assets/casino/import_hg.py /path/to/HeartGold.nds
lua mods/kanto/tests/slot_rules.lua
lua mods/kanto/tests/casino.lua
python3 -m unittest maps.tests.test_music
```

- Members 0–2 contain Smeargle, the thought bubbles and the easel. Members 4–6 contain the reel symbols and picture fragments. Members 8–10, 13–16 and 20–24 supply the cabinet, backgrounds, glass and counters.
- Overlay 77 contains two sets of three 21-entry reel strips at offsets `0x54ec` and `0x55e8`. The importer reads the tables only. [Casino Kit](../../mods/casino-kit/README.md) applies the [reel rules](../../mods/casino-kit/rules.lua) to these strips.
- The generated indexed pixel rows use a shared 256-color palette. Three Lua modules keep each file under the Eidos 64 KiB limit. A tilde marks transparent pixels.
- The importer copies 15 sequences from `data/sound/gs_sound_data.sdat` without changing their events. It retains only the instruments and samples they use across three banks. Effects use IDs 2094–2101 and 2105–2109. ID 2104 stays reserved for the Poké Flute.
- The machine plays `SEQ_GS_GAME` (1069 → 2102) during regular play and `SEQ_GS_GAMEATARI` (1162 → 2103) during bonuses. Leaving restores the previous field track. Music and effects use 90% and 88% of their original volumes to leave headroom.

## Adaptation

The [controls](../../mods/kanto/zones/celadon/casino.lua), credit balance and exchange counter use Kanto's existing systems. Each reel occupies 48 × 108 pixels on the left. The right panel shows Smeargle above the original pay table. During a bonus, the target picture and round details replace the table. The bottom strip shows contextual buttons and accepts touch input.

The [slot machine guide](https://bulbapedia.bulbagarden.net/wiki/Slot_machine#HeartGold_and_SoulSilver) and [Japanese gameplay notes](https://w.atwiki.jp/hgss/pages/133.html) document the jackpots, bonus scoring, mood and paint colors. Red favors sevens and Poké Balls. Blue favors Pikachu and Marill. Musical notes increase the next jackpot. Reel acceleration, slip, assistance, cue timing and mood probabilities are approximations. All sixteen machines currently use the same odds. The player keeps credited winnings on exit. Each visit starts with a new painter state.
