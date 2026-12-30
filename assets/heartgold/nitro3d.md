# Japanese HeartGold 3D Library

The import creates `hgss/3d/index.json` in the `heartgold/ipkj-v1/HGSS` folder. The catalogue paths are also the file paths in the Eidos virtual system. The key is `hgss/3d/<archive>/<member>.<format>`. For a standalone NitroFS file, the member is 0. The aliases each have their own key. The sheet numbers of the visual catalogue are never used as an identifier.

The 4,132 containers in the IPKJ inventory represent 41,440,152 bytes before the index. They include 2,226 NSBMD models, 1,157 NSBTX banks and 749 NSBCA, NSBTP, NSBTA, NSBMA and NSBVA animation files. The internal textures of the models remain in their TEX0 blocks. `textures` indicates the number of entries in this block. The converter isolates the containers included in the field and decompresses the 34 LZ11 members. It keeps the other data in the native Nitro format.

## References in a Kenon Plan

The compiler reads the same members in `extract/heartgold/raw`. The variable `KENON_HGSS_RAW` allows you to choose another IPKJ extraction. Kanto retouches already registered in Kenon retain priority.

- For a building of `a/0/4/0`, use the `model` field of the catalogue in `props[].model`. Its value is 49,152 plus the member number.
- For a furniture model in `a/1/4/8`, the base is 53,248. In total, 558 models have integrated textures. The other four remain accessible as files.
- For a field texture of `a/0/4/4`, add the texture number on three digits to the `terrain` field. For example, `hg003_022` selects entry 22 in bank 3. These identifiers work in ordinary field cells. Kenon's special 3D surfaces keep their own materials.
- To animate a model placed in the plan, use the optional field `"hgss_animations": {"53447": [192, 193, 194]}`. Each value refers to a member of `a/1/0/6`. The loop accepts an NSBTA, a NSBTP and a NSBCA maximum. Choose clips suitable for the skeleton and materials of the model. The configuration applies to all occurrences of the model that share the same pack. Two conflicting configurations fail to compile. Door opening animations remain independent.

A container available in the library does not automatically become a field object. In particular, cutscene models, color and visibility animations remain Nitro files. The model embedded in a map is a compiled copy. To modify this copy, rebuild the pack with Kenon and publish the patch of the pack via the [maps procedure](../../updates/README.md#edit-an-already-imported-heartgold-model). A patch of the virtual path only concerns the direct reads of this file.

## Offline verification

From the root of the repository with available local resources:

```sh
./scripts/assets/game-assets prepare
python3 assets/heartgold/test_nitro3d.py
cargo test --locked --manifest-path kenon/Cargo.toml -p kenon-core --bin kenon-map nitro3d_portable_library -- --ignored
```
