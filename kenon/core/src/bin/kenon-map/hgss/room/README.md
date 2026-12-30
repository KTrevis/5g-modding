# HeartGold indoor surfaces

[extract.py](extract.py) reads the supplied Japanese HeartGold archive in
[assets/models/hgss](../../../../../../../assets/models/hgss/README.md).
Each entry lists the Kenon suffix, the member of `a/0/4/4`, and the original
Nitro texture name. For example, `hg_i_panel` comes from `red_h_kabe1` in
`43.nsbtx`. Run the following command at the project root with Python 3.

```sh
python3 kenon/core/src/bin/kenon-map/hgss/room/extract.py
```

The script uses the standard library. It decodes the original two-bit and
four-bit texels and their BGR555 palettes. It keeps all used colour indices
and pads the palette to 16 entries. Kenon takes opaque, 64 × 64 indexed PNGs
with eight bits per pixel.

The room mesh restarts floor UVs at each tile and wall UVs at each panel.
The script fits each floor motif into 16 × 16 pixels and each wall motif
into 16 × 32 pixels using nearest-neighbour sampling. Smaller tiles repeat at
their original scale. Rugs keep their native period for `tiled_carpet`.
For `rugred` and `rugpur`, only the center repeats. The mesh places the two
bands at the outer edges, even when the rug spans multiple texture sheets.
The bottom 16 × 16 square of Cerulean's `ha_j_yuka1` supplies the repeating
pool surround without the fade into the back wall.

## Matching sources

Check room references in the supplied `gen4-johto` atlas. The following
examples identify the corresponding places and floors.

```sh
./scripts/maps/pokemaps-cli screenshot gen4-johto --interior celadon-department-store --floor 1f
./scripts/maps/pokemaps-cli screenshot gen4-johto --interior saffron-gym --floor area
```

| Kenon suffix | Reference motif |
| --- | --- |
| `wood`, `panel` | Pallet Town house floor and wall |
| `oak` | Oak's Laboratory parquet |
| `dep1`, `depgr`, `depw` | Celadon Department Store, floors 1–3 |
| `dep2`, `deppu` | Celadon Department Store, floors 4–5 |
| `dep3`, `depbl` | Celadon Department Store roof |
| `gaz`, `gfu` | Cerulean and Fuchsia Gyms |
| `gve`, `gvi` | Vermilion and Viridian Gyms |
| `mft` | Saffron Dojo |
| `muse`, `club` | Pewter Museum and Vermilion Fan Club |

Other names describe intended use or appearance. Some Kanto rooms and floors
have no equivalent in HeartGold. Their plans combine compatible indoor
materials from different buildings. The atlas identifies matching motifs,
while the archive supplies the pixels.
