# Pokémon Followers

The default launcher loads this mod. The first party slot follows on foot, one
cell behind and at the player's own pace, as in HeartGold. It appears after the first step
when a door or a warp leads to the map. After a load it already stands behind the
player, or beside if there is no room. When the player jumps a ledge it walks to the
edge, then hops over during the next step. An egg, an empty party or an unsupported species
shows no follower. Forms use the species' default appearance. The follower has no collision, dialogue or save state.

## Artwork

Species 1–493 use Black's field sprites (`a/0/4/9`) and shiny battle
palettes (`a/0/0/4`). Run `./scripts/assets/game-assets followers` with Black's extracted
data to build `kanto.followers` without HeartGold. The full Kanto setup
also runs this step and still needs HeartGold for other assets.

Local builds and Kanto updates use the same [generator](../../updates/generators/followers.c).
Updates compile it to WebAssembly and run it on the player's device.
The [recipe](../../updates/generators/followers.inc) selects the default
form, aligns side views and maps shiny battle colours to field slots.
The signed differences between packed BGR555 values preserve the previous
HeartGold field shades. Six-pose sprites mirror the west steps for east.
The `hgss` tag in [overworld.txt](eidos/tables/overworld.txt) selects the
indexed [pack format](../../eidos/docs/game-tables.md#overworldtxt).
The resulting eight poses and both palettes match the previous pack byte
for byte. The download contains no follower pack.

The 312 Unova sheets come from two [PokeMMO](https://forums.pokemmo.com/) mods. Shinies
carry sparkles.

- [Unova Follower Sprites Shiny Animate (JUMP)](https://forums.pokemmo.com/index.php?/topic/100899-generation-5-follower-sprites-v21b-updated-for-2023/)
  2.1 by TooManyLuigis, Billla and CrissCy supplies 284 sheets. The forum calls the update 2.1b.
- [Complete PokeMMO Followers](https://forums.pokemmo.com/index.php?/topic/138391-complete-pokemmo-follower-sprites-updated-and-fixed-version-legendary-and-forms-included/)
  1.1.5 by Kuplion and others supplies Victini, Zoroark and species 638–649.

[Credits](credits.tsv) lists each source file and its pack credits. See the [source audit](../../assets/sprites/sources.md#unova-followers) for archive hashes and possible earlier artists. Neither mod states reuse
terms. The [license history](license_history/) covers the PMD SpriteCollab
sheets used by earlier versions.

Rebuild the Unova sheets with Python and Pillow from the repository root. The first pack holding
both sheets of a species wins.

    python3 mods/followers/import_sprites.py \
      /path/to/unova/sprites/followsprites /path/to/complete/sprites/followsprites
    python3 mods/followers/check_sprites.py

For the indexed field palettes, see
[Better Shinies](../better-shinies/README.md#shiny-followers).

The field plays idle, step, idle, step. The importer stands each direction on
its lowered pose and hops on the raised one. It aligns the feet with the
player's, as HeartGold does. Unova species in `HOVER` float by 1 or 2
pixels. The DS palette allows 15 visible colours. Closest colours are merged
beyond that.

Frames use 32×32 or 64×64 pixels. The engine also accepts 96×80. All use the
same world units per pixel. Followers replay the last one, two or three steps depending on frame size. Code 180 supplies the walk commands.
Code 160 supplies the 64×64 texture layout. For 96×80 frames the field uploads
one pose at a time into an 8 KiB texture.
The object codes are 0x3800 + species and 0x3C00 + species for shinies.
All 649 species have normal and shiny variants.
