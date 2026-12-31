# Gym Kit

Declare `gym-kit` and load its dependencies. Use `Gym.leader` to build a talk callback for a native or spawned Gym Leader. The campaign supplies the trainer, team, badge registry, text and optional prerequisites.

```lua
local Gym = require("mods.gym-kit.gym")
local talk = Gym.leader {
    id = "wonHarbor", retire = {"wonPier"},
    region = region, badge = 2, receiveBadge = registry.receiveBadge,
    challenge = function()
        return Trainer.fight(npc, "Lee", 3, {{21,14,51,64}}, {id="lee"})
    end,
    retry = "Come back for your Badge.",
    prize = {
        flag = "gotHarborPrize", item = 17, title = "Potion", caption = "Harbor Gym",
        full = "Free up space in your Bag.",
    },
    after = function() Q.say("Good luck on the road!") end,
}
actors.onTalk(npc, talk)
```

Declare the win, retired trainer and prize flags as separate booleans in the campaign's save schema. A loss leaves them untouched. The first victory sets the win and retired flags before the victory speech. On the next visit, the leader skips the fight and asks the registry whether the badge is already owned. The registry must return two booleans, ownership and first acquisition. Its native badge bit remains authoritative.

A refused item stays available. A successful grant records the receipt before the animation, so an interrupted presentation cannot grant the item twice. Set `prize.unique` only when existing ownership also counts as delivery. A custom `prize.received` handles the first delivery dialogue in place of `after`.

See [Brock](../kanto/zones/pewter/pewter.lua), [Erika](../kanto/zones/celadon/garden.lua), [the public types](api.luals) and [the isolated test](tests/leader.lua).
