# Compatibility of field sprites with Kenon

[Inventory](README.md) · [Black Codes](bw.md) · [NPC fans](fans-overworld.md) · [Lorelei and Agatha](fans-elite-four.md)

**The mod uses fifteen fieldboards.** This verification covers the import of field PNGs by `kenon-map`. The player retains his native Gen V sprites.

## Results on project files

| Floor | Dimensions in pixels | Code / mod member | Separate positions on 12 | Height visible by pose | Colours BGR555 opaque |
| --- | --- | --- | ---: | --- | ---: |
| [Koga](../../maps/plans/koga.png) | 96 × 128 | 151 / 778 | 12 | 25 to 28 px | 15 |
| [Sabrina](../../maps/plans/sabrina.png) | 96 × 128 | 107 / 777 | 12 | 24 to 26 px | 14 |
| [Lt. Surge](../../maps/plans/lt-surge.png) | 96 × 128 | 145 / 764 | 12 | 25 to 27 px | 15 after reduction |
| [Rocket Grunt](../../maps/plans/rocket-male.png) | 96 × 128 | 109 / 770 | 12 | 25 to 27 px | 12 |
| [Rocket Grunt (woman)](../../maps/plans/rocket-female.png) | 96 × 128 | 112 / 771 | 12 | 25 to 27 px | 14 |
| [Bill](../../maps/plans/bill.png) | 96 × 128 | 118 / 772 | 12 | 25 to 27 px | 14 |
| [Captain](../../maps/plans/captain.png) | 96 × 128 | 119 / 773 | 12 | 25 to 27 px | 14 |
| [Gym Guide](../../maps/plans/gym-guide.png) | 96 × 128 | 135 / 774 | 12 | 24 to 27 px | 13 |
| [Erika](../../maps/plans/erika.png) | 96 × 128 | 142 / 775 | 12 | 24 to 27 px | 14 |
| [Giovanni](../../maps/plans/giovanni.png) | 96 × 128 | 185 / 776 | 12 | 25 to 27 px | 12 |
| [Brock](../../maps/plans/brock-hgss.png) | 238 × 228 | 146 / 765 | 12 | 26 to 28 px | 14 |
| [Misty](../../maps/plans/misty.png) | 263 × 193 | 194 / 766 | 12 | 26 to 28 px | 15 |
| [Oak](../../maps/plans/prof-oak.png) | 256 × 256 | 203 / 769 | 12 | 25 px | 15 |
| [Blue](../../maps/plans/rival-blue.png) | 191 × 254 | 202 / 768 | 12 | 27 to 29 px | 13 |
| [Decoration bike](../../maps/plans/bike.png) | 256 × 256 | 196 / 767 | 1 | 19 px | 11 |

- The 180 poses have visible contents. No extracted pixel has partial transparency. Heights measure the interval between the first and last opaque lines after cutting. They do not set a mandatory size for future NPCs.
- The bike repeats the red c_bike01 texture from Japanese HeartGold room model 83. See the [rebuild instructions](../heartgold/README.md). It is the setting of the Cerulean City, independent of the player's movements.
- The textures of Brock, Misty, Blue and Oak remain identical to the byte near after moving to members 765-769. Brock's rendering was checked in Eidos next to the player.
- The [Lt. Surge board.](../../maps/plans/lt-surge.png) was provided by the user, without any specified author or license. The compiler reads the 32 × 32 cells from the upper left corner, starting at zero. Order `0 2 10 / 5 8 11 / 6 3 9 / 1 4 7` gives the back, front, left and right positions. The four directions were checked in Eidos.
- The [Misty board](../../maps/plans/misty.png) was provided by the user. It credits ChrisX698 for extraction (2010), without specifying a redistribution license. The front rendering was checked in Eidos next to the player and the NPCs of the Gym. The views on the right are used for [combat and VS headband](compat-battle.md).
- The [Brock board](../../maps/plans/brock-hgss.png) comes from Pokémon Gold HeartGold and Silver SoulSilver. The file provided `pokemon_hg_ss_sprite_brock_by_chrisx698_d2qdu1z.png` retains the ChrisX698 (2010) extraction credit. The board does not specify any redistribution license.

