"""Compare a dialogue with and without its first sound effect on a demo save."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile
import wave

from lua_fixtures import make_mod


def capture(root, args, enabled):
    mod = make_mod(root, source="""
local G = Mod.Game
Mod.OnFrame(function(t)
    if t ~= 920 then return end
    assert(G.FieldReady())
    if %s then assert(G.PlaySound(1365)) end
    assert(G.ShowMessage("Click!"))
    print("field-ready")
end)
""" % ("true" if enabled else "false"))
    wav = root / "sound.wav"
    env = dict(os.environ, GAME=str(args.game.resolve()), SAVE=str(args.save.resolve()),
               EIDOS_NO_AUDIO="1", EIDOS_AUDIO_WAV=str(wav), EIDOS_FAST_FORWARD="max")
    repo = Path(__file__).resolve().parents[2]
    result = subprocess.run(["sh", "eidos/tools/play-mods.sh", mod, "--frames", "980"],
                            cwd=repo, env=env, capture_output=True, text=True, timeout=90)
    if result.returncode or "field-ready" not in result.stdout:
        raise RuntimeError(result.stdout[-1000:] + result.stderr[-1000:])
    with wave.open(str(wav)) as stream:
        return stream.readframes(stream.getnframes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--game", type=Path, required=True)
    parser.add_argument("--save", type=Path, required=True)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as folder:
        control = capture(Path(folder) / "control", args, False)
        effect = capture(Path(folder) / "effect", args, True)
    # Both runs must agree until the request. Allow a few frames for loading.
    frame = len(control) / 980
    start, end = int(918 * frame), int(945 * frame)
    if len(effect) != len(control) or control[:start] != effect[:start]:
        raise RuntimeError("Audio already differs before the first field effect")
    if control[start:end] == effect[start:end]:
        raise RuntimeError("First field effect was accepted but did not reach the mix")
    print("field-sound-ok")


if __name__ == "__main__":
    main()
