"""From Fuchsia to the Marsh Badge via Lavender, the east gate and Silph Co."""


def east_gate(g):
    s = g.state("teaFlask", "clearedRoute12Snorlax", "rescuedFuji")
    assert (
        s.get("teaFlask") and s.get("clearedRoute12Snorlax") and s.get("rescuedFuji")
    ), s
    g.door(129, 371, "RIGHT", 716)
    g.door(13, 8, "RIGHT", 533)
    # Backtrack through the Route 13 maze and the cleared Snorlax crossing.
    g.walk(223, 334)
    g.walk(271, 296)
    g.door(268, 211, "UP", 714)
    g.door(8, 4, "UP", 524)
    # The checkpoint takes the tea on the approach to the east gate.
    g.door(189, 176, "LEFT", 796, blocked=[(229, 178), (215, 181)])
    s = g.state("gaveSaffronDrink", "teaFlask")
    assert s.get("gaveSaffronDrink") and not s.get("teaFlask"), s
    g.door(3, 7, "LEFT", 473)


def card_key(g):
    g.door(28, 38, "UP", 481, blocked=[(29, 38)])
    g.door(17, 3, "RIGHT", 482)
    g.door(38, 3, "RIGHT", 483)
    g.door(47, 3, "RIGHT", 484)
    g.door(48, 3, "RIGHT", 485)
    # Take the west aisle into the narrow south corridor on 5F.
    g.walk(27, 5)
    g.walk(27, 21)
    g.talk(39, 21, "RIGHT")
    assert g.state("gotCardKey").get("gotCardKey")
    assert g.read("return Mod.Game.GetInventory():Count(Mod.Loaded['data.items'].cardKey) == 1")
    g.door(46, 3, "LEFT", 484)
    g.door(56, 3, "LEFT", 483)


def silph(g):
    # Unlock the third-floor shortcut to the isolated part of 7F.
    g.talk(38, 12, "LEFT")
    assert g.state("silphDoor4").get("silphDoor4")
    g.door(31, 14, "LEFT", 487)
    g.walk(19, 5)
    assert g.state("beatSilphRival").get("beatSilphRival")
    g.talk(19, 5, "RIGHT")
    assert g.state("gotLapras").get("gotLapras")
    assert g.read("""
        for _, mon in ipairs(Mod.Game.GetParty()) do
            if mon.species == 131 then return true end
        end
        return false
    """)

    g.door(22, 7, "DOWN", 491)
    g.talk(12, 17)
    assert g.state("silphDoor20").get("silphDoor20")
    g.walk(12, 14)
    assert g.state("beatSilphBoss").get("beatSilphBoss")
    g.talk(14, 10)
    assert g.state("gotMasterBall").get("gotMasterBall")
    assert g.read("return Mod.Game.GetInventory():Count(1) == 1")

    # Return through the same two panels and use the stairs to the lobby.
    g.door(9, 6, "UP", 487)
    g.door(21, 4, "RIGHT", 483)
    g.door(45, 3, "LEFT", 482)
    g.door(46, 3, "LEFT", 481)
    g.door(11, 13, "DOWN", 473)


def gym(g):
    g.door(48, 13, "UP", 477)
    # Each pad leads to a different room within the same zone.
    for x, z in ((17, 22), (27, 25), (7, 13), (16, 4), (27, 13)):
        g.door(x, z, "RIGHT", 477)
    g.talk(15, 15)
    g.leader(5, "beatSabrina", "gotTM46", "tm46")
    g.door(13, 17, "LEFT", 477)


def run(g):
    east_gate(g)
    card_key(g)
    silph(g)
    gym(g)
