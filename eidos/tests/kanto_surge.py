"""From Misty to Lt. Surge via Bill, the Underground Path and the S.S. Anne."""


def bill(g):
    g.door(8, 17, "DOWN", 458)
    # Approach the rival and walk down the middle of Nugget Bridge.
    g.walk(168, 68)
    g.walk(168, 37)
    s = g.state("beatCeruleanRival", "gotNugget", "beatBridgeRocket")
    assert (
        s.get("beatCeruleanRival") and s.get("gotNugget") and s.get("beatBridgeRocket")
    ), s
    g.door(232, 28, "UP", 470)

    g.talk(12, 9)
    assert g.state("billStage").get("billStage") == "machine"
    g.talk(6, 8)
    assert g.state("billStage").get("billStage") == "human"
    g.talk(9, 9)
    assert g.state("gotSSTicket").get("gotSSTicket")
    assert g.read(
        "return Mod.Game.GetInventory():Count(Mod.Loaded['data.items'].ssTicket) == 1"
    )
    g.door(9, 10, "DOWN", 469)


def underground(g):
    # With the ticket the officer moves aside. Leave through the broken wall.
    g.door(175, 75, "UP", 461)
    g.door(7, 4, "UP", 458)
    g.walk(178, 68)
    s = g.state("beatCeruleanThief", "gotTM28")
    assert s.get("beatCeruleanThief") and s.get("gotTM28"), s
    assert g.read("return Mod.Game.GetInventory():Count(Mod.Loaded['data.items'].tm28) == 1")
    g.door(184, 130, "UP", 700)
    g.door(5, 4, "LEFT", 701)
    g.door(15, 58, "RIGHT", 702)
    g.door(6, 9, "DOWN", 515)


def ship(g):
    g.door(138, 314, "DOWN", 651)
    g.door(3, 10, "RIGHT", 666)
    g.door(32, 4, "RIGHT", 673)
    assert g.state("beatShipRival").get("beatShipRival")
    g.talk(6, 6)
    s = g.state("helpedCaptain", "gotHM01", "shipLeft")
    assert s.get("helpedCaptain") and s.get("gotHM01") and not s.get("shipLeft"), s
    assert g.read("return Mod.Game.GetInventory():Count(Mod.Loaded['data.items'].hm01) == 1")
    g.door(5, 9, "LEFT", 666)
    g.door(6, 4, "LEFT", 651)
    g.door(21, 4, "UP", 650)
    assert g.state("shipLeft").get("shipLeft")


def vermilion(g):
    g.talk(129, 287)
    assert g.state("clearedGymDoor").get("clearedGymDoor")
    g.door(129, 286, "UP", 551)

    # Read the random wiring, then activate each switch through the pad.
    # Approach from side aisles that stay clear when trainers move.
    wiring = g.state("vermilionFirst", "vermilionSecond")
    print(
        "Vermilion switches",
        wiring["vermilionFirst"],
        wiring["vermilionSecond"],
        flush=True,
    )
    for step, field in enumerate(("vermilionFirst", "vermilionSecond"), 1):
        row, col = divmod(wiring[field] - 1, 5)
        x, z = 2 + 2 * col, 12 + 2 * row
        if x in (2, 6):
            g.talk(x + 1, z, "LEFT")
        else:
            g.talk(x - 1, z, "RIGHT")
        assert g.state("vermilionLocks").get("vermilionLocks") == step, wiring

    g.talk(6, 5)
    g.leader(2, "beatSurge", "gotTM24", 351)


def run(g):
    bill(g)
    underground(g)
    ship(g)
    vermilion(g)
