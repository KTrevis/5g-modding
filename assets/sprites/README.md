# Kanto sprite inventory

[Gen I overworld sprites](gen1.md) · [HGSS equivalents](hgss.md) · [Black catalog](bw.md) · [Combat portraits](battles.md)

**HGSS gives a field ID and a combat class for the eight Kanto Gym Leaders.** Characters may have changed their outfit, age or function. Koga belongs to the Elite Four in HGSS. Blue runs a gym there. Neither Lorelei nor Agatha have an individual model identified in the tables consulted.

## Elite Four

- `Ultimate Gen 4 Overworlds Pack.zip` (local only) provided by the user. **Credit required for PurpleZaffre. Prohibited redistribution** according to the parcel leaflet included. Keep this archive and derived files in local.
- In `Zaffre's Overworlds/`, files `NPC_Z35_Elite_Four_Lorelei.png` and `NPC_Z36_Elite_Four_Agatha.png` feed into codes 113 and 114. Kenon reads these boards directly 256 × 256 pixels.
- The [four VS references](elite-four-vs/) come from the Kanto folder of the Battle Transitions archive provided by the user. This archive does not specify any author or license. See [Allocations](../../mods/kanto/elite_four.lua).
- The **Skidmarc25** GIFs provided by the user for [Lorelei](elite-four-vs/lorelei_generation_4_style_sprite_by_skidmarc25_dmp00lh.gif) and [Agatha](elite-four-vs/agatha_generation_4_style_sprite_by_skidmarc25_dmozzmd.gif) provide VS busts and foot positions. Unspecified redistribution conditions. The last image of each GIF is used, at scale 1 for Agatha and after removal of the pixel doubling for Lorelei. Combat cells measure 80 × 80 and busts 96 × 64.
- The busts of Bruno and Lance come directly from the HGSS 27185 board supplied by the user, extracted by MufasaKong. Their cells of 96 × 64 pixels start in (195,264) and (389,264). The game displays them without enlargement. The portraits on foot remain independent.

## Professor Oak

- The [versus bust](oak-vs/oak.png) was generated with OpenAI image generation (Codex) for this project, then thinned and retouched by hand. No third-party artwork. `python3 assets/heartgold/portraits.py` converts it into members 70 and 71 of `a/1/8/0`.
- The battle portrait comes from the HeartGold introduction (`a/1/2/0`, members 10 and 11). It is converted from the local ROM.

## HGSS resources available in the repository

The [ROM gallery](hgss/README.md) replaces the 80 field sheets and 193 combat poses. The historical CSV indexes and credits remain available. The identifiers in its catalogue are independent of the `hgss.csv` placement correspondence.

## Artistic direction

**Player retains native sprites Gen V.** This rule covers walking, racing, cycling, surfing and combat views. Players are excluded from sprite searches and replacements. Both lines `SPRITE_RED` of Gen I concern the connecting opponents of the Colosseum and the Troc Centre.

- For NPCs, choose a Gen IV or Gen V representation consistent with Black characters. FireRed and LeafGreen are used only for placement. Exclude their sprites, including simply enlarged versions.
- If the character or pose is missing, look for a DS-style fan creation. Remove the original link, author, re-use conditions and credit requested.
- Compare to the native scale the height of the character, proportions, contours, shadows and palette. For a mobile character, check the four directions and walk. Evaluate the combat portrait separately.
- The correspondence in this inventory describes an identity or role. Graphic validation requires a comparison at stake.

## Visual comparison before import

The laboratory, zone 433, compares Oak's silhouette with the scientists (73) and the breeder (35). For an older character, compare also codes 69 and 187 in [catalogue](bw.csv). Keep the same zoom and a similar depth on the map.

1. At game size, check the head wide, the body short, the feet clearly visible and the face legible despite the slightly diving view. Remove the vertical views that mask the face and the elongated silhouettes.
2. With full zoom without smoothing, compare the density of pixels, the dark contour and the shadow flats. A similar file size does not guarantee consistent proportions.
3. Then check the [poses and the range of terrain](compat-overworld.md) and, separately, the [combat resources](compat-battle.md). Compare the step and the change of direction in play before validation.

## What file do you see?

