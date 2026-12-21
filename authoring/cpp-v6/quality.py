"""Compare the distributed PDF and ZIP directly with the v6 lesson model."""
import json
import re
from pathlib import Path
import sys
from zipfile import ZipFile

import pymupdf as pdf

from assemble import lexicon, source
from guide import lessons, read

edition = sys.argv[1] if len(sys.argv) > 1 else '6'
book = pdf.open(f'cpp23-v{edition}.pdf')
toc = book.get_toc()
rows = lessons()
text = read(Path(f'cpp23-v{edition}.typ'))
if edition == '6':
    assert text == source(rows), 'Stale v6 snapshot; run assemble.py --final'
    assert len(book) == 217 and len(toc) == 229
assert [p for level, _, p in toc if level == 1 and p <= 217] == [2, 3, *range(6, 186, 15), *range(186, 218)]
assert [(p, t) for level, t, p in toc if level == 2 and p <= 217] == [(r.p, r.title) for r in rows]
links = {}
urls = set()
sizes = {'programs': [], 'excerpts': [], 'repairs': []}
quoted = r'"(?:\\.|[^"\\])*"'


def flat(s):
    return ' '.join(s.split())


def code(s):
    return '\n'.join(line.rstrip() for line in s.splitlines() if line.strip())


def output(s):
    if not s:
        return 'NO OUTPUT'
    return 'TYPES ' + s[1:] if s.startswith('~') else 'OUTPUT ' + s.replace('\n', ' ↵ ')


def box(pg, rect):
    return pg.get_text('text', clip=rect).rstrip('\n')


def spans(pg, rect):
    return [s for b in pg.get_text('dict', clip=rect)['blocks'] if b['type'] == 0
            for line in b['lines'] for s in line['spans'] if s['text'].strip()]


def targets(p):
    return {link['page'] + 1 for link in links[p]}


def wide(p):
    return [link for link in links[p] if abs(link['from'].width - 296) < .1]


def lesson(row, pg):
    p = row.p
    program, want = row.variants['main']
    alt, expected = row.variants['rejected' if row.fix else 'edit']
    rects = [d['rect'] for d in pg.get_drawings() if d['fill'] and
             abs(d['rect'].width - 296) < .1 and d['rect'].height > 10]
    assert len(rects) == (11 if row.fix or row.probes else 8), (p, rects)
    assert rects[0].y0 < 85 and abs(rects[0].y1 - rects[1].y0) < .1, p
    assert rects[-1].y1 < pg.rect.height - 70, p
    panels = [box(pg, r) for r in rects]
    assert code(panels[0]) == code(program), (p, panels[0])
    assert flat(panels[1]) == flat(output(want)), (p, panels[1], want)
    sizes['programs'].append(min(s['size'] for s in spans(pg, rects[0])))
    snippets = re.findall(rf'^  \(({quoted}), \[', row.body, re.M)
    assert len(snippets) == 3, p
    for j, snippet in enumerate(snippets, 2):
        assert panels[j] == json.loads(snippet), (p, j, panels[j], snippet)
        assert rects[j+1].y0 - rects[j].y1 > 20, (p, j)
        sizes['excerpts'].append(min(s['size'] for s in spans(pg, rects[j])))
    minus, plus = panels[5].splitlines()
    assert minus.startswith('−') and plus.startswith('+'), p
    old, new = minus[1:].lstrip(), plus[1:].lstrip()
    assert code(program.replace(old, '' if new == 'Remove the marked text.' else new, 1)) == code(alt), p
    if row.fix:
        _, msg, before, after, result, _, fixed = row.fix
        stage, heading, actual = panels[6].split('\n', 2)
        assert stage == ('LINKER ERROR' if row.key == 105 else 'COMPILE ERROR'), p
        assert 'GCC 14.2' in heading and flat(actual.replace('-\n', '-')) == flat(msg), p
        for j, sign, piece in [(7, '−', before), (8, '+', after)]:
            assert panels[j][0] == sign and code(panels[j][1:].lstrip()) == code(piece.lstrip()), (p, j)
            sizes['repairs'].append(min(s['size'] for s in spans(pg, rects[j])))
        assert alt.replace(before, after) == fixed and flat(panels[9]) == flat(output(result)), p
    else:
        assert flat(panels[6]) == flat(output(expected)), (p, panels[6], expected)
    if row.probes:
        assert flat(panels[7]) == 'INPUT ORIGINAL FIXED', p
        for i, probe in enumerate(row.probes, 8):
            assert flat(panels[i]) == ' '.join(probe), (p, panels[i], probe)
    assert wide(p)[0]['page'] + 1 == row.related and f'↗ {row.related:02}' in panels[-1], p
    assert pg.get_text().count('↑ Code') == 3, p
    review = p + (185 - p) % 15 if p >= 6 and not row.probes else 211
    assert [l['page'] + 1 for l in links[p][-9:-6]] == [p, review, 212 if p == 185 else p + 1], p
    if p in range(18, 186, 15):
        revisit = re.findall(rf'\((\d+), ({quoted})\)', row.body.partition('revisit: ')[2])
        buttons = [l for l in links[p] if 144 < l['from'].width < 145]
        assert len(buttons) == len(revisit) == 2 and 200 in targets(p), p
        for button, (dest, label) in zip(buttons, revisit):
            assert button['page'] + 1 == int(dest) < p, (p, dest)
            assert json.loads(label) in box(pg, button['from']), (p, label)


