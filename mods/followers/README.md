# Pokémon Followers

The default launcher loads this mod. The first party slot follows on foot after
the first step on a map. An egg, an empty party or an unsupported species
shows no follower. Forms use the species' default appearance. A missing shiny
uses the normal sheet. The follower has no collision, dialogue or save state.

## Artwork

Source [PMD SpriteCollab](https://github.com/PMDCollab/SpriteCollab), local
snapshot. [Credits](credits.tsv) lists each source, artist and the license
recorded in SpriteCollab. See [license history](license_history/). Some
official graphics have unspecified terms. The repository requests credit
and non-commercial use. No portraits or battle animations are included.

Rebuild with Python and Pillow from the repository root.

    python3 mods/followers/import_sprites.py /path/to/SpriteCollab

The importer selects three poses for each cardinal direction. It removes
transparent margins and pads each pose without resizing or clipping. It
keeps one origin throughout the cycle. The DS palette allows 15 visible
colours. Check every pose against its source after rebuilding.

    python3 mods/followers/check_sprites.py /path/to/SpriteCollab

Frames use 32×32, 64×64 or 96×80 pixels. All use the same world units per
pixel. The first size allows up to 28 visible pixels across. Wider sprites
get more space behind the player. Followers replay the last one, two or
three steps depending on frame size. Code 180 supplies the walk commands.
Code 160 supplies the 64×64 texture layout. For 96×80 frames the field uploads one
pose at a time into an 8 KiB texture. The supplied shiny sheets of species
83 and 388 exceed the DS palette and require colour reduction.
The new object codes are 0x3800 + species and 0x3C00 + species for shinies.

The supplied snapshot has 636 normal and 635 shiny sheets for species 1–649.
Missing species are 514, 516, 520, 522, 523, 538, 558, 564, 565, 591, 592,
616 and 626. Species 588 lacks a shiny. Species 50 and 51 use Idle to keep their heads visible while following. Species 618 only has Idle for this purpose.
