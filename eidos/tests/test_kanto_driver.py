"""Controller regressions that need no game session."""

import unittest
from collections import deque
from unittest.mock import Mock, call, patch

import kanto_badge as kanto


class ControllerTests(unittest.TestCase):
    def setUp(self):
        self.game = object.__new__(kanto.Game)
        self.game.actions = deque(maxlen=80)
        self.game.menu_keys = None
        self.prompts = deque()
        self.native_prompts = deque()

        def request(command):
            if command == "status":
                return {"frame": 0}
            if command == "prompt":
                return self.prompts.popleft()
            if command == "native_prompt":
                return self.native_prompts.popleft()
            self.fail(f"Unexpected controller request: {command}")

        self.game.key = Mock()
        self.game.advance = Mock()
        for mock in (
            patch.object(kanto.ctl, "request", side_effect=request),
            patch.object(kanto, "MATRIX", {430: 1}),
            patch.object(kanto, "doors", return_value={430: set()}),
            patch.object(
                kanto,
                "ground",
                side_effect=lambda zone, x, z: (
                    "land" if x == 5 and z in (8, 9) else None
                ),
            ),
        ):
            mock.start()
            self.addCleanup(mock.stop)
        self.pos = {"zone": 430, "x": 5, "z": 8}

    def test_temporary_obstacle_in_corridor(self):
        g = self.game
        g.idle = Mock(side_effect=[self.pos, self.pos, dict(self.pos, z=9)])
        g.segment = Mock(side_effect=["blocked", "arrived"])
        g.walk(5, 9)
        self.assertEqual(g.segment.call_count, 2)

    def test_wall_stops_retries(self):
        g = self.game
        g.idle = Mock(return_value=self.pos)
        g.segment = Mock(return_value="blocked")
        with self.assertRaisesRegex(RuntimeError, "No path"):
            g.walk(5, 9)
        self.assertEqual(g.segment.call_count, 3)

    def test_threshold_needs_second_input(self):
        g = self.game
        g.walk = Mock()
        g.read = Mock(return_value=self.pos)
        g.trigger = Mock()
        g.idle = Mock(
            side_effect=[dict(self.pos, z=9), dict(self.pos, zone=428, fightCount=0)]
        )
        g.door(5, 8, "DOWN", 428)
        self.assertEqual(g.trigger.call_count, 2)

    def test_wait_for_matching_menu(self):
        g = self.game
        g.next_menu(["DOWN", "DOWN"])
        prompt = {"scene": "lift-boarding", "waiting": "menu 12"}
        g.read = Mock(side_effect=[prompt, prompt, prompt, self.pos])
        self.prompts.extend({"message": False, "question": q} for q in (11, 0, 12))
        g.idle()
        self.assertEqual(g.advance.call_count, 2)
        self.assertEqual(
            [call.args[0] for call in g.key.call_args_list], ["DOWN", "DOWN", "A"]
        )

    def test_decline_multi_page_invitation(self):
        g = self.game
        invitation = {"scene": "sevii-invitation", "waiting": "choice 14"}
        self.prompts.extend([
            {"message": True, "question": 0},
            {"message": False, "question": 14},
        ])
        g.read = Mock(side_effect=[invitation, invitation, self.pos])
        g.idle()
        self.assertEqual([call.args[0] for call in g.key.call_args_list], ["B", "B"])

    def test_native_pickup_releases_field(self):
        g = self.game
        self.native_prompts.extend([False, True])
        g.read = Mock(side_effect=[{"zone": 524}] * 3 + [self.pos])
        self.assertEqual(g.idle(interrupted_walk=True), self.pos)
        self.assertEqual(g.key.call_args_list, [call("B", 3, 10)] * 2)

    def test_short_transition_needs_no_input(self):
        g = self.game
        g.read = Mock(side_effect=[{"zone": 430}, self.pos])
        g.idle()
        g.key.assert_not_called()

    def test_interruption_replans_from_actual_position(self):
        g = self.game
        g.idle = Mock(side_effect=[self.pos, dict(self.pos, z=9)])
        g.segment = Mock(return_value="interrupted")
        g.walk(5, 9)
        g.segment.assert_called_once_with(5, 9)

    def test_same_zone_pad_requires_teleport(self):
        g = self.game
        g.walk = Mock()
        g.read = Mock(return_value=self.pos)
        g.trigger = Mock()
        pad = dict(self.pos, z=9)
        exit_tile = dict(self.pos, x=12, z=10, fightCount=0)
        g.idle = Mock(side_effect=[self.pos, pad, exit_tile])
        self.assertEqual(g.door(5, 8, "DOWN", 430), exit_tile)
        g.trigger.assert_called_once_with("DOWN")


if __name__ == "__main__":
    unittest.main()
