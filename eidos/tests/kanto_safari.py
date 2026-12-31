"""Pay for a Safari visit, retrieve Surf and return the Warden's teeth."""


def run(g):
    g.door(9, 21, "DOWN", 620)
    g.door(95, 350, "UP", 623)
    balance = g.read("return Mod.Game.Money()")
    g.walk(6, 5)
    g.trigger("UP")
    s = g.idle()
    assert s["zone"] == 680 and g.read("return Mod.Game.Money()") == balance - 500, s
    g.talk(46, 74)
    assert g.state("gotGoldTeeth").get("gotGoldTeeth")
    g.door(31, 70, "UP", 688)
    g.talk(8, 8)
    assert g.state("gotHM03").get("gotHM03")
    g.door(6, 9, "DOWN", 683)
    # The return trip is longer than the remaining allowance. The keeper
    # takes the player back to the gate at the 500th step.
    g.walk(79, 101, until_zone=623)
    s = g.state("safariSteps", "safariBalls")
    assert s["safariSteps"] == s["safariBalls"] == 0, s
    g.door(6, 7, "DOWN", 620)
    g.door(105, 376, "UP", 622)
    g.talk(6, 8)
    s = g.state("gaveGoldTeeth", "gotHM04")
    assert s.get("gaveGoldTeeth") and s.get("gotHM04"), s
    assert g.read("""
        local bag, items = Mod.Game.GetInventory(), Mod.Loaded['data.items']
        return bag:Count(items.hm03)==1 and bag:Count(items.hm04)==1
            and bag:Count(items.goldTeeth)==0
    """)
    g.door(8, 9, "DOWN", 620)
    print("Safari: Surf and Strength", flush=True)
