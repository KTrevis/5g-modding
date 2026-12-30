# HGSS street textures

Run `./scripts/assets/game-assets prepare` to rebuild the 18 indexed PNGs from IPKJ.
The [recipes](../../../../../../assets/heartgold/streets/recipes.json) name a bank
in `a/0/4/4` and three strips of 32, 16 and 16 rows. Each strip specifies the
source texture, quarter turns, then vertical and horizontal offsets. Palette
entries select the nearest sorted source color and add an RGB correction.
For 16 sheets the atlas sampling also needs a compressed XOR correction
to the pixel indices. Verify the SHA-256 of the indices followed by the palette.
These are reconstruction recipes. The atlas alone does not establish a unique
original texture for every strip.

Historical reference: the supplied offline `pokemaps-cli` atlas, region `gen4-johto`, at 16 pixels per tile. The table gives absolute pixel coordinates, starting at the top left. The Saffron texture crop starts eight tiles north of the aligned city plan.

Each PNG stores a repeating 64 × 64 indexed sheet with at most 16 colors. Town samples ending in `_edge` occupy rows 32–47 of the matching road sheet. For Pewter and Celadon sidewalks skip the first 6 and 5 edge rows respectively. For Saffron roads use the first 12 rows. Resize these strips to 32 × 16 with nearest-neighbor sampling before repeating. The Lavender edge goes with `hg_lavbrick`. Both Vermilion brick directions share the east–west strip.

`hg_sa_tile` uses the sidewalk palette at 80% brightness. For `hg_sa_fence` the blue part of the railing is rotated and doubled along its length. Index zero is transparent. The PNGs keep HeartGold's mint lawns. The compiler repaints those shades (`lawn` in `btx.rs`) to match the green meadows. The mesh code positions the railings at sidewalk boundaries.

| Sample | Town | X | Y | Width | Height |
| --- | --- | ---: | ---: | ---: | ---: |
| `hg_ce_path` | Celadon | 18687 | 3790 | 64 | 64 |
| `hg_ce_path_edge` | Celadon | 18982 | 4014 | 32 | 16 |
| `hg_ce_walk` | Celadon | 18599 | 4238 | 32 | 16 |
| `hg_ce_walk_edge` | Celadon | 19032 | 3638 | 32 | 16 |
| `hg_fu_path` | Fuchsia | 18912 | 6516 | 32 | 32 |
| `hg_fu_path_edge` | Fuchsia | 18977 | 6722 | 32 | 16 |
| `hg_grass` | Cerulean | 20544 | 1696 | 32 | 32 |
| `hg_lavbrick` | Lavender | 22080 | 3744 | 32 | 32 |
| `hg_lavender` | Lavender | 22256 | 3632 | 32 | 32 |
| `hg_lavender_edge` | Lavender | 22249 | 3571 | 32 | 16 |
| `hg_pave` | Cerulean | 20176 | 2102 | 32 | 32 |
| `hg_pave_edge` | Cerulean | 20256 | 1846 | 32 | 16 |
| `hg_pewter` | Pewter | 16248 | 1264 | 32 | 32 |
| `hg_pewter_edge` | Pewter | 16128 | 1264 | 32 | 16 |
| `hg_sa_cover` | Saffron | 20304 | 3226 | 32 | 32 |
| `hg_sa_edge` | Saffron | 20288 | 3188 | 32 | 16 |
| `hg_sa_fence` | Saffron | 20512 | 3296 | 16 | 16 |
| `hg_sa_path` | Saffron | 20288 | 3280 | 32 | 32 |
| `hg_sa_walk` | Saffron | 20516 | 3197 | 32 | 32 |
| `hg_ve_dirt` | Vermilion | 20609 | 4738 | 32 | 24 |
| `hg_ve_dirt_edge` | Vermilion | 20613 | 4724 | 32 | 16 |
| `hg_ve_ew` | Vermilion | 20498 | 4970 | 32 | 32 |
| `hg_ve_ew_edge` | Vermilion | 20498 | 4954 | 32 | 16 |
| `hg_ve_ns` | Vermilion | 20376 | 4858 | 32 | 32 |
| `hg_ve_sand` | Vermilion | 20250 | 4884 | 32 | 32 |

## Cycling Road

The [bridge](../../../../../../maps/docs/route-17.md) uses HeartGold land models and their original texture bank. Only the approaches on Routes 16 and 18 use the repeating hg_cy_gate sheet, sampled at (17616, 4574) over 64 × 16 pixels in the Johto atlas.
