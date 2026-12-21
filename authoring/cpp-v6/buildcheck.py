"""Require identical inputs to the already-tested v5 build recipes, then run them."""
import subprocess
import sys

import pymupdf as pdf

from guide import prev, page

edition = sys.argv[1] if len(sys.argv) > 1 else '6'
current = pdf.open(f'cpp23-v{edition}.pdf')
reference = pdf.open('cpp23-v5.pdf')


def listings(pg):
    return [pg.get_text('text', clip=d['rect']) for d in pg.get_drawings()
            if abs(d['rect'].width - 296) < .1 and d['rect'].height > 20
            and d['fill'] and d['fill'][0] < .1]


for number in (6, 104, 185, 186):
    expected = listings(reference[number-1])
    assert expected and expected == listings(current[page(number)-1]), number
assert '-lstdc++exp' in current[209].get_text()
assert current[207].get_text().split('WHERE THE CANDIDATES')[0] == reference[183].get_text().split('WHERE THE CANDIDATES')[0]
subprocess.run([sys.executable, '-X', 'utf8', prev / 'buildcheck.py'], check=True)
