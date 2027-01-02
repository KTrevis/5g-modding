# Quality of Life

Open **Settings → QoL** from the title screen. Infinite Rare Candy and Party Exp. Share start off. All other switches start on. Restart the game to apply changes.

- **Masuda Ditto** gives up to five extra shiny rolls when either parent is a Ditto from another Trainer. Different languages still grant the usual bonus when this switch is off. The bonuses never stack.
- **Better Shinies** applies [350 custom shiny palettes](../better-shinies/README.md) to battles and matching followers. On by default. Restart after changing it. It does not affect shiny odds.
- **Infinite Rare Candy** gives you one reusable Rare Candy (ID 677) per save when you regain control in the field. Look in Medicine. In single-screen mode, select a Pokémon and choose how many levels to gain. Up and Down adjust by one, Left and Right by ten. Press A to confirm or B to cancel. The game checks moves at each level and stops at an evolution or level 100. The candy stays in the bag. Switch it off and restart to remove it from the bag. Switch it back on and restart to restore it. A held or stored candy is removed when it returns to the bag while the option is off. Shops refuse this candy. Ordinary Rare Candies still work and sell as usual.
- **Party Exp. Share** gives each battle-ready Pokémon that would otherwise earn no Exp. 50% of what it would earn by fighting. Reserves that earn Exp. this way also receive the full effort values (EVs) for the defeated Pokémon. No held item is required. Existing rewards, including those from a held Exp. Share, stay unchanged. Level caps still apply.
- **Normal menu speed** pauses fast-forward in menus and choice prompts.
- **Toggle running** makes B toggle running when no preference is saved.

## Recover a sold Infinite Rare Candy

1. Update both Eidos and Quality of Life. Enable **Settings → QoL → Infinite Rare Candy** and restart the game.
2. Load your existing save and return to the field. Once you can move, check **Bag → Medicine**. Make room there if the pocket is full.
3. Save again. You do not need to switch the option off first.

If a Pokémon in your party, a PC box or the Day Care holds the candy, take it back from that Pokémon. The game skips delivery while it can find a copy or cannot check every location. It does not remove existing duplicates. Old saves do not distinguish a sale from a discard, so either loss qualifies for recovery on load. You keep any money from a past sale.

## Building the module

[Better Shinies](../better-shinies/README.md) provides the C source and palette
data for `mod.wasm`. Run `python3 mods/better-shinies/test.py` from the repository
root to rebuild a temporary copy and compare it with the shipped module.

## Profile defaults

Eidos reads [profile-defaults.ini](profile-defaults.ini) from active mods when it selects the mod list at startup or restart. Plasma is the default until you choose a theme in Layout. QoL skips preparing 3D battle maps at startup unless you saved another choice. The first battle in each area may take longer to load. Eidos already defaults to holding the fast-forward key for 2× speed. Change both under Controls.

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
