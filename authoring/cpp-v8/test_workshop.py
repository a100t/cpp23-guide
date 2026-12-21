"""Check the workshop appendix, sources, local explanations and browser navigation."""
import json
import os
from pathlib import Path
import re
from zipfile import ZipFile
import pymupdf as pdf
from playwright.sync_api import sync_playwright
from workshop import read, render, workshops

labs = workshops()
assert read(Path('cpp23-v8.typ')) == render(labs)
doc = pdf.open('cpp23-v8.pdf')
assert len(doc) == 255 and len(doc.get_toc()) == 267
assert doc.get_toc()[-12:] == [[2, r.title, r.p] for r in labs]


def targets(p):
    return [l['page']+1 for l in doc[p-1].get_links() if l['kind'] == 1]


def normalize(s):
    return '\n'.join(line.rstrip() for line in s.splitlines() if line.strip())


assert 243 in targets(1) and 243 in targets(2)
assert targets(243)[:12] == list(range(244,256))
with ZipFile('cpp23-v8-examples.zip') as z:
    assert len([p for p in z.namelist() if p.endswith('.cpp')]) == 470
    assert 'Chapter 17' not in z.read('cpp23-v8-examples/README.md').decode()
    for lab in labs:
        p = lab.p
        pg = doc[p-1]
        rects = [d['rect'] for d in pg.get_drawings() if d['fill'] and
                 abs(d['rect'].width - 296) < .1 and d['rect'].height > 10]
        panels = [pg.get_text('text', clip=r).rstrip('\n') for r in rects]
        assert len(panels) == 8 and rects[0].y0 < 85, p
        assert set([243, lab.related, *[n for n, _ in lab.prereqs]]) <= set(targets(p)), p
        assert targets(p)[-9:-6] == [p, 243, 2 if p == 255 else p+1], p
        snippets = re.findall(r'^  \(("(?:\\.|[^"\\])*"), \[', lab.body, re.M)
        assert panels[2:5] == list(map(json.loads, snippets)), p
        minus, plus = panels[5].splitlines()
        alt = panels[0].replace(minus[1:].lstrip(), plus[1:].lstrip(), 1)
        for idx, (name, (program, expected)) in enumerate(lab.variants.items()):
            assert normalize([panels[0], alt][idx]) == normalize(program), (p, name)
            assert ' '.join(panels[1+5*idx].split()) == 'OUTPUT '+expected.replace('\n',' ↵ '), p
            assert z.read(f'cpp23-v8-examples/p{p}/{name}.cpp') == (program + '\n').encode()
print('12 workshop programs, 36 excerpts and 12 edits match PDF and ZIP')

with sync_playwright() as pw:
    browser = pw.chromium.launch(channel=os.getenv('BROWSER_CHANNEL') or None)
    tab = browser.new_page(viewport={'width':390,'height':844}, offline=True)
    tab.goto(Path('cpp23-v8.html').resolve().as_uri())
    assert tab.evaluate('all.length===195 && all.every(c=>c.notes.length===3)')
    tab.select_option('#mode','workshop')
    assert tab.locator('#jump option').count() == 12
    for row in labs:
        assert not tab.is_visible('#answer')
        tab.click('#go')
        assert tab.inner_text('#actual') == row.variants['main'][1]
        assert tab.locator('#notes p').count() == 3
        assert all(s in row.variants['main'][0].replace('\n',' ') or ''.join(s.split()) in ''.join(row.variants['main'][0].split()) for s in tab.locator('#notes pre').all_text_contents())
        tab.select_option('#variant',label='One edit')
        tab.click('#go')
        assert tab.inner_text('#actual') == row.variants['edit'][1] and not tab.is_visible('#notes')
        tab.click('#next')
    browser.close()
print('All 195 programs have offline annotations; workshop navigation and answer panels verified')
