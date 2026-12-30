# Sprite sources and credits

This audit covers 334 tracked PNG and GIF files used as character art, references, field effects or badge sprites. It also checks the related trainer slots and item icons. It excludes screenshots, map textures, app icons and locally generated ROM galleries. A matching file identifies a source. It does not establish permission to redistribute the artwork.

## Trainers

| Files | Source and evidence | Usage notes |
| --- | --- | --- |
| [Lorelei](../../maps/plans/elite-four-lorelei.png) and [Agatha](../../maps/plans/elite-four-agatha.png) on the field | Exact files from PurpleZaffre’s [ULTIMATE Gen 4 Overworlds Pack](https://eeveeexpo.com/resources/609/), under `Zaffre's Overworlds`, entries `NPC_Z35_Elite_Four_Lorelei.png` and `NPC_Z36_Elite_Four_Agatha.png`. Field codes 12559 and 12560 point to `a/0/4/9` members 779 and 780. | Credit PurpleZaffre. The author asks users not to redistribute the pack. Confirm whether the two unchanged source sheets may be published separately. |
| Two [battle GIFs](elite-four-vs/) | Exact downloads of SkidMarc25’s [Lorelei](https://www.deviantart.com/skidmarc25/art/Lorelei-Generation-4-Style-Sprite-1372247045) and [Agatha](https://www.deviantart.com/skidmarc25/art/Agatha-Generation-4-style-Sprite-1372245781). The last frames supply the front and VS portraits. The Lorelei artwork is stored at double scale. | Both posts allow use with credit to **SkidMarc25**. |
| Four [vsTrainer PNGs](elite-four-vs/) | Exact matches to the Kanto folder of LordLucario35’s [Pokémon Essentials Transitions](https://eeveeexpo.com/resources/659/). The archive is `Battle Transitions.zip`, SHA-256 `01d084eb6125010f45a3bfe397bff09699cc07a697da3b1aac0dbf72ccc4c109`. | LordLucario35 offers the graphics for use in games. These are references. No runtime use or explicit standalone redistribution terms found. |
| [Red VS](red-vs/red-vs.png) | [MasterDVD007’s post](https://www.deviantart.com/masterdvd007/art/Pokemon-HG-SS-VS-Trainer-Red-138983042) credits **Da-Suspect** for the eyecatch. All 3,341 opaque pixels match the published PNG at the [documented crop](red-vs/README.md). | No reuse terms found. The post does not assign individual parts of the composite. |
| [Red and Blue throwing poses](red-vs/backs.png) | All RGBA pixels match [mid117’s original sheet](https://www.deviantart.com/mid117/art/%5BRequested%5D-PKMN---Red-And-Blue-Backsprite-859939549), published November 1, 2020. The PNG encoding differs. [The encoder](red-vs/build.py) reproduces back slots 7 and 8 and Red’s separate VS assets. | The artist requests credit to **mid117** when using the sprites. |
| [Oak VS](oak-vs/oak.png) | Project notes record OpenAI image generation followed by hand edits. [The converter](../heartgold/portraits.py) produces VS members 70 and 71. | The battle front is separate, from HeartGold’s introduction. |

The old man’s back texture and palette (`a/0/7/3` members 49 and 55) are a project adaptation of Black’s throwing pose. The former Viridian notes describe a new head and jacket based on field NPC 69. The HGSS field reference credited to Dragoon did not include a back pose.

For local ROM conversions, consult the [field sources](../heartgold/sprites.tsv), [battle and VS sources](../heartgold/portraits.tsv), [sequel recipes](../../updates/generators/recipes.json) and [historical sheet credits](hgss/README.md). Bruno and Lance now use HeartGold VS members 140 and 148 from `a/1/0/9`.

## Unova followers

The [312 individual credits](../../mods/followers/credits.tsv) record the source filenames and the credits from each archive’s `info.xml`. Rebuilding with the [importer](../../mods/followers/import_sprites.py) in the order below reproduced every PNG byte for byte and the complete credits table. Neither archive specifies a redistribution license for the individual PNGs.

| Download | Local outputs | SHA-256 of downloaded mod |
| --- | --- | --- |
| [TooManyLuigis, Generation 5 Follower Sprites](https://forums.pokemmo.com/index.php?/topic/100899-generation-5-follower-sprites-v21b-updated-for-2023/) | 284 sheets, species 495–570 and 572–637. The thread says 2.1b. The archive says 2.1 and credits TooManyLuigis, Billla and CrissCy. | `ae3a2f3051860ba479215b2dc15ae171bdd9f28ea235d45672cd58abcdacc9df` |
| [Kuplion, Complete PokeMMO Followers](https://forums.pokemmo.com/index.php?/topic/138391-complete-pokemmo-follower-sprites-updated-and-fixed-version-legendary-and-forms-included/) | 28 sheets, species 494, 571 and 638–649. Version 1.1.5 credits Kuplion, TooManyLuigis, Mortedesu, Billla, CrissCy and Game Freak. | `9982cf4d0c94ed521e2aad9c1a1cebe2287ba9878e1acd368567a600469fcefd` |

The first archive links to [Billla’s earlier release](https://forums.pokemmo.com/index.php?/topic/74603-generation-5-follower-sprites/). The [updated thread](https://forums.pokemmo.com/index.php?/topic/100899-generation-5-follower-sprites-v21b-updated-for-2023/) also credits Mortedesu, IMI and budadeth. Pack credits cover compilation and edits. They do not identify the original artist of every pose.

### Earlier artwork

[WolfPP pointed out earlier credits](https://forums.pokemmo.com/index.php?/topic/100899-generation-5-follower-sprites-v21b-updated-for-2023/page/3/) in 2020. [Pokegirl4ever’s 2011 collection](https://www.deviantart.com/pokegirl4ever/art/Completed-pokemon-Unova-overworlds-212553542) asks for individual artist credit. The [58 possible earlier attributions](../../mods/followers/earlier-credits.tsv) are leads for the normal artwork only. They do not establish authorship of the shiny palettes, sparkles or later edits.

For each species, the comparison used the first front, left and back frames in the source mod. Each frame was cropped to its visible bounds, padded by two pixels on grey and scaled by 900/1171 to match the published JPEG preview. A candidate required at least two of the three views to match the expected species area with normalized color correlation of at least 0.80. Shared game art and later edits can give similar results. The other 98 species have no earlier attribution from this check.

## Other graphics

- The project team created the [eight badge PNGs and matching GLBs](../../maps/badges/kanto/) for V1. [The importer](../../maps/badges.py) converts them for the game.
- The project team drew [flight wings, burrow dust and pond splash](../../mods/kanto/sprites/) for the ambient wildlife system. The [field table](../../mods/kanto/eidos/tables/overworld.txt) assigns codes 0x3700–0x3702.
- The [Kanto item table](../../mods/kanto/eidos/tables/item_icons.txt) identifies the Bike Voucher, Poké Flute and Link Cable as mod artwork. The [Link Cable](../../mods/kanto/tools/link_cable.py) and [NavDex](../../mods/navdex/tools/item.py) have drawing scripts. Other items can reference native icons without storing an image.
