"""From Saffron to Cinnabar via Diglett's Cave, Pallet Town and Route 21."""


def pallet(g):
    g.door(15, 27, "DOWN", 473)
    g.door(19, 58, "DOWN", 710)
    g.door(7, 9, "DOWN", 515)
    g.door(176, 272, "UP", 642)
    g.door(16, 16, "RIGHT", 641)
    g.door(23, 11, "RIGHT", 640)
    g.door(15, 18, "DOWN", 440)
    g.talk(53, 105, "DOWN")
    g.talk(49, 149, "LEFT")
    assert g.state("clearedRoute2South").get("clearedRoute2South")
    g.surf(45, 270, "DOWN", 45, 388)


def mansion(g):
    g.door(40, 395, "UP", 735)
    g.talk(11, 21)
    assert g.state("mansionSwitch").get("mansionSwitch")
    g.door(16, 8, "RIGHT", 736)
    # Keep the southern shutter open on 2F, then drop into the east wing.
    g.walk(15, 23, blocked=[(15, 14)])
    g.door(22, 8, "RIGHT", 737)
    g.door(11, 22, "DOWN", 735)
    g.door(24, 8, "LEFT", 738)
    g.talk(10, 16)
    g.talk(15, 21)
    g.talk(23, 22)
    assert g.state("gotSecretKey").get("gotSecretKey")
    assert g.read("return Mod.Game.GetInventory():Count(Mod.Loaded['data.items'].secretKey)==1")
    g.talk(15, 21)
    g.door(6, 8, "RIGHT", 735)
    g.talk(21, 24, "LEFT")
    assert g.state("mansionLatch").get("mansionLatch")
    g.door(15, 27, "DOWN", 726)


def quiz(g):
    g.door(55, 395, "UP", 739)
    for i, yes in enumerate((True, False, False, False, True, False), 1):
        if not yes:
            g.next_menu(["DOWN"])
        g.talk(15, 30 - 4 * i)
        gate = f"cinnabarGate{i}"
        assert g.state(gate).get(gate), gate
    g.talk(15, 4)
    g.leader(6, "beatBlaine", "gotTM38", 365)


def run(g):
    pallet(g)
    mansion(g)
    quiz(g)


def viridian(g):
    g.door(15, 28, "DOWN", 726)
    assert not g.state("seviiTrip").get("seviiTrip")
    g.surf(45, 388, "UP", 45, 270)
    g.door(56, 169, "UP", 438)
    # Ride the westbound belt, then the northern one past the first wall.
    g.walk(15, 21)
    g.trigger("LEFT")
    g.idle()
    g.walk(2, 21)
    g.trigger("UP")
    g.idle()
    g.talk(4, 5)
    g.leader(7, "beatGiovanniGym", "gotTM27", "tm26")
    g.talk(4, 5)
    assert g.state("giovanniLeft").get("giovanniLeft")
    # Avoid the belts that send the player back into the maze.
    g.door(17, 21, "DOWN", 434, blocked=[(14, 21), (14, 22)])
