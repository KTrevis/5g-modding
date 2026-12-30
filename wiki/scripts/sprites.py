"""Render transparent front poses and idle loops from the local Black archive."""
from concurrent.futures import ProcessPoolExecutor
import hashlib
import os
from pathlib import Path
import sys

WIKI = Path(__file__).resolve().parents[1]
ROOT = WIKI.parent
sys.path.insert(0, str(ROOT / "aletheia/tools/assets"))
from narc import Narc
import rig

try:
    from PIL import Image
except ModuleNotFoundError:
    # Reuse the game's asset environment when system Python lacks Pillow.
    sys.path.insert(0, str(ROOT / "assets/heartgold"))
    import cache
    python = cache.python()
    if python == Path(sys.executable):
        raise
    os.execv(python, [str(python), *sys.argv])

OUT = WIKI / "public/sprites"


def render(archive, species):
    base = species * rig.BLOCK_STRIDE
    tiles, cells, groups, anim, *_ = rig.load_rig_block(archive, base, 9)
    nodes = rig.parse_nmcr(groups).rest_pose()
    motion = rig.parse_nanr(anim)
    palette = rig.build_bank_palette([archive.read(base + 18)])
    # Sample the full idle loop at half the DS refresh rate. Round absolute
    # times to GIF centiseconds so individual rounding errors don't add up.
    end = max(motion.total_duration(node.anim_seq_idx) for node in nodes)
    times = []
    previous = None
    for t in range(0, end, 2):
        pose = tuple(motion.frame_index_at_time(node.anim_seq_idx, t) for node in nodes)
        if pose != previous:
            times.append(t)
            previous = pose
    ticks = [round(t * 100 / rig.NDS_FPS) for t in [*times, end]]
    delays = [10 * max(2, b - a) for a, b in zip(ticks, ticks[1:])]
    w, h, poses = rig.compose_pose_multi(
        rig.parse_ncgr(tiles), rig.parse_ncer(cells), nodes, motion, times)
    # Share a single canvas across the loop, preserving native pixel scale.
    size = max(96, w, h)
    colors = bytes(channel for rgb in palette for channel in rgb)
    frames = []
    for pixels in poses:
        frame = Image.new("P", (size, size))
        frame.putpalette(colors)
        frame.paste(Image.frombytes("P", (w, h), bytes(pixels)), ((size - w) // 2, (size - h) // 2))
        frames.append(frame)
    frames[0].save(OUT / f"{species}.png", transparency=0)
    frames[0].save(OUT / f"{species}.gif", save_all=True, append_images=frames[1:],
                   loop=0, duration=delays, transparency=0, disposal=2, optimize=False)


def render_batch(source, ids):
    archive = Narc(source.read_bytes())
    for species in ids:
        render(archive, species)


def main(ids):
    data = Path(os.environ.get("DATA", ROOT / "extract/black/raw"))
    source = data / "a/0/0/4"
    if not source.is_file():
        sys.exit(f"Missing Black sprite archive {source}. Run ./scripts/assets/game-assets prepare or set DATA.")
    OUT.mkdir(parents=True, exist_ok=True)
    stamp = WIKI / ".sprites.sha256"
    key = hashlib.sha256(source.read_bytes())
    for path in (Path(__file__), Path(rig.__file__)):
        key.update(path.read_bytes())
    digest = key.hexdigest()
    cached = stamp.exists() and stamp.read_text() == digest
    pending = []
    for species in ids:
        if cached and all((OUT / f"{species}.{ext}").is_file() for ext in ("gif", "png")):
            continue
        pending.append(species)
    if pending:
        stamp.unlink(missing_ok=True)
        workers = min(4, os.cpu_count() or 1, len(pending))
        with ProcessPoolExecutor(max_workers=workers) as pool:
            jobs = [pool.submit(render_batch, source, pending[i::workers]) for i in range(workers)]
            for job in jobs:
                job.result()
    for path in OUT.iterdir():
        if path.suffix in (".png", ".gif") and path.stem.isdigit() and int(path.stem) not in ids:
            path.unlink()
    stamp.write_text(digest)
    count = len(pending)
    print(f"Rendered {count} sprites, reused {len(ids) - count}")


if __name__ == "__main__":
    main(list(map(int, sys.argv[1:])))
