# Shiny Chain

Catch or defeat the same species in consecutive single wild encounters.
Each success counts toward the **next** encounter with that species.
The field notice shows the chain length and the multiplier for that next roll.

| Successful encounters | Shiny odds requested from Eidos |
| --- | --- |
| 0–9 | 1 in 8192 |
| 10–19 | 1 in 4096 |
| 20–29 | 1 in 2048 |
| 30–39 | 1 in 1024 |
| 40 or more | 1 in 512 |

Catching or defeating another species starts a new chain at one. Fleeing,
losing or drawing ends the chain. Moving between areas keeps it. Loading a
save or starting a game clears it. Trainer battles, doubles and scripted
encounters outside NavDex do not count or interrupt the chain.

The mod works alone with native random encounters. [NavDex](../navdex/README.md)
searches also count, including those handled by a campaign. Scaring away a
target before battle has no effect. The permanent level 50 NavDex roll is
independent. The chain respects shiny locks and better odds set by other mods.

NavDex publishes the decimal species ID on `navdex.target` while a search
battle is queued and `1` on `navdex.panel` while the menu owns the field.
Shiny Chain publishes a single line on `chain.result` for the search result.
These topics are optional and last only in memory.

Run `lua mods/shiny-chain/tests/chain.lua` and `lua mods/navdex/tests/search.lua`
from the repository root.
