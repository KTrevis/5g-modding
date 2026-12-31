"""Play Kanto through the Hall of Fame using the controller and simulated battles."""

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
from collections import deque
from contextlib import contextmanager
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
from pathlib import Path

import kanto_blaine
import kanto_erika
import kanto_koga
import kanto_league
import kanto_misty
import kanto_sabrina
import kanto_safari
import kanto_surge

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from maps.trainer_routes import doors, ground

loader = SourceFileLoader("eidosctl", str(ROOT / "scripts/game/eidosctl"))
ctl = module_from_spec(spec_from_loader(loader.name, loader))
loader.exec_module(ctl)
DIRECTIONS = {"UP": (0, -1), "DOWN": (0, 1), "LEFT": (-1, 0), "RIGHT": (1, 0)}
MATRIX = {
    area["zone"]: area["matrix"]
    for area in json.loads((ROOT / "maps/zones.json").read_text())
}


def path(zone, start, target, blocked, terrain="land"):
    """Shortest walking route. Never cross an unplanned door or jump a ledge."""
    avoid = set(blocked)
    for area, matrix in MATRIX.items():
        if matrix == MATRIX[zone]:
            avoid.update(doors()[area])
    previous = {start: None}
    queue = deque([start])
    while queue:
        x, z = queue.popleft()
        if (x, z) == target:
            route = []
            while previous[x, z]:
                (x, z), key = previous[x, z]
                route.append(key)
            return route[::-1]
        for key, (dx, dz) in DIRECTIONS.items():
            pos = x + dx, z + dz
            if (
                pos not in previous
                and pos not in avoid
                and (
                    ground(zone, *pos) == terrain
                    or (
                        terrain == "water"
                        and pos == target
                        and ground(zone, *pos) == "land"
                    )
                )
            ):
                queue.append(pos)
                previous[pos] = (x, z), key
    raise RuntimeError(f"No path in {zone} from {start} to {target}, blocked {blocked}")


