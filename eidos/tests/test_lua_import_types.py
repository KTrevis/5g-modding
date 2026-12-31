"""Regression tests for the generated LuaLS workspace library."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'eidos/tools'))
from apigen import import_types


LIBRARIES = sorted(path.parent.name for path in (ROOT / 'mods').glob('*/eidos_mod.json')
                   if json.loads(path.read_text()).get('library') == 'lua')


class ImportTypes(unittest.TestCase):
    def test_nested_export(self):
        with tempfile.TemporaryDirectory() as tmp:
            lib = Path(tmp) / 'folder'
            (lib / 'nested').mkdir(parents=True)
            (lib / 'eidos_mod.json').write_text('{"library":"lua","id":"my-library"}')
            api = lib / 'api.luals'
            api.write_text('---@alias Pick fun(index: integer): string\n')
            (lib / 'nested/pick.lua').write_text('return pick --[[@as Pick]]\n')
            self.assertIn('---@alias Pick', import_types(Path(tmp)))
            api.write_text('')
            with self.assertRaisesRegex(ValueError, 'undeclared export type Pick'):
                import_types(Path(tmp))

    def test_public_modules(self):
        types = import_types(ROOT / 'mods')
        self.assertEqual(types, (ROOT / 'eidos/sdk/lua/types/imports.lua').read_text())
        for library in LIBRARIES:
            for module in (ROOT / 'mods' / library).glob('*.lua'):
                self.assertRegex(module.read_text(), r'(?m)^return \w+ --\[\[@as \w+\]\]\s*\Z')

    @unittest.skipUnless(shutil.which('lua-language-server'), 'LuaLS required')
    def test_parameter_types(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for library in LIBRARIES:
                target = root / 'mods' / library
                target.mkdir(parents=True)
                for module in (ROOT / 'mods' / library).glob('*.lua'):
                    shutil.copy(module, target)
                definitions = ROOT / 'mods' / library / 'types'
                if definitions.is_dir():
                    shutil.copytree(definitions, target / 'types')
            (root / '.luarc.json').write_text(json.dumps({
                'runtime.version': 'Lua 5.4',
                'workspace.library': [str(ROOT / 'eidos/sdk/lua/types')],
            }))
            probe = root / 'probe.lua'
            probe.write_text("""local progress = require('mods.regions.progress')
Mod.SourceLocation(0)
Mod.Game.TileCollision(10, 4, 2)
Mod.Game.SetRadialLight(1, 10, 0x112233, string.rep("x",257), -2, 8)
local rules = require('mods.adventure.safari_rules')
local upgrade = require('mods.adventure.upgrade_gift')
local buildTrainer = require('mods.trainer-kit.trainer')
local Trainer = buildTrainer({place=function() end})
local storage = require('mods.scenario-kit.storage')
storage({demo={fields={won='boolean'}}})
local entries = require('mods.scenario-kit.entries')
local patrol = require('mods.actors.patrol')
local services = require('mods.scenario-kit.services')
services.patrol = patrol
services.combat = require('mods.battle-kit.orchestrate')
services.shop = require('mods.shop-kit.shop')
services.inspector = require('mods.campaign-debugger.inspector')
services.exploration = require('mods.campaign-debugger.exploration')
local quests = require('mods.scenario-kit.quest')
local battle = require('mods.battle-kit.battle')
local reveal = battle.profile({mask=battle.reveal, frames=60, intro={'Hidden', 'Visible'}})
quests.wildBattle(25, 12, reveal)
local actor = assert(patrol.GetNPC('guard'))
quests.walk(actor, {patrol.Move.up(2)})
actor:Play(patrol.Move.sequence({patrol.Move.wait(30)}))
progress.caught(1, 151)
rules.cost(1)
upgrade(true, 1, 2)
entries.decode('snapshot')
""")
            def diagnose():
                return subprocess.run(['lua-language-server', '--check=.', '--checklevel=Warning',
                                       f'--logpath={root / "logs"}'], cwd=root, text=True,
                                      stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=30)
            valid = diagnose()
            self.assertEqual(valid.returncode, 0, valid.stdout)
            probe.write_text(probe.read_text() + """
Mod.SourceLocation('bad')
Mod.Game.TileCollision(10, 4, 'left')
Mod.Game.SetRadialLight(1, 10, 0x112233, string.rep('x',257), 0, 'up')
progress.caught('invalid', 151)
rules.cost('invalid')
upgrade(true, 'invalid', 2)
entries.decode(7)
patrol.GetNPC(1)
actor:Teleport('invalid', 2)
patrol.Move.wait('invalid')
battle.profile(true)
Trainer.place(false)
storage(42)
quests.wildBattle(25, 12, false)
""")
            invalid = diagnose()
            # LuaLS can report several mismatched alternatives on a single call.
            diagnostics = invalid.stdout.split('probe.lua:')[1:]
            self.assertEqual(len(diagnostics), 14, invalid.stdout)
            self.assertTrue(all('param-type-mismatch' in d for d in diagnostics), invalid.stdout)


if __name__ == '__main__':
    unittest.main()
