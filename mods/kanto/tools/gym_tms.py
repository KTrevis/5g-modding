"""After ./game-assets prepare, run python3 mods/kanto/tools/gym_tms.py /path/to/pret/pokefirered [--write]."""
import argparse
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'aletheia/tools/assets'))
import narc

REV = 'ce6406d8c2eaf46d543c8a2606de0c3cb1951982'
# Eidos custom TM slots, independent of the numbers printed on Kanto items.
SLOTS = {96: 'TM39_ROCK_TOMB', 99: 'TM03_WATER_PULSE',
         104: 'TM19_GIGA_DRAIN', 109: 'TM04_CALM_MIND'}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('repo')
    parser.add_argument('--write', action='store_true')
    args = parser.parse_args()

    def read(path):
        return subprocess.check_output(['git', '-C', args.repo, 'show', REV + ':' + path], text=True)

    dex = re.findall(r'^    NATIONAL_DEX_(\w+),', read('include/constants/pokedex.h'), re.M)
    data = read('src/data/pokemon/tmhm_learnsets.h')
    sets = dict(re.findall(r'\[SPECIES_(\w+)\]\s*= TMHM_LEARNSET\((.*?)\),', data, re.S))
    base = narc.parse_file(str(ROOT / 'extract/black/raw/a/0/1/6'))
    changed = []
    for index, name in enumerate(dex[1:387], 1):
        path = ROOT / 'mods/kanto/a/0/1/6' / str(index)
        old = path.read_bytes() if path.exists() else base.read(index)
        record = bytearray(old)
        for slot, tm in SLOTS.items():
            byte, bit = divmod(slot + 5, 8)
            offset = 40 + byte
            record[offset] &= ~(1 << bit)
            if tm in sets[name]:
                record[offset] |= 1 << bit
        if record != old:
            changed.append(index)
            if args.write:
                path.write_bytes(record)
    if changed and not args.write:
        sys.exit(f'Incorrect gym TM compatibility: {changed}')
    print(f'Checked 386 species, updated {len(changed)}')


if __name__ == '__main__':
    main()