class Game:
    def __init__(self, session):
        ctl.SOCK = ctl.endpoint(ctl.select_session(session))
        ctl.DIR = ctl.SOCK.parent
        ctl.deadline = time.monotonic() + 3600
        ctl.request("pause")
        self.slot = ctl.target("kanto-lab")
        self.menu_keys = None
        self.actions = deque(maxlen=80)
        self.seed = None

    def record(self, action, **details):
        self.actions.append(dict(action=action, **details))

    def read(self, source="return Mod.Session.badgeTest()"):
        return ctl.lua(self.slot, source)

    def state(self, *keys):
        fields = ",".join(f"[{json.dumps(k)}]=s[{json.dumps(k)}]" for k in keys)
        return (
            self.read(
                'local s=Mod.Loaded["mods.scenario-kit.quest"].data return {'
                + fields
                + "}"
            )
            or {}
        )

    def badge_mask(self):
        return self.read("""
            local mask = 0
            for i=0,7 do mask=mask | (Mod.Game.BadgeHas(i) << i) end
            return mask
        """)

    def leader(self, slot, flag, prize, item):
        """Check native badges, the region mask, both script flags and the TM."""
        # Viridian's five-member team uses profile 575 instead of Giovanni's
        # three-member introduction. Validate the duel before its rewards.
        fight = self.read()["lastFight"]
        assert (
            fight.get("profile") == (11, 12, 22, 23, 21, 25, 131, 575)[slot]
            and not fight["loss"]
        ), fight
        item_id = (
            item if isinstance(item, int) else f"Mod.Loaded['data.items'][{json.dumps(item)}]"
        )
        count = self.read(f"return Mod.Game.GetInventory():Count({item_id})")
        state = self.state(flag, prize, "kantoBadges")
        assert state.get(flag) and state.get(prize) and count == 1, (state, count)
        mask = self.badge_mask()
        assert state["kantoBadges"] == mask == (2 << slot) - 1, (state, mask)
        print(f"Badge {slot + 1}: {flag}, {prize}", flush=True)

    def advance(self, frames):
        ctl.request("step", str(frames))
        end = time.monotonic() + 30
        while not ctl.stopped():
            if time.monotonic() >= end:
                raise TimeoutError(f"Expected pause after {frames} ticks, got {ctl.request('status')}")
            time.sleep(0.001)

    def key(self, key, hold=3, release=2):
        self.record("key", key=key, hold=hold)
        ctl.request("key", f"{ctl.BUTTONS[key]} {hold}")
        self.advance(hold + release)

    def prompt(self):
        return ctl.request("prompt")

    def shot(self):
        dest = Path(tempfile.mkdtemp(prefix="kanto-badge-"))
        print("Failure capture", dest, flush=True)
        (dest / "actions.json").write_text(
            json.dumps({"seed": self.seed, "actions": list(self.actions)}, indent=2)
        )
        # Record the failed state before advancing for a fresh screenshot.
        snapshot = self.read(
            "return Mod.Session.badgeTest and Mod.Session.badgeTest(true) or {zone=Mod.Game.Zone()}"
        )
        (dest / "state.json").write_text(json.dumps(snapshot, indent=2))
        (dest / "events.json").write_text(json.dumps(ctl.request("events"), indent=2))
        ctl.request("draw")
        ctl.wait(ctl.stopped)
        self.advance(1)  # The bridge pauses just before presentation.
        ctl.screenshot([str(dest / "screen.png")])

    def next_menu(self, keys):
        """Queue cursor movement for the next selection before confirming it."""
        assert self.menu_keys is None
        self.menu_keys = keys

    def idle(self, *, interrupted_walk=False):
        # Polling the prompt takes fewer ticks than a press. Bound the total
        # game time independently of how often the state is inspected.
        native_dialogue = False
        limit = ctl.request("status")["frame"] + 5200
        while ctl.request("status")["frame"] < limit:
            s = self.read()
            if not s.get("scene") and s.get("x") is not None:
                return s
            # A native pickup can interrupt a walk without a Lua scene.
            # The final pickup page can omit the next-page arrow.
            if interrupted_walk and not s.get("scene") and (
                native_dialogue or ctl.request("native_prompt")
            ):
                native_dialogue = True
                self.record("native", zone=s["zone"])
                self.key("B", 3, 10)
                continue
            waiting = s.get("waiting", "")
            kind, _, ticket = waiting.partition(" ")
            if kind == "choice" and ticket.isdecimal():
                prompt = ctl.request("prompt")
                if not prompt["message"] and prompt["question"] != int(ticket):
                    self.advance(4)
                    continue
                decline = s.get("scene") == "sevii-invitation"
                self.key("B" if decline else "A", 3, 10)
            elif kind == "menu" and ticket.isdecimal():
                # Lua queues a question before its text and cursor have opened.
                # A previous choice can still be closing during this interval.
                prompt = self.prompt()
                if prompt["message"]:
                    self.key("A")
                    continue
                if prompt["question"] != int(ticket):
                    self.advance(4)
                    continue
                self.record("question", scene=s["scene"], ticket=ticket)
                if self.menu_keys is not None:
                    for key in self.menu_keys:
                        self.key(key, 3, 3)
                    self.menu_keys = None
                self.key("A")
            elif waiting.startswith("message") and not self.prompt()["message"]:
                self.advance(4)
            elif waiting.startswith("starter choice") and not ctl.request("native_prompt"):
                self.advance(4)
            elif waiting.startswith(("message", "starter choice")):
                self.key("A", 3, 17)
            else:
                self.advance(10)
        raise RuntimeError(f"Stalled: {s}")

    @contextmanager
    def stop_on_scene(self):
        # A Lua scene can hold the pad while the native field stays ready.
        # Stop the engine on its first tick so it never looks like a wall.
        self.read(
            'return Mod.Loaded["mods.scenario-kit.scene"].inspector.command({"break","scene"}, ...)'
        )
        try:
            yield
        finally:
            self.read(
                'return Mod.Loaded["mods.scenario-kit.scene"].inspector.command({"clear"})'
            )

    def segment(self, x, z):
        with self.stop_on_scene():
            self.record("walk", target=(x, z))
            result = ctl.walk_to(x, z)
            self.actions[-1]["result"] = result
            return result

    def trigger(self, key, distance=1):
        """Take a deliberate step onto a script, door, ledge or moving panel."""
        s = self.idle()
        dx, dz = DIRECTIONS[key]
        x, z = s["x"] + dx * distance, s["z"] + dz * distance
        if self.segment(x, z) == "blocked":
            raise RuntimeError(f"Blocked toward {(x, z)} from {s}")

    def walk(self, x, z, blocked=(), terrain="land", until_zone=None):
        target = x, z
        fixed = set(blocked)
        obstacles = {}
        s = self.idle()
        self.record("route", zone=s["zone"], start=(s["x"], s["z"]), target=target)
        for _ in range(200):
            if s["zone"] == until_zone:
                return
            start = s["x"], s["z"]
            if start == target:
                assert until_zone is None, s
                return
            try:
                route = path(
                    s["zone"], start, target, fixed | obstacles.keys(), terrain
                )
            except RuntimeError:
                # A moving NPC may be the only way through a corridor.
                if not obstacles:
                    raise
                route = path(s["zone"], start, target, fixed, terrain)
            key = route[0]
            count = 1
            while count < len(route) and route[count] == key:
                count += 1
            dx, dz = DIRECTIONS[key]
            result = self.segment(start[0] + dx * count, start[1] + dz * count)
            s = self.idle(interrupted_walk=result == "interrupted")
            if result == "blocked":
                cell = (s["x"] + dx, s["z"] + dz)
                obstacles[cell] = obstacles.get(cell, 0) + 1
                self.record("obstacle", cell=cell, attempts=obstacles[cell])
                if obstacles[cell] >= 3:
                    fixed.add(cell)
                    del obstacles[cell]
            elif result == "interrupted":
                obstacles.clear()
        raise RuntimeError(f"Could not reach {target}: {s}")

    def face(self, key):
        direction = tuple(DIRECTIONS).index(key)
        for _ in range(30):
            s = self.idle()
            if s.get("dir") == direction:
                return
            self.key(key, 1, 1)
        raise RuntimeError(f"Could not face {key}: {s}")

    def surf(self, x, z, key, landing_x, landing_z):
        self.walk(x, z)
        self.face(key)
        # Native field prompts do not belong to a Lua quest.
        self.key("A")
        for _ in range(450):
            s = self.read()
            if s.get("x") and ground(s["zone"], s["x"], s["z"]) == "water":
                break
            if ctl.request("native_prompt"):
                self.key("A")
            else:
                self.advance(4)
        else:
            raise RuntimeError(f"Surf failed at {(x, z)}: {s}")
        self.walk(landing_x, landing_z, terrain="water")

    def ledge(self, x, z):
        """Cross a southbound ledge deliberately, outside the two-way pathfinder."""
        self.walk(x, z)
        zone = self.read()["zone"]
        self.trigger("DOWN", 2)
        s = self.idle()
        assert (s["zone"], s["x"], s["z"]) == (zone, x, z + 2), s

    def door(self, x, z, key, zone, blocked=()):
        self.walk(x, z, blocked)
        previous = self.read()["zone"]
        self.record("door", source=previous, destination=zone, key=key)
        self.trigger(key)
        dx, dz = DIRECTIONS[key]
        # Sabrina's teleporters stay on the same map. Wait for the exit tile.
        for _ in range(120):
            s = self.idle()
            if (
                s["zone"] == zone
                and self.menu_keys is None
                and (
                    previous != zone
                    or (s["x"], s["z"]) not in ((x, z), (x + dx, z + dz))
                )
            ):
                break
            if (
                previous != zone
                and s["zone"] == previous
                and (s["x"], s["z"]) == (x + dx, z + dz)
            ):
                # Outward-facing doors require another directional input on
                # the threshold. Stop as soon as the field hands off control.
                self.trigger(key)
            else:
                self.advance(3)
        else:
            raise RuntimeError(f"Expected zone {zone} after {(x, z)}: {s}")
        print("Zone", s["zone"], "duels", s["fightCount"], flush=True)
        return s

    def start_talk(self, x, z, key="UP"):
        self.walk(x, z)
        self.face(key)
        self.record("talk", position=(x, z), direction=key)
        with self.stop_on_scene():
            for _ in range(60):
                s = self.read()
                if s.get("scene"):
                    return
                if s.get("x") is None:
                    self.advance(4)
                elif (s["x"], s["z"]) == (x, z):
                    self.key("A", 2, 4)
                else:
                    break
        raise RuntimeError(f"No conversation at {(x, z)}: {s}")

    def talk(self, x, z, key="UP"):
        self.start_talk(x, z, key)
        return self.idle()


