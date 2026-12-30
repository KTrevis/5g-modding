# Local Atlas

Open index.html in a browser. On macOS, double-click pokemaps.command at the repository root.

- Choose a map from the menu. Unova is displayed by default.
- Use the wheel, + and - buttons or two fingers to zoom in.
- Drag the map to move. "Fit map" restores the full view.
- On the 10 compatible maps, click on an arrow to enter or choose a place in "Interiors". The numbers group the close entries. Click to zoom in or choose a location if multiple entries overlap.
- Choose a room or a floor from the second menu. Use "← Map" or Escape to return. Clear the "Entrances" checkbox to hide markers.
- Add the page to the favorites to find the selected region.

The viewer displays the background of the 17 maps of the [PokéMaps catalogue](https://pokemaps.net/maps). The names of the interior remain in English. Interactions with the objects, encounters and site records are not included. Available plans vary according to the game. Galar's Wild Lands are an annex plan attributed to Desperative (MMD port, © Nintendo / Creatures / GAME FREAK). The images remain the property of their authors.

## Reconstruction after a Git clone

The atlas folder is local and ignored by Git. From this directory, run `uv run import_maps.py` with an Internet connection. The macOS launcher automatically does so if the catalog is missing. The script reuses the images present. To re-make a complete import, rename the atlas folder beforehand. The PokéMaps public index format can change.

## CLI for agents

From the root, use `./scripts/maps/pokemaps-cli` with uv. After the first loading of Pillow and atlas, the commands work with `UV_OFFLINE=1`. They read local files without opening the browser. In a worktree without local atlas folder, the launcher uses the one of the main repository. In a decompressed archive, replace `./scripts/maps/pokemaps-cli` with `uv run cli.py`.

```sh
./scripts/maps/pokemaps-cli regions
./scripts/maps/pokemaps-cli info gen3-kanto
./scripts/maps/pokemaps-cli screenshot gen3-kanto --overview --out build-atlas/overview
./scripts/maps/pokemaps-cli interiors gen3-kanto --bounds 1000,4100,1500,4600
./scripts/maps/pokemaps-cli screenshot gen3-kanto --bounds 1000,4100,1500,4600 --grid 16 --with-interiors --out build-atlas/zone
./scripts/maps/pokemaps-cli screenshot gen3-kanto --interior pallet-town-story-homes --floor players-house-1f
```

- Each command returns JSON to stdout. An error gives a non-zero code. For a capture, open the absolute path `image`. File `manifest.json` takes the result. Without `--out`, the CLI creates a temporary folder. Reusing a folder replaces files with the same name.
- The `x0,y0,x1,y1` bounds use native pixels from the top-left corner. The right and bottom edges are exclusive. The width is x1 - x0. The axes go to the right and bottom. On one floor, the origin is that of its own plane.
- `--overview` limits the large side to 1,600 pixels. To move from preview to map, apply to each axis the formula `start + pixel × (end − start) / image_size`. A native capture is limited to 32 million pixels. Cut the large areas.
- `--grid N` adds a copy with lines every N pixels from the absolute origin. The value of N is to be chosen. `tile_px` and `tile_grid` describe the storage of the images. They do not give the move step in the game.
- `anchor` indicates the location marker in rounded absolute pixels. `offset` indicates its position in the rectangle before reduction. A place can group several doors. An empty table means that no reference is indexed in the area.
- `--with-interiors` adds previews of rooms under `interiors/<location>/<floor>.png`. For native resolution, use `--interior` and `--floor` with returned identifiers. Without floor, the CLI selects the foreground available.
- To test without atlas, launch `uv run --with pillow python -m unittest discover -s pokemaps`.
