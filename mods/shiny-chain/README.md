# Shiny Chain

Catch or defeat the same species in consecutive single wild encounters.
Each success counts toward the **next** encounter with that species.
The field tracker shows the species, chain length and rounded shiny odds
for the next encounter with that species. Each segment marks one step
toward the next bonus. The bar stays gold at 40 and above.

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

The launcher loads the required UI Kit library. Native random encounters
work without NavDex. [NavDex](../navdex/README.md)
searches also count, including those handled by a campaign. Scaring away a
target before battle has no effect. The permanent level 50 NavDex roll is
independent. The chain respects shiny locks and better odds set by other mods.

NavDex publishes the decimal species ID on `navdex.target` while a search
battle is queued and `1` on `navdex.panel` while using the shared panel.
Shiny Chain publishes `species count` on `chain.state` and `broken` on
`chain.result` when a search breaks a streak. All topics are session-only.

The display includes two extra rolls if the campaign publishes its charm
item ID on `shiny.charm` and the Bag contains that item. Searches at level
50 or higher include one more roll. Only the base roll uses the chain
multiplier. At 40 with both bonuses the chance is approximately 1 in 431.
The tracker cannot predict overrides from other mods.

Run `lua mods/shiny-chain/tests/chain.lua` and `lua mods/navdex/tests/search.lua`
from the repository root.