def opening(g):
    g.door(11, 3, "LEFT", 430)
    g.door(5, 8, "DOWN", 428)
    g.walk(48, 245)
    g.trigger("UP")
    s = g.idle()
    assert (
        s["zone"] == 433 and s.get("oak") and s.get("starter") == 2 and s["party"] == 1
    ), s
    g.walk(7, 10)
    g.walk(7, 11)
    s = g.door(6, 11, "DOWN", 428)
    assert s.get("blue") and s["firstFight"]["profile"] == 53, s
    s = g.door(48, 185, "UP", 439)
    assert s.get("parcel") == "carrying" and s["parcels"] == 1, s
    g.door(6, 18, "DOWN", 434)
    g.door(54, 269, "UP", 433)
    s = g.talk(7, 4)
    assert s.get("parcel") == "delivered" and s["parcels"] == 0, s
    g.door(6, 11, "DOWN", 428)


def gym(g):
    g.door(39, 132, "UP", 442)
    g.door(9, 22, "UP", 440)
    g.door(39, 52, "UP", 447)
    g.door(6, 18, "DOWN", 443)
    g.door(37, 43, "UP", 446)
    g.walk(7, 5)


def brock(g):
    g.read("Mod.Session.nextLoss=true")
    g.start_talk(7, 5)
    # The native whiteout message outlives the Lua conversation.
    limit = ctl.request("status")["frame"] + 5200
    while ctl.request("status")["frame"] < limit:
        s = g.read()
        if s["zone"] == 447 and s.get("x") and not s.get("scene"):
            break
        # The loss notice and the nurse can wait for input outside both dialogue channels.
        if not s.get("scene") and s["lastFight"]["loss"] and s["zone"] in (446, 447):
            g.key("A", 3, 17)
        elif ctl.request("native_prompt") or g.prompt()["message"]:
            g.key("A")
        else:
            g.advance(20)
    else:
        raise RuntimeError(f"No recovery after loss: {s}")
    assert s["lastFight"]["profile"] == 11 and s["lastFight"]["loss"], s
    assert (
        not s.get("brock")
        and not s.get("prize")
        and not s["badge"]
        and not s.get("badges")
        and not s["tm"]
    ), s
    print("Loss: recovered in Pewter without badge or TM", flush=True)
    g.door(6, 18, "DOWN", 443)
    g.door(37, 43, "UP", 446)
    s = g.talk(7, 5)
    g.leader(0, "beatBrock", "gotTM34", "tm34")
    again = g.talk(7, 5)
    assert again["tm"] == 1 and again["fightCount"] == s["fightCount"], again