| Question | File | Key |
| --- | --- | --- |
| Which actor is placed on Red/Blue's map? | [918 statements](gen1.csv) | `map` and `object_id` from 1 |
| What HGSS equivalent was selected for this appearance? | [Matches by placement](hgss.csv) | Same pair, with `actor` and `sprite` for inspection |
| What resources exist in Black? | [799 field codes](bw.csv) | `code_bw` Gen V specific |
| What codes are already assigned in Kanto? | [395 compiled zones](maps-bw.csv) | Gen V field, then order in the event file |
| What picture does the fight match? | [47 Gen I classes and HGSS candidates](battles.md) · [Black's Table](battle-bw.csv) | Game class concerned |

Card, sprite and class numbers are independent. None of these statements add a graphic file to the mod. The mention of an HGSS equivalent does not imply availability in Black or compatibility of its animations.

## Field coverage of characters

On 223 Gen I maps, 208 people report actors. The 918 placements are divided into 719 human appearances, 36 Pokémon appearances and 163 appearances of objects. Rehearsals, masked states and variants are counted. The controlled player is charged separately.

| HGSS correspondence of 719 human appearances | Investments |
| --- | ---: |
| Same character named | 30 |
| Same category or occupation | 582 |
| Analogy to be examined | 91 |
| No successful candidate | 16 |

The 16 cases without a candidate cover eight cooks, five tamtors, Lorelei, Agatha and the old elongated man from Viridian City. The same Gen I sprite can have several roles. For example, Brock's graphics is also that of Human Bill. Their HGSS codes are respectively 373 and 235.

## Main characters

| Character | HGSS field | HGSS combat class |
| --- | ---: | ---: |
| Brock | 373 | 98 |
| Misty | 370 | 103 |
| Lt. Surge | 368 | 104 |
| Erika | 371 | 105 |
| Koga | 361 | 89 |
| Sabrina | 369 | 107 |
| Blaine | 374 | 108 |
| Giovanni | 385 | 124 |
| Blue | 375 | 110 |
| Bruno | 362 | 112 |
| Lance | 364 | 86 or 123 |
| Men's Rocket Grunt | 222 | 55 |

The [HGSS events witnesses](hgss.md)s and [examples of trainers](battles.md)s are used to control these values. The 51 Gen I placements with Rocket outfits share a candidate. The Route 24 recruiter in disguise maintains a distinct appearance before the fight.

## Native resources of Black

The [catalogue](bw.csv) distinguishes 759 2D field codes, 10 3D models and 30 codes without direct drawing. The 151 species of Kanto have a field entry. A species may require a special laying, such as Snorlax lying. The 55 Gen I categories linked to at least one code in the CSV include analogies and mod replacements.

For a named character, first consult the role in [the reading by appearance](hgss.csv). The column `sprite_1g` Black catalogue links generic appearances, sometimes with several candidates separated by `|`It is not enough to choose an identity. For example, the scientist 73 is suitable for a laboratory employee, but his or her association with a laboratory employee is not sufficient to determine the identity. `SPRITE_SUPER_NERD` I don't think it's possible to recognize Brock.

## Status of mod

- The event files contain 202 static placements in 56 zones. This count includes objects and excludes actors created during execution. It does not measure progress against the 918 Gen I placements.
- [laboratory](../../maps/plans/oaks-lab.json) already uses Oak (203) and Blue (202)-specific boards. [duel](../../mods/kanto/blue.lua) is a separate reference to Black's Class 103. The same number in HGSS is Misty.
- Visual control priority for named characters, special poses and 91 analogies. Separately check directions of walking, scale, colors and portraits in combat.

## Check the readings

From the root of the repository, run `python3 assets/sprites/verify.py`. With a local copy of [pokeheartgold to the audited revision](https://github.com/pret/pokeheartgold/tree/da82c9d3c31ead534cc587721d8ab383fc608006), add `--hgss /path/to/pokeheartgold` to also control constants and 76 cookies. These controls relate to data and references. They do not test the rendering in the game.

## Fan creations

**The four front portraits have been selected. In the field, 15 of the 16 appearances with no HGSS equivalents now have at least one visual track.** These results complement the HGSS columns. The survey lists publications and credits. No graphic file has been integrated. The rendering and animations in Black remain to be checked.

| Role | Proposed terrain | Face portrait retained |
| --- | --- | --- |
| [Lorelei](fans-elite-four.md) | PurpleZaffre, classic outfit and glasses. | Skidmarc25 |
| [Agatha](fans-elite-four.md) | PurpleZaffre, Let's Go variant. | Skidmarc25 |
| [Cookers](fans-overworld.md) | 8 apparitions. Three variants, one with a white toque. | Outside perimeter |
| [Retreaders](fans-overworld.md) | 5 apparitions. Red circus habit and green hair. | [Circus habit · Kyledove](fans-battle.md) |
| [Old man from Viridian City](fans-overworld.md) | 1 appearance. Elongated place not found in verified sources. | Demonstration of capture to be treated separately |
| Gambler | Kimono gray on [Pokéngine](fans-overworld.md). | [Sitting door · duncapham](fans-battle.md) |

The [comparison of the eight boards](fans-overworld.md) distinguishes variants, visible heights and pallets. The only appearance still without track is the old elongated man of Viridian City. These surveys concern the HGSS gaps. They do not validate the 91 analogies or the rendering in the engine.

For the same character, compare the costume and colours between the field and the portrait. The FRLG and Let's Go mentions can designate the character's design. Check separately the style of the pixels and the resolution of the board. Any Gen III graphic cover remains excluded.
