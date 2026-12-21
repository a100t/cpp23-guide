"""Check all distributed artifacts against the compiled inputs."""
import os
from pathlib import Path
from zipfile import ZipFile
import pymupdf as pdf
from playwright.sync_api import sync_playwright

import assemble
import core
import project
import workbench


def normalized(text):
    return '\n'.join(line.rstrip() for line in text.splitlines() if line.strip())


def output(text):
    return 'OUTPUT ' + text.replace('\n', ' ↵ ')


def flat(text):
    return ' '.join(text.split())


def inspect_pdf(rows):
    assert core.read(Path('cpp23-v9.typ')) == assemble.source(rows)
    book = pdf.open('cpp23-v9.pdf')
    assert len(book) == 51 and [p for _, _, p in book.get_toc()] == list(range(2,52))
    targets = {}
    count = 0
    for p, pg in enumerate(book, 1):
        assert pg.rect.width == 332
        for block in pg.get_text('dict',clip=pdf.INFINITE_RECT())['blocks']:
            for line in block.get('lines', []):
                for span in line['spans']:
                    x, y, u, v = span['bbox']
                    assert 14 <= x < u <= 318 and 2 < y < v < pg.rect.height-3, (p,span)
                    assert '\ufffd' not in span['text']
        pg.get_pixmap(matrix=pdf.Matrix(.8,.8))
        targets[p] = set()
        for link in pg.get_links():
            assert link['kind'] == pdf.LINK_GOTO and 0 <= link['page'] < len(book) and link['from'] in pg.rect, (p,link)
            targets[p].add(link['page']+1)
            count += 1
        if p > 1:
            compare = 45+(p-3)//6 if 3 <= p <= 32 else 45
            assert {2, 39, 50, compare, p+1 if p<len(book) else 2} <= targets[p], p
        if not 3 <= p <= 38:
            continue
        row = rows[p-3]
        assert row['related'] in targets[p] and p in targets[p], p
        rects = [d['rect'] for d in pg.get_drawings() if d['fill'] and
                 abs(d['rect'].width-296)<.1 and d['rect'].height>10]
        panels = [pg.get_text('text',clip=r).rstrip('\n') for r in rects]
        assert len(panels) == (7 if p<=32 else 5), (p, panels)
        assert normalized(panels[0]) == normalized(row['code']), p
        assert panels[2:5] == [code for code,_ in row['notes']], (p,panels[2:5])
        if p <= 32:
            assert flat(panels[1]) == flat(output(row['answer'])), (p,panels[1])
            assert flat(panels[6]) == flat(output(row['result'])), (p,panels[6])
            minus, plus = panels[5].replace('−\n','−').replace('+\n','+').splitlines()
            assert minus.startswith('−') and minus[1:].lstrip() == row['old'], (p,minus)
            assert plus.startswith('+') and plus[1:].lstrip() == ('Remove that line.' if row['new']=='~' else row['new']), (p,plus)
        else:
            assert flat(panels[1]) == flat(row['answer']), p
    assert set(range(3,39,6)) | {39,40,41,42,43} <= targets[2]
    assert set(range(3,21)) <= targets[43] and set(range(21,39)) <= targets[44]
    for p in range(45,50):
        pg=book[p-1]
        cards=[l for l in pg.get_links() if abs(l['from'].width-296)<.1]
        assert len(cards)==6
        for i, link in enumerate(cards):
            row = rows[(p-45)*6+i]
            assert link['page']+1 == row['p']
            card = flat(pg.get_text('text', clip=link['from']))
            for part in [row['old'],row['new'] if row['new']!='~' else '(line removed)',
                         row['answer'].replace('\n',' ↵ '),row['result'].replace('\n',' ↵ ')]:
                assert flat(part) in card, (p,part,card)
    for i,(term,dest) in enumerate(assemble.lookup()):
        pg=book[49+i//36]
        entry=pg.get_links()[2+i%36]
        assert entry['page']+1 == dest and term in pg.get_text('text',clip=entry['from']), term
    print(f'{len(book)} pages, 50 bookmarks, {count} links, 36 listings, 108 excerpts, 30 comparisons and 72 terms verified')


def inspect_zip(rows):
    with ZipFile('cpp23-v9-examples.zip') as z:
        assert z.testzip() is None
        base = 'cpp23-v9-examples/'
        for row in rows[:30]:
            prefix = base+f"p{row['p']:03}/"
            for name, field in [('main','code'),('edit','edited')]:
                assert z.read(prefix+name+'.cpp').decode() == row[field]+'\n'
        for folder, step in [('timebox',0),('solution',3)]:
            for name, code in project.sources(step).items():
                if name != 'README.md':
                    assert z.read(base+folder+'/'+name).decode() == code, (folder,name)
    print('ZIP source identity verified for all program pairs and both project versions')


def inspect_browser(rows):
    html = core.read(Path('index.html'))
    assert html == core.read(Path('cpp23-v9.html')) == workbench.build(rows)
    assert '<script' not in html and '.pdf' not in html and 'src=' not in html
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel=os.getenv('BROWSER_CHANNEL') or None)
        tab = browser.new_page(viewport={'width':1220, 'height':880}, offline=True,java_script_enabled=False)
        tab.set_default_timeout(4500)
        tab.goto(Path('index.html').resolve().as_uri())
        assert tab.locator('article:visible').count()==1
        assert tab.evaluate('Array.from(document.links).every(a=>a.hash && document.getElementById(a.hash.slice(1)))')
        for row, exercise in zip(rows,workbench.exercises(rows),strict=True):
            p=row['p']
            card=tab.locator(f'#s{p}')
            gap=card.locator('.gap')
            gap.fill('wrong')
            assert card.locator('.retry').is_visible(),p
            gap.fill(exercise['answer'])
            assert card.locator('.matched').is_visible(),p
            actual=card.locator('.complete .src').evaluate('''node=>{
                const copy=node.cloneNode(true); const field=copy.querySelector('input');
                field.replaceWith(document.createTextNode(node.querySelector('input').value));return copy.textContent;
            }''')
            assert actual == exercise['marked'].replace('«»',exercise['answer']), (p,actual)
            if p <= 32:
                card.get_by_text('Predict',exact=True).click()
                assert card.locator('.predict .src').text_content() == row['code'],p
                assert not card.locator('.explain').is_visible()
                for option in ('error','other','right'):
                    card.locator(f'[value={option}]').check()
                    assert card.locator('.explain .'+option).is_visible(),(p,option)
                assert card.locator('.explain pre').text_content() == row['answer']
            card.get_by_text('Explore',exact=True).click()
            assert card.locator('.read .base .src').text_content()==row['code'],p
            assert card.locator('.note:visible').count()==3
            if p<=32:
                card.get_by_text('Edited',exact=True).click()
                assert card.locator('.read .edited .src').text_content()==row['edited'],p
                assert card.locator('.read .edited .result pre').text_content()==row['result'],p
            card.get_by_text('Complete',exact=True).click()
            card.locator('.advance').click()
        tab.locator('.topic-link').click()
        assert tab.locator('.pick:visible').count()==36
        assert tab.locator('.gap:valid').count()==36
        tab.locator('.theme').click()
        tab.locator('.pick.p3').click()
        tab.locator('#s3 button[type=reset]').click()
        assert tab.locator('.gap:valid').count()==35
        tab.locator('#s3 summary').first.click()
        assert tab.locator('#s3 details[open]').count()==1
        for width in (320,390,820,1080):
            tab.set_viewport_size({'width':width,'height':800})
            assert tab.evaluate('document.documentElement.scrollWidth <= innerWidth'), width
        browser.close()
    print('All 36 completions and 30 predictions passed offline with JavaScript disabled')


if __name__ == '__main__':
    rows = core.lessons() + project.chapters()
    inspect_pdf(rows)
    inspect_zip(rows)
    inspect_browser(rows)