def pewter(g):
    opening(g)
    gym(g)
    brock(g)


def saffron(g):
    kanto_safari.run(g)
    kanto_sabrina.run(g)


def checkpoint(g, folder, badge):
    """Export a native save and its mod files to a new directory."""
    # The first native save creates pokeblack.sav in a blank profile.
    g.idle()
    ctl.flush_save()
    save = ctl.disposable_save()
    dest = folder / f"badge-{badge}"
    dest.mkdir(parents=True)
    shutil.copyfile(save, dest / save.name)
    for sidecar in ctl.state_files(save):
        target = dest / sidecar.relative_to(save.parent)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(sidecar, target)
    s = g.idle()
    info = {k: s[k] for k in ("zone", "x", "z", "badges")}
    info["badge"] = badge
    (dest / "checkpoint.json").write_text(json.dumps(info))
    print("Checkpoint", dest, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--badges",
        type=int,
        choices=range(1, 9),
        help="Stop after this badge, before the League",
    )
    parser.add_argument(
        "--checkpoints", type=Path, help="Write a new badge-N save after each gym"
    )
    parser.add_argument(
        "--resume", type=Path, help="Start from a copy of a badge-N save"
    )
    parser.add_argument(
        "--reference", action="store_true", help="Keep normal fast-forward rendering"
    )
    parser.add_argument("--seed", type=int, help="Seed the campaign Lua RNG")
    args = parser.parse_args()
    if not __debug__:
        parser.error("Run without -O so the progression assertions are enabled")
    start = time.monotonic()
    env = dict(
        os.environ,
        SAVE=os.devnull,
        EIDOS_UI_SCRIPT=str(Path(__file__).with_suffix(".txt").resolve()),
        EIDOS_FAST_FORWARD="max",
        EIDOS_NO_AUDIO="1",
    )
    env.pop("EIDOS_TEST_MOD_SAVES", None)
    env.pop("EIDOS_DEBUG_WARP", None)
    if args.reference:
        env.pop("EIDOS_TEST_SPARSE_RENDER", None)
    else:
        env["EIDOS_TEST_SPARSE_RENDER"] = "1"
    start_badge = 0
    if args.resume:
        root = args.resume.resolve()
        info = json.loads((root / "checkpoint.json").read_text())
        start_badge = info["badge"]
        if not 1 <= start_badge <= 8 or (args.badges and args.badges <= start_badge):
            parser.error("Choose an end badge after the checkpoint")
        env.pop("EIDOS_UI_SCRIPT")
        env["SAVE"] = str(root / "pokeblack.sav")
        env["EIDOS_TEST_MOD_SAVES"] = str(root / "mods")
    if args.checkpoints:
        for badge in range(start_badge + 1, (args.badges or 8) + 1):
            if (args.checkpoints / f"badge-{badge}").exists():
                parser.error(
                    f"Checkpoint badge-{badge} already exists in {args.checkpoints}"
                )
    result = subprocess.run(
        [ROOT / "scripts/game/eidosctl", "start"],
        cwd=ROOT,
        check=False,
        env=env,
        stdout=subprocess.PIPE,
        text=True,
    )
    if result.returncode:
        raise RuntimeError(result.stdout)
    session = json.loads(result.stdout)["result"]["id"]
    try:
        g = Game(session)
        if args.seed is not None:
            g.read(f"math.randomseed({args.seed})")
            g.seed = args.seed
            print("Campaign seed", args.seed, flush=True)
        zone = info["zone"] if args.resume else 431
        for _ in range(90):
            g.advance(100)
            state = g.read("return {zone=Mod.Game.Zone(), ready=Mod.Game.FieldReady(), loaded=Mod.Session._questLoaded}")
            if state["zone"] == zone and state["ready"] and state.get("loaded"):
                break
        else:
            raise RuntimeError(f"Expected loaded field in {zone}, got {state}")
        s = g.read(Path(__file__).with_suffix(".lua").read_text())
        if args.resume:
            assert all(s.get(k) == info[k] for k in ("zone", "x", "z", "badges")), (
                s,
                info,
            )
            assert s["badges"] == g.badge_mask() == (1 << start_badge) - 1, s
            assert s["party"], s
        else:
            assert (
                s["zone"] == 431
                and not s["party"]
                and g.badge_mask() == 0
                and not s.get("oak")
            ), s
        stages = (
            pewter,
            kanto_misty.run,
            kanto_surge.run,
            kanto_erika.run,
            kanto_koga.run,
            saffron,
            kanto_blaine.run,
            kanto_blaine.viridian,
        )
        for idx, stage in enumerate(stages[start_badge : args.badges], start_badge + 1):
            stage(g)
            if args.checkpoints:
                checkpoint(g, args.checkpoints, idx)
            print(f"{time.monotonic() - start:.1f}s elapsed", flush=True)
        if args.badges is None:
            kanto_league.run(g)
        s = g.read()
        print(
            f"Passed in {time.monotonic() - start:.1f}s: {args.badges or 8} badges, {s['fightCount']} simulated battles"
        )
    except Exception:
        if "g" in locals() and ctl.SOCK.exists():
            try:
                g.shot()
            except (OSError, RuntimeError, ValueError) as error:
                print("Capture failed", error, file=sys.stderr)
        raise
    finally:
        subprocess.run([ROOT / "scripts/game/eidosctl", "--session", session, "stop"], check=True)


if __name__ == "__main__":
    main()
