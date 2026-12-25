# Cinnabar Island Manor

[Progress](walkthrough.md) · [Island and gym](cinnabar-island.md) · [Lua scenario](../mods/kanto/mansion.lua)

## Walkthrough

The coordinates are local on each floor. The planes are original. The side stairs use native transitions.

| Map | Trajectory to key |
| --- | --- |
| [735 · Ground floor](../maps/plans/pokemon-mansion-735.json) | Enter by 726, door 3. Press the statue in (11,20). Cross in (13,18). Go up to the right in (17,8). |
| [736 · First floor](../maps/plans/pokemon-mansion-736.json) | Turn off the statues in (12,12) to pass in (15,14), or keep the eyes on and pass in (15.23). Go up in (23,8). |
| [737 · Second floor](../maps/plans/pokemon-mansion-737.json) | Turn on the eyes in (9,16) if necessary. Cross in (11,18). On line 23, jump by the big breach (x 9 to 12) to land in 735 (23,19). The little one (x 19 to 20) returns in 736 (21,24). |
| [738 · Basement](../maps/plans/pokemon-mansion-738.json) | From the east corridor of the 1F, descend to the left (23.8). Turn off (10.15), pass (12.17), turn on (15.20), cross (18.22). Take the key (23.21). |

- Nine statues control six shutters. The switch lights the face of the statue [red](../build-atlas/refonte/mansion-switch/statue.mp4) or [blue](../build-atlas/refonte/mansion-switch/statue-blue.mp4). The camera then pans to the nearest shutter. Every shutter on that floor moves at the same time. Other floors restore the circuit state when entered.
- The shutters and service bolt use Black’s door model 40985. The maps leave each gap passable. Lua controls the collision and slides the recessed panels into the adjacent wall. Keep the model pivots in [the script](../mods/kanto/mansion.lua) aligned with the four floor plans.
- [Ground floor](../build-atlas/kanto-polish/mansion/hall.mp4) and [library](../build-atlas/kanto-polish/mansion/library.mp4) show both crossing directions relative to the walls. [Attic](../build-atlas/kanto-polish/mansion/attic.mp4) and [basement](../build-atlas/kanto-polish/mansion/basement.mp4) show two successive presses. The [service bolt](../build-atlas/kanto-polish/mansion/bolt.mp4) only opens from the east.
- Go up by (7.8). In the corridor of the 1F, pull the lock from (21.24). Exit south with or without key. Returning to the island only erases `mansionSwitch` and `mansionLatch` for this scenario.
- The key uses `items.secretKey` (661), a copy of the Basement Key (476). The full bag leaves the capsule in place. A key already present does not give duplicates. The collection records `gotSecretKey`. The gym checks the Bag.
- The other nine capsules give Corde Outlet, Carbone, Calcium, Potion Max, Iron, Super Bonbon, Healing, TM14 Blizzard and TM22 Lance-Soleil. The TMs are native to Black. Search the plants of 1F (6,24), second floor (6,14) and basement (6,12) for a Moon Stone, Max Reminder and a second Super Bon.
- The six trainers saw two tiles southward. A defeat allowed another attempt. Groups took over the species and levels of Red and Blue. Attacks, names and English dialogues were adapted. Black provided sprite/class 73/52 and 61/57 couples. The rogue represented the burglar.
- The four optional newspapers are located on the first floor (12.9) and (8.23), second (12.10) and basement (14.25).

## Local references

- Revisions of [growth](walkthrough.md). No external plan imported.
- In pokered, `scripts/PokemonMansion{1F,2F,3F,B1F}.asm`, of which `PokemonMansion3FDefaultScript`, and `data/maps/objects/PokemonMansion*.asm` describe falls and objects. See also `data/events/hidden_events.asm` and `data/trainers/parties.asm` (ScientistData 4, 12, 13 and BurglarData 7 to 9).
- Newspapers in `text/PokemonMansion2F.asm` at labels `_PokemonMansion2FDiary1Text` and `_PokemonMansion2FDiary2Text`, then `text/PokemonMansion3F.asm` and `text/PokemonMansionB1F.asm` at labels `_PokemonMansion3FDiaryText` and `_PokemonMansionB1FDiaryText`. The confirmations of fall and the inner lock are specific to the mod.

## Checks

- `lua mods/kanto/tests/mansion.lua` simulates the swings, the refusal to fall, the two destinations, the lock, the save, the Bag full, the unique rewards, the defeats, the victories and the side rotation.
- Eidos, wave 9, back `build-atlas/vague9/manoir/`. The catches start from positions prepared with a level 95 partner and from the chosen circuit states. The six duels start from side. The stairs are filmed in both directions.
- The short montage retains a duel. The integral gathers the individual scenes. Both videos are silent and at normal speed. The variants of failure and reloading are tested in Lua.
