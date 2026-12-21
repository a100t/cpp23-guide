"""Cross-check the rendered guide, independent source files and offline exercises."""
from base64 import b64decode
from pathlib import Path
from zipfile import ZipFile
import os
import sys

import pymupdf as pdf
from playwright.sync_api import sync_playwright

import book16
import content
import guide16
from content import read


def lines(text):
    return '\n'.join(line.rstrip() for line in text.splitlines() if line.strip())


def flat(text):
    return ' '.join(text.split())


def panels(pg):
    return [pg.get_text('text',clip=x['rect']).rstrip('\n') for x in pg.get_drawings()
            if x['fill'] and abs(x['rect'].width-296)<.1 and x['rect'].height>10]


def verify_book(edition, rows, tables, total=84):
    doc=pdf.open(f'cpp23-v{edition}.pdf')
    assert len(doc)==total and [p for _,_,p in doc.get_toc()]==list(range(1,total+1))
    links={}
    for p,pg in enumerate(doc,1):
        assert pg.rect.width==332
        pg.get_pixmap(matrix=pdf.Matrix(.8,.8))
        for b in pg.get_text('dict',clip=pdf.INFINITE_RECT())['blocks']:
            for line in b.get('lines',[]):
                for span in line['spans']:
                    x,y,u,v=span['bbox']
                    assert 14<=x<u<=318 and 2<y<v<pg.rect.height-3 and '\ufffd' not in span['text'],(p,span)
        regions=pg.get_links()
        assert all(l['kind']==1 and l['from'] in pg.rect and 0<=l['page']<total for l in regions),p
        dest=links[p]=[l['page']+1 for l in regions]
        assert dest[-5:]==[1,3 if 40<=p<=75 else 2,76,p-1 if p>1 else total,p+1 if p<total else 1],(p,dest)
        if 4<=p<=75:
            row=rows[p-4]
            headers,decls,body=row.fields
            expected=[s for s in (decls,body) if s]+['OUTPUT\n'+row.answer]+[s for s,_ in row.notes]
            if row.num==62: expected.insert(0,'SCORES.TXT\n'+content.fixture.strip())
            visible=panels(pg)
            assert [lines(s) for s in visible[:-1]]==[lines(s) for s in expected],(p,visible)
            assert flat(headers) in flat(pg.get_text()),(p,headers)
            assert row.related+3 in dest and rows[row.related-1].title in flat(visible[-1]),(p,visible[-1])
            assert dest[-11:-5]==list(range(4+6*row.group,10+6*row.group)),p
        if 76<=p<=84:
            items=tables[p-76][2]
            assert dest[2:12]==[n+3 for n,*_ in items],p
            assert [flat(s) for s in panels(pg)[:10]]==[flat(entry[2]) for entry in items],p
    assert {2,3,42,43,*range(4,76,6),*range(76,85)} <= set(links[1]),links[1]
    assert links[2][2:38]==list(range(4,40)) and links[3][2:38]==list(range(40,76))
    print(total,'pages;',sum(map(len,links.values())),'link regions; all 72 examples, 144 excerpts and 90 decisions matched')
    return doc,links


def archive(edition, rows):
    with ZipFile(f'cpp23-v{edition}-examples.zip') as z:
        assert z.testzip() is None
        folder=f'cpp23-v{edition}/'
        assert z.read(folder+'scores.txt').decode()==content.fixture
        for r in rows:
            assert z.read(folder+r.filename).decode()==r.program+'\n',r.num
            assert z.read(folder+f'output/{r.num:02}.txt').decode()==r.answer+'\n',r.num
    print('Source and output files matched for',len(rows),'programs')


def browser(edition,rows,extra=None):
    file=Path(f'cpp23-v{edition}.html')
    assert read(file)==read(Path('index.html')) and '<script' not in read(file)
    with sync_playwright() as pw:
        b=pw.chromium.launch(channel=os.getenv('BROWSER_CHANNEL') or None)
        tab=b.new_page(java_script_enabled=False,offline=True,viewport={'width':1240,'height':840})
        tab.goto(file.resolve().as_uri())
        assert tab.locator('.jump:visible').count()>=72
        assert tab.evaluate('Array.from(document.links).every(a=>a.hasAttribute("download") || (a.hash && document.getElementById(a.hash.slice(1))))')
        tab.get_by_text('All code',exact=True).click()
        assert tab.locator('.topic:visible').count()>=72
        for r,drill in zip(rows,guide16.drills(rows),strict=True):
            panel=tab.locator(guide16.link(r.num))
            link=panel.locator('.download').first
            assert b64decode(link.get_attribute('href').split(',',1)[1]).decode()==r.program+'\n'
            assert panel.locator('.full').text_content()==r.program,r.num
            assert panel.locator('.body').inner_text()==r.fields[2],r.num
            assert panel.locator('.result pre').last.inner_text()==r.answer,r.num
            assert panel.locator('.note pre').all_inner_texts()==[snippet for snippet,_ in r.notes],r.num
            assert panel.locator('.related').get_attribute('href')==guide16.link(r.related)
            panel.locator('.practice > summary').click()
            field=panel.locator('.challenge input')
            field.fill('incorrect!')
            assert panel.locator('.check .no').is_visible(),r.num
            field.fill(drill[1])
            assert panel.locator('.check .yes').is_visible(),r.num
        tab.locator('header').get_by_text('Choose',exact=True).click()
        assert tab.locator('#choose .choice:visible').count()==90
        tab.locator('header label').click()
        for w in [320,390,820,1280]:
            tab.set_viewport_size({'width':w,'height':850})
            for target in ('#topics','#t39','#t40','#t41','#t42','#t62','#choose','#table8'):
                tab.evaluate('id=>document.querySelector(`a[href="${id}"]`).click()',target)
                assert tab.locator(target).is_visible() and tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),(w,target)
        if extra: extra(tab)
        b.close()
    print('Offline downloads, 72 recall fields, complete programs and responsive navigation passed')


if __name__=='__main__':
    data=content.topics()
    boards=content.tables()
    if '--site' not in sys.argv:
        assert read(Path('cpp23-v16.typ'))==book16.source(data,boards)
        verify_book(16,data,boards)
        archive(16,data)
    if '--book' not in sys.argv:
        assert read(Path('cpp23-v16.html'))==guide16.website(data,boards)
        browser(16,data)
