# Texture memory for the people of the field

A field gives its textures three banks of VRAM (384 KiB) and its palettes one
(16 KiB). The map, its props and the sprite sheets of its people share them.
The game's own zones fit. A mod that adds people with sheets of their own can
fill the memory, and the game does not check.

## What went wrong

- `FLDMMDL_BLACT_AddVramSlot` returns -1 when the manager has no room. The
  game lists the sheet with slot 0xFFFF. The first person drawn from it reads
  past the slots: a bus error, or a division by zero in the frame lookup.
- When the field ends, `FLDMMDL_BLACT_DeleteVramSlot` frees the keys it finds
  past the slots. That breaks the manager's lists of free blocks. The next
  window that closes can then loop forever in
  `NNSi_GfdMergeAdjacentFreeBlocks`.
- The table of sheets has 32 lines. Sheets past the last one were loaded but
  never listed, so their people stayed invisible.

## What the port does

`stubs/ov/patch_ov021_fldmmdl_blact.c` replaces four functions of
`fldmmdl_blact.c`:

- A sheet first goes to memory the DS does not have: 128 KiB behind the
  texture banks and 16 KiB behind the palette bank (`sdk/field_vram.c`,
  `bw_vram_spare` in `sdk/dsmem.h`). With followers enabled, sheets with
  a single 16-colour palette can overflow into host memory. Other sheets
  retain the game's allocation fallback.
- The table has 64 lines, as many as the field has people and image slots.
- A sheet that finds no room anywhere is dropped. Its people are not drawn,
  the game goes on, and the log says
  `eidos: no texture memory left for the overworld sprite N: it is not shown`.

The largest followers have twelve 96 × 80 poses in main memory. The field
uses one 8 KiB texture outside the emulated banks for the active pose. The
`BILLBOARD_SetElemCell` hook in `tools/dsaddr.py` uploads the selected pose
with a 128-pixel stride and sets the quad size to 256 units per pixel.
The allocation key identifies the follower until the image is freed.

The renderer can read up to 64 additional images. Each image pairs a
texture ID in 0xFFC0–0xFFFF with a palette ID in 0x1F00–0x1F3F. This
palette range lies past the six physical banks. The decoder only reads an
allocated pair for 4-bit textures. It includes the uploaded pixels and
palette in the regular texture cache key. Releasing a slot or resetting the
field frees the image.

The renderer sees the spare memory only while a sheet is in it. A bank that
the game maps at the same place comes first. The encounter effects do this
with bank D, so sprites in the spare memory can show wrong textures during
the battle transition.

## The badge case

The case of a region's badge cut-in has about 140 KiB of textures, more than
a town leaves free. They never enter the texture memory. Their palette IDs
are 0x1800 to 0x1EFF, past the physical banks and before the followers', and
the renderer reads both texels and colours from the model
(`bw_badge_cutin_texture` in `sdk/badge_cutin.c`). The model itself loads in
a heap of its own, in the 16 MiB the port maps as main memory.

## Limits

- The emulated texture address space remains 512 KiB. Extra field images use host memory.
- A field still has 64 people, the player included.

`tests/test_dsmem.c` checks the mapping and the allocator.
