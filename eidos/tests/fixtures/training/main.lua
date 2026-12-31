-- Isolated demo save. No campaign maps, party records or story scripts.
local services = require("mods.scenario-kit.services")
services.patrol = require("mods.actors.patrol")
services.combat = require("mods.battle-kit.orchestrate")
local Q = require("mods.scenario-kit.quest")
local storage = require("mods.scenario-kit.storage")
local Trainer = require("mods.trainer-kit.trainer")({})
Q.state(storage({school = {fields={won="boolean", claimed="boolean", rewards="number"}, defaults={rewards=0}}}))
Trainer.place {
    id="school.won", zone=391, x=7, z=4, dir=2, sight=3, sprite=11,
    name="Lee", class=2, double=true, party={{21,14,51,64}, {10,7,19,33}},
    before="Let's practice a double battle!", after="Good teamwork!",
    rewardFlag="school.claimed",
    reward=function() Q.data["school.rewards"] = Q.data["school.rewards"] + 1 return true end,
}