- [Sabrina](../saffron-gym.md) uses plate 44 of the supplied HGSS lot, extracted by Dragoon. The credit is optional. Black code 107 was not used for any placement of Kanto. The Gym plan allows its reassignment with `replace_sprites`. The native texture remains intact.

- [Koga](../fuchsia.md) uses plate 38 of the supplied HGSS lot, extracted by Dragoon. Code 151 was free to place in Black.

## Red's mother in Pallet Town

The [player's house](../../maps/plans/player-house.json) uses code 209 and texture 785 for Red's mother. The [recipe](../heartgold/sprites.tsv) reads `redmama.1` from HeartGold archive `a/0/8/1`, member 192. Other houses retain Black code 147.

## Snorlax on the pontoon

- The [Route 12](../../maps/plans/route-12.json) reserves code 123, without any recorded native placement. Texture 786 reproduces the six poses of Black Snorlax (4240, member 342) with the format of Wailord (4450). The two sprite sources remain intact.
- The [Route 16](../routes-12-18.md) still uses code 4240, centered between bushes.

## What the importer accepts

- Field `sheet` of the plan designates a local filename with extension `.png`. The same code must keep the same board in all planes. [PNG drive](../../kenon/core/src/import.rs) develops the pallets and reads the components over eight bits.
- The [Standard cutting](../../kenon/core/src/bin/kenon-map/packs.rs) waits 256 × 256 px, with four lines of four cells of 64 × 64 px. The lines correspond to the face, left, right and back. The reader holds columns 1, 2 and 4. It collects even pixels on 31 lines and shifts the result from one pixel down. The last pair of lines of each cell is ignored. The white color remains visible if its alpha allows.
- The 238 × 228 px and 263 × 193 px formats use the twelve Brock and Misty poses to the left of the board. The compiler removes the pure white and aligns the feet.
- The 191 × 254 px format follows a treatment specific to Blue. The compiler reads twelve cells of 24 × 34 px in the upper left corner, removes pure white and aligns the feet. A different board of the same size may cause incorrect cutting.
- Synthetic PNGs of 80 × 80, 128 × 128, and 192 × 256 px were all rejected by `walking_frames`. The label "RPG Maker" or "Gen IV style" therefore does not guarantee compatibility. The [combat portraits](battles.md) follow another circuit.
- In the exit, the field model 180 waits for twelve positions of 32 × 32 px. Each direction has a resting position and two steps. The [encoder](../../kenon/core/src/characters.rs) shares fifteen visible colors between the twelve poses and reserves the zero index to transparency. It makes transparent pixels whose alpha is less than 128. Beyond fifteen colors BGR555, it reduces the palette.
- The character code control remains separate from the PNG playback. The compiler checks the code, the table line and the drawing type. Recordings without a drawing can also be used as event variables.

## Deposit tests

From the root of the repository, with Rust dependencies cached, the following two commands have been successful.

```sh
cargo test --locked --offline --manifest-path kenon/Cargo.toml -p kenon-core --bin kenon-map packs::tests::
cargo test --locked --offline --manifest-path kenon/Cargo.toml -p kenon-core --lib characters::tests::
```

- Four pack tests were successful, two of which were for Oak and Blue boards. The building and floor integration test is ignored by default.
- Both pallet tests passed.
- The measurements of the three files and the above rejection tests used a separate temporary bench. The repository controls do not replay these additional controls.

## Extracted boards for Celedon City

- The two grunts, Bill, the captain and the guide come from the [HGSS batch](hgss/README.md) supplied by the user, extracted by Dragoon. Credit is optional. Other redistribution conditions are not specified.
- [Erika](../../maps/plans/erika.png) and [Giovanni](../../maps/plans/giovanni.png) come from the overworlds *Trainer* board provided by the user. It credits Dragoon for the extraction intended for TSR. Credit is desired and optional according to the board. It does not specify the other conditions of redistribution.
- The two rectangles begin in (479, 512) and (383, 896), in pixels from the upper left corner. Each PNG keeps the 12 poses of 32 × 32 in the order of the source. Only the united background becomes transparent. The planes of the Gym and SS4 declare the two files in `actor_sheets`. The Lua scripts place the characters. The compiler uses the same order of cells as for Lt. Surge. The four directions were checked in Eidos next to the player and the other NPCs. The portraits at the foot of the fight remain provisional.
