# Pokémon Followers

The default launcher loads this mod. The first party slot follows on foot, one
cell behind and at the player's own pace, as in HeartGold. It appears after the first step
when a door or a warp leads to the map. After a load it already stands behind the
player, or beside if there is no room. When the player jumps a ledge it walks to the
edge, then hops over during the next step. An egg, an empty party or an unsupported species
shows no follower. Forms use the species' default appearance. The follower has no collision, dialogue or save state.

## Artwork

Species 1–493 use the Japanese HeartGold archive `a/0/8/1`. Run
`./game-assets prepare` to build the local `kanto.followers` pack.
Kanto updates use the same [generator](../../updates/generators/followers.c)
compiled to WebAssembly. It runs on the player's device. The pack contains eight
poses and both palettes for each default form. Without it, only species
494–649 can follow. No HeartGold graphics are included in the download.

The 312 Unova sheets come from two [PokeMMO](https://forums.pokemmo.com/) mods. Shinies
carry sparkles.

- [Unova Follower Sprites Shiny Animate (JUMP)](https://forums.pokemmo.com/index.php?/topic/74603-mod-5th-gen-follower-sprites/)
  2.1 by TooManyLuigis, Billla and CrissCy supplies most species.
- [Complete PokeMMO Followers](https://forums.pokemmo.com/index.php?/topic/138391-complete-pokemmo-follower-sprites-updated-and-fixed-version-legendary-and-forms-included/)
  1.1.5 by Kuplion and others supplies Victini, Zoroark and species 638–649.

[Credits](credits.tsv) lists the source of each sheet. Neither mod states reuse
terms. The [license history](license_history/) covers the PMD SpriteCollab
sheets used by earlier versions.

Rebuild the Unova sheets with Python and Pillow from the repository root. The first pack holding
both sheets of a species wins.

    python3 mods/followers/import_sprites.py \
      /path/to/unova/sprites/followsprites /path/to/complete/sprites/followsprites
    python3 mods/followers/check_sprites.py

For the indexed HeartGold palettes, see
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