for p, pg in enumerate(book, 1):
    bounds = pg.rect
    assert bounds.width == 332 and 'Draft' not in pg.get_text(), p
    for s in spans(pg, pdf.INFINITE_RECT()):
        x0, y0, x1, y1 = s['bbox']
        assert 14 <= x0 < x1 <= 318 and 2 < y0 < y1 < bounds.height - 4, (p, s)
        assert '\ufffd' not in s['text'], (p, s)
    links[p] = []
    for link in pg.get_links():
        assert link['from'] in bounds, (p, link)
        if link['kind'] == pdf.LINK_URI:
            urls.add(link['uri'])
        else:
            assert link['kind'] == pdf.LINK_GOTO and 0 <= link['page'] < len(book), (p, link)
            links[p].append(link)
    if p > 1:
        idx = 186 + (p-6)//15 if 6 <= p <= 185 else 186
        footer = [l['page'] + 1 for l in links[p] if l['from'].y0 > bounds.height - 40]
        assert footer == [2, idx, 212, 201, 198, 210], (p, footer)
        assert pg.get_text().endswith(f'{p:02} / {len(book)}\n'), p
    if 3 <= p <= 185:
        lesson(rows[p-3], pg)
    elif p <= 217:
        assert bounds.height == 636, p
    pg.get_pixmap(matrix=pdf.Matrix(.7, .7))

assert {2, 3, 198, 211, 212} <= targets(1)
assert {3, *range(6, 186, 15), 186, 198, 200, 201, 205, 210, 211, 212} <= targets(2)
for index, start in enumerate(range(6, 186, 15), 186):
    assert [l['page'] + 1 for l in wide(index)] == [start, *range(start, start + 15)], index
    assert set(range(186, 198)) <= targets(index), index
for index, start in [(200, 18), (211, 20)]:
    assert [l['page'] + 1 for l in wide(index)] == [*range(start, 186, 15), 198], index
fixes = [r for r in rows if r.fix]
assert len(fixes) == 32
for i, r in enumerate(fixes):
    index = 198 + i//16
    link = wide(index)[i % 16]
    assert link['page'] + 1 == r.p and r.fix[0] in box(book[index-1], link['from']), r.p
    heading, = book[r.p-1].search_for('Change one thing')
    assert 0 <= heading.y0 - link['to'].y <= 10, (r.p, link)
    back, = [l for l in links[r.p] if l['page'] + 1 == index and l['to'].y > 0]
    assert abs(link['from'].y0 - back['to'].y - 10) < .1, r.p
for p in range(201, 211):
    assert set(range(201, 211)) <= targets(p), p
    for link in wide(p):
        assert box(book[p-1], link['from']).rstrip().endswith(f"{link['page'] + 1:02}"), (p, link)
for i, (key, dest) in enumerate(lexicon()):
    index = 212 + i//34
    assert set(range(212, 218)) <= targets(index)
    link = links[index][i % 34]
    assert link['page'] + 1 == dest and key in box(book[index-1], link['from']), (index, key, link)
assert len(urls) == 4 and urls == set(re.findall(r'#web\("([^"]+)"', text))
assert min(sizes['programs']) > 11.54 and min(sizes['excerpts']) > 11.54 and min(sizes['repairs']) > 11.44
print(f'{len(book)} pages, {len(toc)} bookmarks, {sum(map(len, links.values()))} internal link regions, {len(urls)} external addresses')
print('Panels and minimum sizes:', {k: (len(v), round(min(v), 2)) for k, v in sizes.items()})

with ZipFile(f'cpp23-v{edition}-examples.zip') as archive:
    base = f'cpp23-v{edition}-examples/'
    index = archive.read(base + 'README.md').decode()
    paths = {base + name for name in re.findall(r'\]\((p\d+/[^)]+)\)', index)}
    assert paths | {base + 'README.md'} == set(archive.namelist())
    assert archive.testzip() is None
    for r in rows:
        folder = f'{base}p{r.p:03}/'
        results = archive.read(folder + 'results.txt').decode()
        for name, (program, want) in r.variants.items():
            assert archive.read(folder + name + '.cpp') == (program + '\n').encode(), (r.p, name)
            answer = r.fix[1] if name == 'rejected' else want.removeprefix('~') or 'No output'
            assert answer in results, (r.p, name)
    assert sum(path.endswith('.cpp') and int(path[len(base)+1:len(base)+4]) <= 185 for path in paths) == 446
print('204 lookup links, 12 reviews, 32 diagnostic jumps and returns, 446 ZIP programs verified')
