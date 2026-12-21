"""Check the exported v5 guide against the tested programs and authoring inputs."""
import json
import re
from pathlib import Path
from zipfile import ZipFile

import pymupdf as pdf

from repairs import load

root = Path(__file__).parent
source = Path('cpp23-v5.typ').read_text(encoding='utf-8')
doc = pdf.open('cpp23-v5.pdf')
toc = doc.get_toc()
programs = json.loads((root / 'lessons.json').read_text(encoding='utf-8'))
fixes = load(verify=False)  # assemble.py --final already matched the compiler output.
assert '#let strict = true' in source and len(doc) == 186 and len(toc) == 198
assert len(programs) == 159 and len(fixes) == 32
lessons = source.split('#set page(height:height)')[0].split('\n#lesson(')[1:]
assert len(lessons) == len(programs)
quoted = r'"(?:\\.|[^"\\])*"'
starts = list(range(6, 162, 13))
cases = [p + 12 for p in starts]
repairs = []
links = {}
urls = set()
sizes = {'titles': [], 'programs': [], 'excerpts': [], 'repairs': []}


def flat(s):
    return ' '.join(s.split())


def code(s):
    # PDF extraction omits blank lines and some trailing spaces.
    return '\n'.join(line.rstrip() for line in s.splitlines() if line.strip())


def output(s):
    if not s:
        return 'NO OUTPUT'
    if s.startswith('~'):
        return 'TYPES ' + s[1:]
    return 'OUTPUT ' + s.replace('\n', ' ↵ ')


def spans(page, area):
    return [s for b in page.get_text('dict', clip=area)['blocks'] if b['type'] == 0
            for line in b['lines'] for s in line['spans'] if s['text'].strip()]


def textbox(page, area):
    # Clip in MuPDF rather than walking every character on a long page per panel.
    return page.get_text('text', clip=area).rstrip('\n')


def targets(p):
    return {link['page'] + 1 for link in links[p]}


def rows(p):
    return [link for link in links[p] if abs(link['from'].width - 296) < .1]


def check_lesson(p, pg, text, page_spans):
    original, want, edited, result, key = programs[str(p)]
    lesson = lessons[p - 3]
    header = re.match(rf'(\d+), ({quoted}), ({quoted}), (\d+),\n', lesson)
    number, title, _, related = json.loads('[' + header[0].rstrip(',\n') + ']')
    assert p == number and [2, title, p] in toc, (p, title)
    assert {p, related} <= targets(p) and text.count('↑ Code') == 2, p
    assert f'↗ {related:02}' in text and 'Change one thing' in text, p
    assert (key in fixes) == result.startswith('!'), p
    rects = [d['rect'] for d in pg.get_drawings() if d['fill'] and
             abs(d['rect'].width - 296) < .1 and d['rect'].height > 10]
    assert len(rects) == (11 if key in fixes else 8), (p, rects)
    assert rects[0].y0 < 85 and abs(rects[0].y1 - rects[1].y0) < .1, p
    assert rects[-1].y1 <= pg.rect.height - 41, p
    panels = [textbox(pg, r) for r in rects]
    assert code(panels[0]) == code(original), (p, panels[0])
    assert flat(panels[1]) == flat(output(want)), (p, panels[1], want)
    sizes['titles'].append(max(s['size'] for s in page_spans if s['bbox'][1] < rects[0].y0))
    sizes['programs'].append(min(s['size'] for s in spans(pg, rects[0])))

    snippets = re.findall(rf'^  \(({quoted}), \[', lesson, re.M)
    assert len(snippets) == 3, p
    for j, snippet in enumerate(snippets, 2):
        assert panels[j] == json.loads(snippet), (p, j, panels[j], snippet)
        assert rects[j + 1].y0 - rects[j].y1 > 20, (p, 'missing explanation', j)
        sizes['excerpts'].append(min(s['size'] for s in spans(pg, rects[j])))

    edit, = re.findall(rf'^  ({quoted}), ({quoted}), ({quoted}),$', lesson, re.M)
    old, new, expected = map(json.loads, edit)
    minus, plus = panels[5].splitlines()
    assert minus.startswith('−') and minus[1:].lstrip() == old, (p, minus, old)
    assert plus.startswith('+') and plus[1:].lstrip() == (
        'Remove the marked text.' if new == '~' else new), (p, plus, new)
    assert code(original.replace(old, '' if new == '~' else new, 1)) == code(edited), p
    if key in fixes:
        repairs.append(p)
        _, msg, before, after, outcome, _, fixed = fixes[key]
        assert expected == ('!!' if key == 105 else '!'), p
        kind, heading, actual = panels[6].split('\n', 2)
        assert kind == ('LINKER ERROR' if key == 105 else 'COMPILE ERROR'), (p, kind)
        assert 'GCC 14.2' in heading and 'FINDER' in heading, p
        assert flat(actual.replace('-\n', '-')) == flat(msg), (p, actual, msg)
        for j, sign, value in [(7, '−', before), (8, '+', after)]:
            assert panels[j][0] == sign and code(panels[j][1:].lstrip()) == code(value.lstrip()), (p, j, panels[j], value)
            sizes['repairs'].append(min(s['size'] for s in spans(pg, rects[j])))
        assert edited.replace(before, after) == fixed and flat(panels[9]) == flat(output(outcome)), p
        assert 'REPAIR THE EDITED VERSION' in text, p
    else:
        assert flat(panels[6]) == flat(output(result)), (p, panels[6], result)

    revisit = re.findall(rf'\((\d+), ({quoted})\)', lesson.partition('revisit: ')[2])
    if p in cases:
        assert len(revisit) == 2 and 176 in targets(p), p
        buttons = [l for l in links[p] if 144 < l['from'].width < 145]
        assert len(buttons) == 2, p
        for button, (dest, label) in zip(buttons, revisit):
            assert button['page'] + 1 == int(dest) < p, (p, dest)
            assert json.loads(label) in textbox(pg, button['from']), (p, label)
    else:
        assert not revisit, p


