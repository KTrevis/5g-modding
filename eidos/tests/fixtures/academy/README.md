# Field Academy

This sample uses the cartridge bedroom (zone 391), the demo profile and its
own save namespace. It loads the fifteen gameplay and UI libraries without
Kanto, its assets, tables, save fields or trainer records.

```sh
./scripts/game/play-test --mods "$PWD/eidos/tests/fixtures/academy" --frames 1200
```

The hidden launch above is a startup check. For a controlled demonstration,
start on the demo save with an empty party. The campaign supplies a level 25
Pikachu. Walk across row 4 in front of Lee at (7,4). The instructor awards a
local medal and practice credits. The west lane opens and the Academy pause
page reports the result.

The campaign uses the shared scene runtime, actor placement, trainer sight,
battle orchestration, gym rewards, regional membership, encounter picker,
puzzle groups, progression predicates, barriers, slot scoring, wallet,
animation timing, field effects and pause UI. It uses no global badge bank.
The optional Campaign Debugger is a developer tool and is not required.
