# Sprites and portraits HeartGold in Eidos

The client installs the index in `heartgold/ipkj-v1/HGSS/hgss/sprites.json`. Each identifier designates the graphic member number in the original IPKJ archive. It remains stable when the mods list changes. The import keeps the raw archives and Kanto resources installed previously.

## Character in the overworld

Choose a free mod code between `0x3000` and `0x3EFF`. Copy the member’s `like` field in the index. For the member 165 of `a/0/8/1`, add this line to `eidos/tables/overworld.txt` in the mod.

```text
0x3200 = hgss:165 like 0x0D
```

Then use the `0x3200` code for the NPC. `hgss:` references are reserved for mod codes to preserve native characters.

The 832 BTX0 members are available under `hgss/overworld/<id>.png`. The 175 characters in standard walking format have twelve poses. The 574 followers have eight 32-pixel poses or six 64-pixel poses. For large followers, Black displays the third direction in mirror for the fourth. The other 83 resources use their first fixed pose. Special animations remain in the raw archives. Check the supports and orientation in play before publishing a new NPC.

## Combat and VS VS banner

Create `eidos/tables/hgss_portraits.txt` in mod. Each line gives the type of portrait, the target location in Black and the IPKJ source member.

```text
battle 7 = 230
vs 6 = 100
```

- `battle` accepts blocks 2 to 94 of `a/0/7/2`. Block 7 replaces members 56, 57 and 63 with `hgss/battle/230/{0,1,7}` files. The table of the game combines the trainer classes with these blocks. All the trainers in the same block see the modification. The 129 sources of `a/0/5/8` are numbered from 0 to 640 per step of 5.
- `vs` accepts `a/1/8/0` locations 2 to 21. Location 6 replaces members 6 and 28 with `hgss/vs/100/{0,22}` files. The index lists 29 portraits of `a/1/0/9` with associated palette and cell.

The converter uses the first cell of animated portraits. The double portrait 510 shares the first palette of 16 colors. The specific placements and retouches of the old Kanto portraits remain active as long as the mod does not replace their location.

## Updates and audits

The text tables are part of the mod. The image fixes use the `hgss/...` paths of the library. Eidos reads the latest version mounted for each file and combines the images and the palette together. Remove the line from the table to return to the previous portrait when restarting.

After `./scripts/assets/game-assets prepare`, run `assets/heartgold/test_sprite_library.py` with the HeartGold cache Python and `requirements.txt` dependencies.
