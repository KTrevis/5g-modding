---
name: better-shinies
description: Create, revise, compare or restore custom shiny palettes by family in Better Shinies. Use for generation batches, feedback and integration of approved palettes. Excludes encounter odds.
---

# Better Shinies

Run commands from the root. Read [the mod](../../../mods/better-shinies/README.md) guide for format and dependencies. Basic species range from 1 to 649. Shapes with a separate palette require separate processing.

## Prepare the batch

- Check the active catalogue, current proposals and already validated instructions. Keep the successive versions under `build-atlas/shinies/<lot>/`. Keep the extracted sprites and the pages that contain them locally.
- For a generation, work in batches of about 25 to 35 species, without cutting off families. Complete the requested scope. For a retouch, limit the changes to the requested species. Check consistency with other branches and generations.
- Examine normal and official views before choosing a theme. Example for Turtwig, Grotle and Torterra.

```sh
python3 .agents/skills/better-shinies/scripts/slots.py 387 388 389
python3 mods/better-shinies/preview.py --only 387 388 389
```

The script gives the decimal indices and the number of pixels visible in each pose. An index can be used for both pupils and contours. To locate an ambiguous area, test a control color on this index in a temporary copy, then remove it.

## Design by family

1. Give each family a precise visual idea. Name the material, light or pattern, then decide where they appear. Consult in `palettes.json` the copper foliage of Chikorita, quartz and rubies of Sableye or Shelgon armor taken over on the wings of Salamence.
2. Choose the nuances by hand for the areas of the sprite. Check the indices for each evolution. Avoid generic gradients reused between families and automatic sorting by brightness. Automation is used to inspect, compare and test.
3. Protect the legibility of eyes, contours, belly and small patterns. Check shadows and reflections after conversion DS to 5 bits per channel. Distinguish the result from normal and official shiny to real size.
4. Keep an excellent official shiny when it's relevant. To use exactly its colors, use a `[species, index]` reference like Masquerain referencing Surskit. The source is the **official** palette before this mod. To share a custom shade, copy its hexadecimal value.

## Test and iterate

Keep a cumulative JSON of proposals. A rule replaces all the custom indices of the species. For a partial edit, start with the latest rule. The index 0 is transparent. The omitted indices keep the official shiny.

```sh
lot=build-atlas/shinies/essai
mkdir -p "$lot"
# After writing the rules to this file
python3 mods/better-shinies/preview.py --changes "$lot/propositions.json" --only 387 388 389 --build
cp -R build-atlas/shinies/atelier/changes/index.html build-atlas/shinies/atelier/changes/mod "$lot/"
```

- `--only` limits the display. The compiled module includes the entire catalog and proposals. The editor's export covers only the displayed species and does not automatically save anything.
- To restore a shiny, delete its rule. If it is already in the active mod, start with a **complete** copy of the catalog with all the retouches, remove the rule and use `--catalog "$lot/catalogue.json" --only … --build`. An omission in `--changes` only keeps the rule active. Include the restorations in the numbers displayed. Replace the generic labels with the French names.
- Each generation of the targeted preview re-uses `build-atlas/shinies/atelier/changes/`. Copy the page and folder `mod` into the batch before launching another preview. Do not change the main mod during testing.

Make two visual passes and correct weak results before presentation.

1. Compare the three front columns. Look for the shades too close, the repetitions between families, the ruptures between evolutions and the details that disappear. Try another direction for weak cases.
2. Review the corrected front and back versions. Check for back flats, shared colors and inverted shadows. Test sensitive cases in combat in Eidos. Use the isolated mod and capture in the batch folder.

```sh
printf 'mash field A 35\nwait battle_map 1\nshot preview\nquit\n' > "$lot/steps"
EIDOS_UI_SCRIPT="$PWD/$lot/steps" EIDOS_DEBUG_PARTY=387s:35 EIDOS_DEBUG_BATTLE="wild 389s 35" \
  ./scripts/game/play-test --mods "$PWD/$lot/mod" --window --layout one --screenshot-dir "$PWD/$lot"
```

Inspect the capture. Swap the species if necessary. Distinguish the controls of the workshop from the combats actually observed.

## Present and integrate

- Show in the chat only the new features, alterations and restorations of the tour, in Pokédex order, **Normal · Official shiny · New shiny**, with front and back views. Split large lists if necessary. Report the official palettes retained and the verification limits.
- After feedback, go back to the last cumulative lot. Preserve approved choices. If a request says "same theme", look for the exact reference before choosing the colors.
- After validation, integrate only the approved selection in `mods/better-shinies/palettes.json` by keeping the other rules and the national order. Update the official names in `preview.py`, the regions and themes in `preview.html`, the coverage in `test.mjs`, the numbers of README and the version of the `mods/quality-of-life` manifest if necessary. The module and the follower table are delivered by QoL.
- Run `./mods/better-shinies/build.sh`, `python3 mods/better-shinies/test.py` and `python3 mods/better-shinies/preview.py --all`. Check IDs, restores and diff. For identical catalogs in the same order, compare the WASM to the module tested with `cmp`. Keep the module recompiled with its sources.
