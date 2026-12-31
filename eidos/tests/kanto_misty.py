"""Walk from Brock to Misty via the Helix Fossil in Mt. Moon."""


def mt_moon(g):
    g.door(7, 26, "DOWN", 443)
    g.door(151, 22, "UP", 455)
    # The northwestern ladder on 1F leads to the main B1F gallery.
    g.door(13, 19, "UP", 456)
    g.door(30, 29, "DOWN", 457)

    # Miguel challenges the player on the approach to the fossils.
    g.walk(22, 20, blocked=[(21, 21)])
    assert g.state("beatMoonScientist").get("beatMoonScientist")
    g.talk(22, 20)
    assert g.state("moonFossil").get("moonFossil") == "Helix"
    assert g.read("""
        local bag, items = Mod.Game.GetInventory(), Mod.Loaded['data.items']
        return bag:Count(items.helixFossil) == 1 and bag:Count(items.domeFossil) == 0
    """)
    g.door(12, 22, "RIGHT", 456)
    # The final ladder is a side stair, unlike the cave floor transitions.
    g.door(52, 16, "RIGHT", 454)


def cerulean(g):
    # Cross the one-way ledge into the tall grass on Route 4.
    g.ledge(119, 82)
    g.door(176, 85, "UP", 464)
    g.talk(9, 7)
    g.leader(1, "beatMisty", "gotTM11", "tm11")


def run(g):
    mt_moon(g)
    cerulean(g)
