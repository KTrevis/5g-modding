# Quality of Life

Eidos reads [profile-defaults.ini](profile-defaults.ini) from active mods when it selects the mod list at startup or restart. The preset selects Kosmos, toggles running with B, skips battle model preparation and uses hold for 2× fast-forward.

Player choices in the profile or settings screen take priority. For a setting with no saved choice, the last mod with a valid value wins. Saving unrelated settings leaves these defaults out of the profile. Removing a preset restores the Eidos defaults for those settings on the next launch.

Any mod can provide a file with the same name. The engine accepts only the following options. It ignores other sections, including key bindings and network settings.

| Section | Key | Values |
| --- | --- | --- |
| layout | ui_theme | kosmos, plasma, harmonia |
| controls | run_mode | hold, toggle |
| controls | fast_forward_mode | hold, toggle |
| controls | fast_forward_speed | 2x, 3x, 4x, max |
| controls | fast_forward_sound | normal, sped up |
| extras | battle_models | 0 ask, 1 prepare, 2 skip |
| extras | instant_text | off, on |

Hidden launcher sessions with a disposable save select Kosmos and skip battle model preparation even without this preset. These two test settings prevent the first-run prompts from blocking automation.

The manifest also lists UI recipe names in `normalSpeedScreens`. Fast-forward pauses on those screens. The special entry `@choice` covers prompts within a scene. Eidos combines up to 128 distinct entries from active manifests at load time. Each name can use up to 63 UTF-8 bytes.
