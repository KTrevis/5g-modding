"""Check the repository's mandatory dependencies and optional Lua imports offline."""
from graphlib import CycleError, TopologicalSorter
import json
from pathlib import Path
import unittest

MODS = Path(__file__).resolve().parents[2] / "mods"


class LuaDependencies(unittest.TestCase):
    def test_dependency_graph(self):
        # The launcher resolves mandatory dependencies only. Include optional
        # imports here so cycles cannot hide behind a particular mod selection.
        graph = {}
        for path in sorted(MODS.glob("*/eidos_mod.json")):
            manifest = json.loads(path.read_text(encoding="utf-8"))
            name = manifest["id"]
            self.assertNotIn(name, graph, f"Duplicate mod ID in {path}")
            graph[name] = set(manifest.get("dependencies", ())) | set(manifest.get("luaImports", {}))

        self.assertIn("scenario-kit", graph)
        for name, imports in graph.items():
            missing = imports - graph.keys()
            self.assertFalse(missing, f"{name} has unknown imports: {missing}")
        try:
            TopologicalSorter(graph).prepare()
        except CycleError as error:
            self.fail("Mod dependency cycle: " + " -> ".join(error.args[1]))
