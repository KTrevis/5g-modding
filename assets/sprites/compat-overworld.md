# Compatibility of field sprites with Kenon

[Inventory](README.md) · [Black Codes](bw.md) · [NPC fans](fans-overworld.md) · [Lorelei and Agatha](fans-elite-four.md)

**This sample covers fifteen of the [35 added codes](kanto.csv).** This verification covers the import of field PNGs by `kenon-map`. The player retains his native Gen V sprites.

## Results on project files

Sheet names below refer to local files in `maps/plans/`. See the
[asset guide](../heartgold/README.md) for preparation instructions.

| Floor | Dimensions in pixels | Code / mod member | Separate positions on 12 | Height visible by pose | Colours BGR555 opaque |
| --- | --- | --- | ---: | --- | ---: |
| Koga (`koga.png`) | 96 × 128 | 12562 / 778 | 12 | 25 to 28 px | 15 |
| Sabrina (`sabrina.png`) | 96 × 128 | 12558 / 777 | 12 | 24 to 26 px | 14 |
| Lt. Surge (`lt-surge.png`) | 96 × 128 | 12544 / 764 | 12 | 25 to 27 px | 15 after reduction |
| Rocket Grunt (`rocket-male.png`) | 96 × 128 | 12550 / 770 | 12 | 25 to 27 px | 12 |
| Rocket Grunt (woman) (`rocket-female.png`) | 96 × 128 | 12551 / 771 | 12 | 25 to 27 px | 14 |
| Bill (`bill.png`) | 96 × 128 | 12552 / 772 | 12 | 25 to 27 px | 14 |
| Captain (`captain.png`) | 96 × 128 | 12553 / 773 | 12 | 25 to 27 px | 14 |
| Gym Guide (`gym-guide.png`) | 96 × 128 | 12554 / 774 | 12 | 24 to 27 px | 13 |
| Erika (`erika.png`) | 96 × 128 | 12555 / 775 | 12 | 24 to 27 px | 14 |
| Giovanni (`giovanni.png`) | 96 × 128 | 12556 / 776 | 12 | 25 to 27 px | 12 |
| Brock (`brock-hgss.png`) | 238 × 228 | 12545 / 765 | 12 | 26 to 28 px | 14 |
| Misty (`misty.png`) | 263 × 193 | 12546 / 766 | 12 | 26 to 28 px | 15 |
| Oak (`prof-oak.png`) | 256 × 256 | 12549 / 769 | 12 | 25 px | 15 |
| Blue (`rival-blue.png`) | 191 × 254 | 12548 / 768 | 12 | 27 to 29 px | 13 |
| Decoration bike (`bike.png`) | 256 × 256 | 12547 / 767 | 1 | 19 px | 11 |

- The 180 poses have visible contents. No extracted pixel has partial transparency. Heights measure the interval between the first and last opaque lines after cutting. They do not set a mandatory size for future NPCs.
- The bike repeats the red c_bike01 texture from Japanese HeartGold room model 83. See the [rebuild instructions](../heartgold/README.md). It is the setting of the Cerulean City, independent of the player's movements.
- The textures of Brock, Misty, Blue and Oak remain identical to the byte near after moving to members 765-769. Brock's rendering was checked in Eidos next to the player.
- The Lt. Surge board (`lt-surge.png`) was provided by the user, without any specified author or license. The compiler reads the 32 × 32 cells from the upper left corner, starting at zero. Order `0 2 10 / 5 8 11 / 6 3 9 / 1 4 7` gives the back, front, left and right positions. The four directions were checked in Eidos.
- The Misty board (`misty.png`) was provided by the user. It credits ChrisX698 for extraction (2010), without specifying a redistribution license. The front rendering was checked in Eidos next to the player and the NPCs of the Gym. The views on the right are used for [combat and VS headband](compat-battle.md).
- The Brock board (`brock-hgss.png`) comes from Pokémon Gold HeartGold and Silver SoulSilver. The file provided `pokemon_hg_ss_sprite_brock_by_chrisx698_d2qdu1z.png` retains the ChrisX698 (2010) extraction credit. The board does not specify any redistribution license.

- Sabrina uses plate 44 of the supplied HGSS lot, extracted by Dragoon. The credit is optional. The added code 12558 keeps Black’s code 107 intact.

- Koga uses plate 38 of the supplied HGSS lot, extracted by Dragoon. Koga uses the added code 12562.

## Red's mother in Pallet Town