for p, pg in enumerate(doc, 1):
    bounds = pg.rect
    text = pg.get_text()
    assert bounds.width == 332 and 'Draft' not in text, p
    page_spans = spans(pg, pdf.INFINITE_RECT())
    for span in page_spans:
        x0, y0, x1, y1 = span['bbox']
        assert 14 <= x0 < x1 <= 318 and 2 < y0 < y1 < bounds.height - 4, (p, span)
        assert '\ufffd' not in span['text'], (p, span)
    links[p] = []
    for link in pg.get_links():
        assert link['from'] in bounds, (p, link)
        if link['kind'] == pdf.LINK_URI:
            urls.add(link['uri'])
        else:
            assert link['kind'] == pdf.LINK_GOTO and 0 <= link['page'] < len(doc), (p, link)
            links[p].append(link)
    if p != 1:
        index = 162 + (p - 6) // 13 if 6 <= p <= 161 else 162
        footer = [l['page'] + 1 for l in links[p] if l['from'].y0 > bounds.height - 40]
        assert footer == [2, index, 177, 174, 186], (p, footer)
        assert text.endswith(f'{p:02} / 186\n'), p
    if 3 <= p <= 161:
        check_lesson(p, pg, text, page_spans)
    else:
        assert bounds.height == 636, p
    pg.get_pixmap(matrix=pdf.Matrix(.7, .7))

assert targets(1) == {2, 3, 174, 176, 177}
assert {3, *starts, 162, 174, 176, 177, 181, 186} <= targets(2)
assert [p for level, _, p in toc if level == 1] == [2, 3, *starts, *range(162, 187)]
for index, start in enumerate(starts, 162):
    assert [l['page'] + 1 for l in rows(index)] == [start, *range(start, start + 13)], index
    assert set(range(162, 174)) <= targets(index), index
assert [l['page'] + 1 for l in rows(176)] == [*cases, 174]
assert len(repairs) == 32
for offset, p in enumerate(repairs):
    index = 174 + offset // 16
    link = rows(index)[offset % 16]
    assert len(rows(index)) == 16 and link['page'] + 1 == p, (p, link)
    assert fixes[programs[str(p)][4]][0] in textbox(doc[index - 1], link['from']), p
    heading, = doc[p - 1].search_for('Change one thing')
    assert 0 <= heading.y0 - link['to'].y <= 10, (p, heading, link)
    back, = [l for l in links[p] if l['page'] + 1 == index and l['to'].y > 0]
    assert abs(link['from'].y0 - back['to'].y - 10) < .1, (p, back)
for p in range(177, 187):
    assert set(range(177, 187)) <= targets(p), p
    for row in rows(p):
        assert textbox(doc[p - 1], row['from']).rstrip().endswith(f"{row['page'] + 1:02}"), (p, row)
assert {43, 95, 160} <= targets(181) and 82 in targets(183)
assert len(urls) == 4 and urls == set(re.findall(r'#web\("([^"]+)"', source))
assert min(sizes['titles']) > 21.5 and min(sizes['programs']) > 11.54
assert min(sizes['excerpts']) > 11.54 and min(sizes['repairs']) > 11.44
print(f"{len(programs)} programs and edits, {len(sizes['excerpts'])} excerpts, {len(repairs)} diagnostics and repairs, {len(cases)} cases")
print(f'{len(doc)} pages, {len(toc)} bookmarks, {sum(map(len, links.values()))} internal link regions, {len(urls)} external addresses')
print('Minimum type sizes (pt):', {label: round(min(values), 2) for label, values in sizes.items()})

with ZipFile('cpp23-v5-examples.zip') as archive:
    base = 'cpp23-v5-examples/'
    index = archive.read(base + 'README.md').decode('utf-8')
    paths = {base + name for name in re.findall(r'\]\((p\d+/[^)]+)\)', index)}
    assert paths | {base + 'README.md'} == set(archive.namelist())
    assert archive.testzip() is None
    for p, (original, _, edit, _, key) in programs.items():
        prefix = f'{base}p{int(p):03}/'
        files = {'main.cpp': original}
        if key in fixes:
            files.update({'rejected.cpp': edit, 'repair.cpp': fixes[key][-1]})
        else:
            files['edit.cpp'] = edit
        results = archive.read(prefix + 'results.txt').decode('utf-8')
        for name, contents in files.items():
            assert name in results and archive.read(prefix + name) == (contents + '\n').encode('utf-8'), (p, name)
    assert sum(name.endswith('.cpp') for name in paths) == 350
print('ZIP: 350 C++ files match the checked variants; all index links resolve')
