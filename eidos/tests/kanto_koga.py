"""Walk from Erika to Koga through the Game Corner and Pokémon Tower."""


def celadon(g):
    g.door(7, 45, "DOWN", 575)
    # Free tea for the Saffron guards, even without prize money from battles.
    g.door(100, 192, "UP", 595)
    g.talk(7, 13)
    assert g.state("teaFlask").get("teaFlask")
    g.door(14, 19, "DOWN", 575)

    g.door(104, 202, "UP", 584)
    g.talk(9, 5)
    assert g.state("hideoutRocket1").get("hideoutRocket1")
    g.talk(9, 4)
    assert g.state("hideoutOpen").get("hideoutOpen")
    g.door(17, 5, "RIGHT", 586)


def belt(g, key, x, z):
    # Step onto a moving panel and let the scene deliver us to a gold tile.
    g.trigger(key)
    s = g.idle()
    assert (s["x"], s["z"]) == (x, z), s


def lift_key(g):
    g.door(19, 5, "RIGHT", 587)
    g.door(21, 5, "RIGHT", 588)
    g.walk(7, 10)
    g.walk(7, 11)
    belt(g, "LEFT", 4, 11)
    g.walk(3, 18, blocked=[(4, 13)])
    g.walk(4, 18)
    belt(g, "RIGHT", 9, 22)
    g.walk(7, 27)
    g.door(16, 21, "RIGHT", 589)

    # Approach from the side so the mechanic stays on the drop tile.
    g.walk(13, 8, blocked=[(12, 9), (12, 10), (12, 11)])
    for flag in ("hideoutRocket10", "liftKeyDropped", "gotLiftKey"):
        g.talk(13, 8, "LEFT")
        assert g.state(flag).get(flag), flag
    assert g.read("return Mod.Game.GetInventory():Count(Mod.Loaded['data.items'].liftKey) == 1")

    g.door(13, 17, "RIGHT", 588)
    g.walk(12, 17)
    belt(g, "UP", 12, 15)
    g.walk(10, 14)
    belt(g, "UP", 10, 11)
    g.door(20, 4, "RIGHT", 587)
    g.door(28, 5, "RIGHT", 586)


def giovanni(g):
    # Enter the east wing of B4F via the B1F cabin.
    g.next_menu(["DOWN", "DOWN"])
    g.door(26, 29, "UP", 590)
    g.door(3, 5, "DOWN", 589)
    g.walk(19, 17)
    g.walk(19, 16)
    g.walk(20, 16)
    g.walk(20, 15)
    locks = g.state("hideoutRocket11", "hideoutRocket12")
    assert locks.get("hideoutRocket11") and locks.get("hideoutRocket12"), locks
    g.talk(21, 12)
    assert g.state("beatHideoutBoss").get("beatHideoutBoss")
    g.talk(21, 12)
    assert g.state("gotSilphScope").get("gotSilphScope")
    assert g.read(
        "return Mod.Game.GetInventory():Count(Mod.Loaded['data.items'].silphScope) == 1"
    )

    g.next_menu(["UP", "UP"])
    g.door(22, 27, "UP", 590)
    g.door(3, 5, "DOWN", 586)
    g.door(14, 5, "LEFT", 584)
    g.door(11, 12, "DOWN", 575)


def lavender(g):
    g.door(132, 181, "UP", 704)
    g.door(5, 3, "LEFT", 706)
    g.door(58, 3, "RIGHT", 705)
    g.door(6, 8, "DOWN", 495)
    g.door(272, 173, "UP", 502, blocked=[(229, 178), (215, 181)])
    g.door(21, 12, "RIGHT", 503)
    g.walk(20, 9)
    assert g.state("beatTowerRival").get("beatTowerRival")
    g.door(5, 13, "RIGHT", 504)
    g.door(21, 12, "RIGHT", 505)
    g.door(5, 13, "RIGHT", 506)
    g.door(21, 12, "RIGHT", 507)
    g.walk(11, 18)
    assert g.state("beatGhostMarowak").get("beatGhostMarowak")
    g.door(11, 18, "RIGHT", 508)

    # The guards watch the centre aisle. Fuji escorts us home after the rescue.
    g.walk(14, 17)
    g.walk(14, 8)
    for i in range(1, 4):
        flag = f"towerRocket{i}"
        assert g.state(flag).get(flag), flag
    s = g.talk(14, 8)
    assert s["zone"] == 498 and g.state("rescuedFuji").get("rescuedFuji"), s
    g.talk(5, 6)
    assert g.state("gotPokeFlute").get("gotPokeFlute")
    assert g.read(
        "return Mod.Game.GetInventory():Count(Mod.Loaded['data.items'].pokeFlute) == 1"
    )
    g.door(7, 8, "DOWN", 496)


def fuchsia(g):
    g.door(268, 201, "DOWN", 714)
    g.door(8, 12, "DOWN", 524)
    g.talk(268, 256, "DOWN")
    assert g.state("clearedRoute12Snorlax").get("clearedRoute12Snorlax")
    # Keep to the open route instead of cutting the optional side paths.
    trees = [(264, 286), (267, 297), (142, 368), (141, 367)]
    g.door(141, 371, "LEFT", 716, blocked=trees)
    g.door(3, 8, "LEFT", 533)
    g.door(81, 377, "UP", 621)
    g.talk(9, 15)
    g.leader(4, "beatKoga", "gotTM06", "tm06")


def run(g):
    celadon(g)
    lift_key(g)
    giovanni(g)
    lavender(g)
    fuchsia(g)
