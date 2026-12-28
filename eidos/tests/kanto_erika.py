"""Walk from Lt. Surge to Erika through both Underground Paths and Rock Tunnel."""


def route_nine(g):
    g.door(6, 21, "DOWN", 545)
    # Backtrack through the tunnel under Saffron to Route 5.
    g.door(147, 228, "UP", 702)
    g.door(5, 4, "LEFT", 701)
    g.door(15, 5, "RIGHT", 700)
    g.door(6, 9, "DOWN", 471)
    g.talk(194, 81, "RIGHT")
    assert g.state("cutRoute9").get("cutRoute9")
    # Jump onto the lower trail, then down from the ridge at Route 10.
    g.ledge(204, 83)
    g.ledge(256, 76)
    g.door(273, 93, "UP", 512)


def rock_tunnel(g):
    # The four ladders alternate between 1F and B1F. Flash is optional.
    g.door(52, 14, "RIGHT", 513)
    g.door(40, 15, "RIGHT", 512)
    g.door(27, 25, "RIGHT", 513)
    g.door(11, 15, "LEFT", 512)
    g.door(26, 48, "DOWN", 509)


def celadon(g):
    # Walk around the fenced grass on Route 8 without cutting its two trees.
    g.door(196, 171, "UP", 705, blocked=[(229, 178), (215, 181)])
    g.door(5, 3, "LEFT", 706)
    g.door(4, 3, "RIGHT", 704)
    g.door(6, 8, "DOWN", 518)
    g.talk(81, 212)
    assert g.state("cutCeladonGym").get("cutCeladonGym")
    g.door(81, 211, "UP", 576)
    g.talk(7, 5)
    g.leader(3, "beatErika", "gotTM21", "tm21")


def run(g):
    route_nine(g)
    rock_tunnel(g)
    celadon(g)
