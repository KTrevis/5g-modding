"""From Viridian Gym's exit through Victory Road to the Hall of Fame save."""


def checkpoints(g):
    assert not g.state("leagueChampion").get("leagueChampion")
    g.walk(25, 176)
    assert g.state("beatRoute22Final").get("beatRoute22Final")
    g.ledge(12, 177)
    g.door(6, 172, "UP", 749)
    g.door(8, 4, "UP", 750)
    # The Soul and Marsh inspections happen while the player is surfing.
    g.surf(18, 152, "UP", 15, 112)
    g.walk(9, 63)
    checks = [f"route23Pass{i}" for i in range(1, 8)]
    state = g.state(*checks)
    assert all(state.get(key) for key in checks), state
    g.door(9, 63, "UP", 751)


def victory_road(g):
    # All four switches require pushing a boulder south from its north side.
    def push(x, z, flag):
        g.talk(x, z, "DOWN")
        assert g.state(flag).get(flag), flag

    push(8, 18, "victoryPlate1")
    g.door(23, 6, "RIGHT", 752)
    push(8, 19, "victoryPlate2")
    g.door(14, 6, "RIGHT", 753)
    push(10, 8, "victoryPlate3")
    push(22, 12, "victoryDrop")
    # Follow the dropped boulder through the shaft into the eastern gallery.
    g.door(22, 13, "DOWN", 752)
    push(22, 14, "victoryPlate4")
    g.door(25, 26, "DOWN", 750)
    g.door(16, 12, "UP", 755)


def elite_four(g, *, lose_to_bruno=False):
    g.walk(11, 9)
    if lose_to_bruno:
        # Red interrupts the first registration and leaves the gate closed.
        state = g.state("foughtRedLeague", "leagueStage")
        assert state.get("foughtRedLeague") and not state.get("leagueStage"), state
        g.talk(11, 9)
    assert g.state("leagueStage").get("leagueStage") == 1
    for stage, name in enumerate(("Lorelei", "Bruno", "Agatha", "Lance"), 1):
        s = g.door(11, 8, "UP", 756) if stage == 1 else g.door(6, 4, "UP", 755 + stage)
        if lose_to_bruno and name == "Bruno":
            # Lose after one win to check that the streak cannot be resumed.
            g.read("Mod.Session.nextLoss=true")
            s = g.talk(6, 12)
            fight = s["lastFight"]
            assert fight["name"] == name and fight["loss"], fight
            assert (s["zone"], s["x"], s["z"]) == (755, 6, 21), s
            state = g.state("leagueStage", "leagueChampion", "kantoBadges")
            assert state["leagueStage"] == 0 and not state.get("leagueChampion"), state
            assert state["kantoBadges"] == 255, state
            print("Loss: back at Indigo Plateau, streak reset", flush=True)
            return
        # Lance challenges on entry. The first three wait for a conversation.
        if stage != 4:
            s = g.talk(6, 12 if stage == 2 else 11)
        fight = s["lastFight"]
        assert fight["name"] == name and not fight["loss"], fight
        assert g.state("leagueStage").get("leagueStage") == stage + 1, name
        print("Elite Four", name, flush=True)


def champion(g):
    # The Champion, Oak's escort and the Hall of Fame run without an idle
    # field between them. The native ending also waits for controller input.
    g.walk(6, 4)
    g.trigger("UP")
    entered_hall = False
    for _ in range(600):
        prompt = g.prompt()
        if prompt["message"] or prompt["ending"] or prompt["question"]:
            g.key("A", 3, 17)
        else:
            g.advance(20)
        state = g.state("leagueStage", "leagueChampion")
        if not entered_hall and state.get("leagueStage") == 6:
            s = g.read()
            if s["zone"] == 761:
                fight = s["lastFight"]
                assert fight["profile"] == 591 and not fight["loss"], fight
                entered_hall = True
                print("Champion defeated, registering team", flush=True)
        # The campaign confirms the title only after a successful native save.
        if state.get("leagueChampion"):
            assert entered_hall and state["leagueStage"] == 0, state
            print("Hall of Fame saved", flush=True)
            return
    raise RuntimeError(f"Hall of Fame save did not complete: {state}, {g.read()}")


def run(g):
    checkpoints(g)
    victory_road(g)
    elite_four(g, lose_to_bruno=True)
    elite_four(g)
    champion(g)