The [player's house](../../maps/plans/player-house.json) uses code 12565 and texture 785 for Red's mother. The [recipe](../heartgold/sprites.tsv) reads `redmama.1` from HeartGold archive `a/0/8/1`, member 192. Other houses retain Black code 147.

## Kanto and Sevii field characters

The [walking recipes](../heartgold/sprites.tsv) use members of HeartGold archive `a/0/8/1`. The first column holds the codes used by plans and Lua. The placement counts include conditional actors and both of Mr. Fuji's locations.

| Kanto code | HeartGold member | Role | Placements |
| --- | --- | --- | ---: |
| 12568 | 117 | Copycat, sharing the Route 28 idol's sheet | 1 |
| 12569 | 191 | Daisy | 1 |
| 12570 | 83 | Pokémon Tower Channelers | 16 |
| 12571 | 144 | Sailors and ferry staff | 21 |
| 12572 | 128 | Mr. Fuji, using the Lavender memorial elder | 2 |
| 12573 | 179 | Outdoor bikers | 17 |
| 12574 | 143 | Fishers and rod donors | 13 |
| 12575 | 140 | Fighting Dojo | 5 |
| 12576 | 25 | Lab and museum staff, Oak's aides | 17 |
| 12577 | 138 | Male swimmers | 7 |
| 12578 | 139 | Female swimmers | 7 |

Keep indoor bikers on foot. Select sailors by role because Black's worker sprite also appears on delivery staff. Kenon and `maps/audit_people.py` recognize both swimmer sheets on water. Run `python3 maps/audit_people.py --all` to check the placements against the compiled terrain.

## Bug Catchers

The 18 Bug Catchers of Kanto and Pattern Bush use code 0x3129, `gsboy3.1` (member 116 of HeartGold's `a/0/8/1`), from the [sprite library](../heartgold/sprite_library.md). Their [class](../../mods/kanto/data/classes.lua) is 127. The [portrait generator](../../updates/generators/portrait.c) builds its picture from members 30 and 31 of `a/0/5/8`.
## Campers and Youngsters

Black's Youngster (code 11, class 2) used to stand in for every boy. Alternate it with HeartGold's Youngster (code 0x312B, member 115, class 129) within an area. The Campers Liam, Glen and Riley use code 0x312A (member 141, class 128), and so do two outdoor residents. Other residents use Black's codes 10, 12 and 153. Code 153 is a smaller child.

## Mt. Silver characters

Cameron (code 12567, `gsmiddleman1.1`, member 126) and the retired idol (code 12568, `gsgirl1.1`, member 117) use the HeartGold archive `a/0/8/1`. The [recipes](../heartgold/sprites.tsv) write their sheets and [mt_silver.lua](../../mods/kanto/zones/mt_silver/mt_silver.lua) places them.

## Sleeping Snorlax

- Routes 12 and 16 use the added code 12566, and so does the binocular view of [lookout.lua](../../mods/kanto/zones/routes/lookout.lua). The [generator](../../updates/generators/snorlax.c) writes member 786 of `a/0/4/9`, beyond the 764 original textures.
- The two north poses hold the HeartGold drawing of Snorlax asleep on its back (`kabigon`, member 194 of `a/0/8/1`) at its original size, without its green shadow and with its feet at the bottom of the frame. Face north to lay it down.
- The other poses hold the standing Snorlax of Black (member 342), scaled from 32×32 to 48×48 at offset (8, 16) in a 64×64 frame. The texture header comes from Wailord (member 552).
- Every pose is centred. The `offset` of [Route 12](../../maps/plans/route-12.json) moves the sprite half a tile east, over the tile of the actor and the next one, and lowers it as in the binocular view. It has no shadow.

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
- Erika (`erika.png`) and Giovanni (`giovanni.png`) come from the overworlds *Trainer* board provided by the user. It credits Dragoon for the extraction intended for TSR. Credit is desired and optional according to the board. It does not specify the other conditions of redistribution.
- The two rectangles begin in (479, 512) and (383, 896), in pixels from the upper left corner. Each PNG keeps the 12 poses of 32 × 32 in the order of the source. Only the united background becomes transparent. The planes of the Gym and SS4 declare the two files in `actor_sheets`. The Lua scripts place the characters. The compiler uses the same order of cells as for Lt. Surge. The four directions were checked in Eidos next to the player and the other NPCs. The portraits at the foot of the fight remain provisional.
