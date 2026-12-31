# Mt. Silver — Red

This is a Kanto postgame scene. The [summit plan](../maps/plans/mt-silver-summit.json)
uses HeartGold land models 590–593. Red stands at (30, 11) in zone 977, facing north.
The [League encounter](plateau-indigo.md) does not gate the summit. Existing Champions
can enter from Route 28 without replaying the story.

- Talk to Red from any adjacent tile. He turns, says “...” and challenges the player.
- His [party](../mods/kanto/zones/mt_silver/red_duel.lua) keeps the six partners from the League.
  His starter depends on the player's original choice. Pikachu leads at level 88.
- A cancelled battle or a loss leaves Red available. A loss returns the player
  through the usual whiteout. Red never heals the party.
- After victory he faces north and disappears in the snow. The saved
  `beatRedSummit` flag prevents a second encounter. No other League flag changes.

[Tests](../mods/kanto/tests/mt_silver.lua) cover access, all starter variants,
party data, music restoration, cancellation, defeat and victory.
