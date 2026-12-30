# Audio HeartGold for mods

The client reads the two SDATs of the local IPKJ ROM after import. The `heartgold/ipkj-v1/HGSS/wb_sound_data.sdat/` library keeps the 4,199 files referenced in the FAT tables. Several sequences can share a file. The 2,201 sequences, 1,078 banks and 1,078 sample archives correspond to the non-empty INFO entries. These numbers include effects, silences, aliases and test entries. The import does not check the sound rendering of each sequence. The client adds about 16 MB of audio data to the disc.

Use the original INFO number. The number assigned after merging depends on the order of the mods. The library will load after Kanto and thus keep the old Kanto numbers. The mods then loaded must use names.

| Resource | Main archive | PBR archive |
| --- | --- | --- |
| Sequence | `HGSS:SEQ_<id>` | `HGSS:PBR_SEQ_<id>` |
| Bank | `HGSS:BANK_<id>` | `HGSS:PBR_BANK_<id>` |
| Samples | `HGSS:WAVE_<id>` | `HGSS:PBR_WAVE_<id>` |

In a Lua field callback, pass the name to `Mod.Game.PlaySound` for effects or
`Mod.Game.ChangeMusic` for field music. Both accept integers and return false for
missing sequences or incompatible players. Check the player in `sdat.txt`.
IPKJ players 1 and 7 map to Black player 0. Players 3–6 map to 1–4. Player 2
uses 5 for jingles. Special entries from player 0 use 1. Other mods can also
use names in the `bank=` and `wavarc=` fields of `sdat.txt`.

## Settings distributed with maps

Edit `mods/kanto/wb_sound_data.sdat/hgss.txt`. Example on field silence:

```text
seq SEQ_1001 = - bank=BANK_702 volume=24 cpr=30 ppr=64 player=0
```

The command replaces all settings of this HGSS entry. The dash keeps the local file. Use a bank from the same library, without the `HGSS:` prefix. Optional fields take the default values of the SDAT declaration (volume 127, cpr 64, ppr 64, player 0). Explicitly give each value to avoid unintentional change. The first three fields accept 0 to 127. The player accepts 0 to 5. Remove the line to return to import values. The last configuration file loaded after HGSS prevails. A syntax error or missing reference invalidates the file. The imported settings remain active.

The settings only apply to `HGSS:` entries. Kanto’s own sequences remain independent. The SSEQ, SBNK and SWAR files remain local. The update channel only transmits the configuration.

## Verification

From the root, run `./scripts/assets/game-assets prepare` and then `python3 assets/heartgold/test_audio_library.py`. The Eidos `test_vfs_sdat` and `lua_objects` tests cover settings and Lua names.
