"""Run python3 mods/kanto/tools/gym_tms.py /path/to/pret/pokefirered [--write]."""
import argparse
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
TABLE = ROOT / 'mods/kanto/extra_tm.txt'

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
    lines = TABLE.read_text().splitlines()
    masks = dict(tuple(map(int, line.split('='))) for line in lines if '=' in line and line[0] != '#')
    changed = []
    for index, name in enumerate(dex[1:387], 1):
        old = mask = masks.get(index, 0)
        for slot, tm in SLOTS.items():
            bit = 1 << slot - 96
            mask = mask | bit if tm in sets[name] else mask & ~bit
        if mask != old:
            changed.append(index)
            masks[index] = mask
    if changed and args.write:
        TABLE.write_text('\n'.join([line for line in lines if line.startswith('#')] +
            [f'{index} = {mask}' for index, mask in sorted(masks.items()) if mask]) + '\n')
    if changed and not args.write:
        sys.exit(f'Incorrect gym TM compatibility: {changed}')
    print(f'Checked 386 species, updated {len(changed)}')


if __name__ == '__main__':
    main()
