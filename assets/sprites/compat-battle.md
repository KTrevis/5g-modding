# Compatibility of combat portraits with Black

[Inventory](README.md) · [Combat classes](battles.md) · [Black's correlation table](battle-bw.csv)

**A PNG of 80 × 80 pixels alone is not enough for combat.** Kenon accepts these dimensions for the small front board. The combat engine reads a different texture of 256 × 128 pixels with its palette and animation data. The controlled player keeps the native Gen V resources.

## Kanto battle portraits

The [PWT generator](../../updates/generators/pwt.c) imports all eight members
of each animated front from Black 2 or White 2 `a/0/7/1`. The table gives picture
indices in the source and first member numbers in Kanto’s `a/0/7/2`. Each source
picture starts at eight times its index. [Kanto classes](../../mods/kanto/data/classes.lua)
follow Black’s original classes. The walking sprites, VS banners and throwing
animations use separate sources.

| Trainer | PWT picture | First Kanto member |
| --- | ---: | ---: |
| Brock | 102 | 760 |
| Misty | 103 | 768 |
| Lt. Surge | 104 | 776 |
| Erika | 105 | 784 |
| Sabrina | 106 | 800 |
| Blaine | 107 | 808 |
| Giovanni | 108 | 816 |
| Lance | 138 | 848 |
| Blue | 137 | 856 |
| Red | 187 | 896 |
| Steven | 139 | 928 |

## Historical compatibility notes

The experiments below predate dedicated Kanto classes. Their slot numbers
describe the original tests. Use the current class table for new content.

### Silph Co. executives

Kanto uses class 12 for the three Rocket executives. The [converter](../heartgold/portraits.py) preserves the original 80 × 80 poses and palettes. Archer uses HeartGold cell 580 (96, 97 and 103 in `a/0/7/2`). Ariana uses cell 570 (105 and 111) and Petrel uses cell 590 (113 and 119). Kanto reserves the front textures and palettes of classes 13 and 14 for the two partners. The [battle renderer](../../aletheia/src/game/ov094/btlv_mcss.c) loads them into positions 11 and 13 and follows position 9 during the entrance and exit.

The VS portrait uses cells 235, 231 and 223 (5 and 27 in `a/1/8/0`). Each image has a single 16-colour palette. The field uses three separate walking sprites (175, 176 and 244 in HeartGold's `a/0/8/1`).

In partner encounters, the [cut-in](../../aletheia/src/game/ov021/fld3d_ci.c) reads the current player portrait (slot 0 or 1) and the two rival portraits (slots 2 and 3) into a temporary texture. The stored player assets stay unchanged. The field UI draws the saved player name and the labels supplied in `rivals.names`. The first two names identify Red and Blue. The optional next three identify the opposing portraits from left to right. Omitting them keeps the native opponent label.

### Local control

The survey covers the 760 members of the Black English `a/0/7/2` front archive, IRBO version. The headers were read in memory after decompression with [narc.py](../../aletheia/tools/assets/narc.py). The 95 groups have the same dimensions.

| Element | Position in each group | Measured format |
| --- | ---: | --- |
| Small board | +0 | NCGR tiles, 80 × 80, 4 bits per pixel, 3,200 bytes of pixels |
| Combat Texture | +1 | Linear NCGR, 256 × 128, 4 bits per pixel, 16,384 bytes of pixels |
| Cells, animations and headers | +2 to +6 | 92 1D and 3 2D address cell banks |
| Common pallet | +7 | NCLR, 32 bytes of colour, 16 entries including a transparent |

- The [Kenon catalogue](../../kenon/core/src/catalog.rs#L944) distinguishes the two images and the animation data. Graphics 37, 38 and 40 have the 2D cell bank that Kenon recognizes for animation. The texture format does not give the apparent dimensions of the character on screen.
- The [combat engine](../../aletheia/src/game/arm9/mcss.c#L3230) requires texture via [POKEGRA_GetTrainerCbrArcIndex](../../aletheia/src/game/arm9/pokegra.c#L552). The class selects a graphic in a shared table. The [Lua calls](../../eidos/sdk/lua/bindings.c#L226) accept a class up to 104. They do not load a PNG.
- [Brock](../../mods/kanto/zones/pewter/pewter.lua) uses class 104 and graphic 94. The members 752, 753 and 759 contain the small board, texture and pallet. Eidos displays the first standing pose of the [HGSS board](compat-overworld.md) at the beginning and end of the fight. This pose remains fixed.
- [Misty](../../mods/kanto/zones/cerulean/cerulean.lua) uses class and graphics 11. Members 88, 89 and 95 contain the first standing position of its board (`misty.png`) and its pallet. The pose remains fixed.
- The [VS headbands](../../aletheia/src/game/ov074/fld3d_ci_name.c) use the bust at the bottom right of each board, aligned in the first 64 lines of a 128 × 128 tile texture. In `a/1/8/0`, Brock uses members 4 and 26, Misty members 6 and 28. The English names appear at entries 3 and 5 of [176.msg](../../mods/kanto/a/0/0/2/176.msg). The [duel script](../../mods/kanto/systems/trainers/trainer.lua) reserves lines 11 and 12 to these two champions. These resources replace those of Chile and Cilan in the mod. Both introductions have been verified in Eidos.
- [Lt. Surge](../../mods/kanto/zones/vermilion/vermilion.lua) uses line 22 to three places and class 20. Its [HGSS portrait](../heartgold/portraits.tsv) supplied by the user ([source indicated](https://archives.bulbagarden.net/media/upload/1/1d/Spr_HGSS_Lt_Surge.png), redistribution license not specified) occupies members 160, 161 and 167 of `a/0/7/2`. The fixed installation retains the 80 × 80 pixels of the board. The headband resumes the salvaging installation of the supplied HGSS board. The mod replaces image 8, palette 30 of `a/1/8/0` and name 7 of `176.msg` of Burgh.
- The [laboratory duel](../../mods/kanto/zones/pallet/blue.lua#L5) uses class 103, graphic 93. The three members of mod 744, 745 and 751 respect the sizes of the small board, texture and palette. This control concerns their headers.
- The [import PNG](../../kenon/core/src/import.rs#L356) processes the selected board and its pallet. It does not generate the other members. A change of pallet can therefore affect both boards. The [colour processing](../../kenon/core/src/import.rs#L112) fixes transparency below 128 alpha and converts the colors to BGR555. The 4-bit palette retains no more than 15 visible colours. The excess shades can merge.

### Saffron City

- Koga uses line 21 extended to four places. The portrait provided `conseil/koga-1.png` occupies members 152, 153 and 159 of class 19. Its headband takes over the HGSS board provided by MufasaKong, members 7 and 29, message 6. Members 8 and 30 remain those of Lt. Surge.
- Sabrina uses the 4-seat line, the HGSS Class 23 portrait, message 10 and members 11 and 33 of the banner.
- At [Silph](../../mods/kanto/zones/saffron/saffron.lua), Blue re-uses line 91. Giovanni uses line 13 of the mod, derived from the 24 to accommodate four Pokémon. Both lines of Giovanni keep class 22 and the same bandeau.

### Lt. Surge and Blue Bands

- The user attached the [HGSS 27185 board](https://www.spriters-resource.com/media/assets/25/27185.png?updated=1755472590) credited to MufasaKong. The cartridge indicates "No credits needed" and does not specify a redistribution license.
- The two cells measure 96 × 64 pixels. Their origins are (195, 346) for Lt. Surge and (195, 428) for Blue. The blue of the background (147, 187, 236) becomes transparent. The first pixel of each cell is placed in (12, 0) in the native texture, without resizing. The 14 and 12 visible colours hold in the 4 bit palette.
- Erika and Giovanni use the busts of the HGSS 27185 board provided by the user, extracted by MufasaKong. The credit is optional according to the board. Other redistribution rights are not specified. Members 9/31 and 10/32 of `a/1/8/0` and messages 8 and 9 give the banners of lines 23 and 24. Classes 21 and 22 display the titles Leader and Boss. The portraits on foot come from [HGSS batch](hgss/README.md), files `kanto/erika-1` and `team-rocket/giovanni-1`.
- The grunts use portraits `team-rocket/rocket-homme` and `team-rocket/rocket-femme` of the same lot. The mod reassigns Team Plasma's classes 39 and 77 to Team Rocket. The [Rocket module](../../mods/kanto/characters/rocket.lua) combines each field sprite with its class. Duel lines remain those of the regular trainers, without any rival band.
- Blue uses members 2 and 24 of `a/1/8/0` and the name 1 of `176.msg`. Lines 53, 90 and 91 activate the bandeau for teams of one, four and five Pokémon. For the Tour, line 91 of the mod declares five places in `a/0/9/2` and adds a fifth entry in `a/0/9/3`. The duel script informs the five PokÉmon. Other regular trainers keep their own introductions.

## Tests

Four Kenon unit tests have been successful for dimensions, transparency and pallet modes. From directory `kenon`, launch `cargo test --offline --locked -p kenon-core --lib 'import::tests::' -- --skip audio_import`.

A complementary local trial tested four transparent synthetic PNGs with the Kenon decoder and its function [did](../../kenon/core/src/import.rs#L90). The target is [native grid](../../kenon/core/src/catalog.rs#L227). The results below are only for dimensions.

| PNG submitted | Small board | Combat Texture |
| --- | --- | --- |
| 80 × 80 | Accepted | Denied |
| 160 × 160 | Reduced to 80 × 80 | Denied |
| 256 × 128 | Denied | Accepted |
| 64 × 64 | Denied | Denied |

## Status of candidates

The portraits announced in 80 × 80 in search [Elite Four](fans-elite-four.md) and [Gambler and Tamer](fans-battle.md) are candidates for the small board. No fan files have been tested in this control. A WebP file does not go directly through the PNG decoder.

To conclude with compatibility in play, it remains to control the real file, the common colors, the framing, the poses, the size on the screen and the lack of effect on the other classes. No fan portraits or combat animations have been validated visually.

- Sailor uses Black class 7 (unused in Kanto): members 56 to 63 of `a/0/7/2` hold the HGSS portrait rebuilt from Japanese archive `a/0/5/8`, member 230, with the static cells of class 19 copied byte for byte (some are compressed). The title is line 7 of `a/0/0/2/191.msg`.
