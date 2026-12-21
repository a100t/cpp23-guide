"""Verify the field guide against its catalogue, including the reader-facing code."""
from base64 import b64decode
import os
from pathlib import Path
import sys
from zipfile import ZipFile

import pymupdf as pdf
from playwright.sync_api import sync_playwright

from catalogue import catalogue, content, read
import render
from audit import flat, lines, panels


def check_book(guide, expected_source, extra_pages=0):
    prefix = f'cpp23-v{guide.edition}'
    assert read(Path(prefix+'.typ')) == expected_source
    doc = pdf.open(prefix+'.pdf')
    total = guide.last_page+extra_pages
    assert len(doc) == total and [p for _,_,p in doc.get_toc()] == list(range(1,total+1))
    links = {}
    for p, pg in enumerate(doc, 1):
        assert pg.rect.width == 332
        pg.get_pixmap(matrix=pdf.Matrix(.8,.8))
        for block in pg.get_text('dict',clip=pdf.INFINITE_RECT())['blocks']:
            for line in block.get('lines',[]):
                for span in line['spans']:
                    x,y,u,v=span['bbox']
                    assert 14<=x<u<=318 and 2<y<v<pg.rect.height-3 and '\ufffd' not in span['text'],(p,span)
        regions=pg.get_links()
        assert all(link['kind']==1 and link['from'] in pg.rect and 0<=link['page']<total for link in regions),p
        dest=links[p]=[link['page']+1 for link in regions]
        index = 3 if 4+6*guide.split<=p<guide.first_table else 2
        assert dest[-5:]==[1,index,guide.first_table,p-1 if p>1 else total,p+1 if p<total else 1],(p,dest)
        if 4<=p<guide.first_table:
            row=guide.rows[p-4]
            headers,decls,body=row.fields
            expected=[s for s in (decls,body) if s]+['OUTPUT\n'+row.answer]+[s for s,_ in row.notes]
            if row.num==62:
                expected.insert(0,'SCORES.TXT\n'+content.fixture.strip())
            visible=panels(pg)
            assert [lines(s) for s in visible[:len(expected)]]==[lines(s) for s in expected],(p,visible)
            assert flat(headers) in flat(pg.get_text()),(p,headers)
            assert row.related+3 in dest and guide.rows[row.related-1].title in flat(visible[-1]),(p,visible[-1])
            assert dest[-11:-5]==list(range(4+6*row.group,10+6*row.group)),p
        if guide.first_table<=p<=guide.last_page:
            items=guide.tables[p-guide.first_table][2]
            assert dest[2:12]==[n+3 for n,*_ in items],p
            assert [flat(s) for s in panels(pg)[:10]]==[flat(entry[2]) for entry in items],p
    assert {2,3,42,43,*range(4,guide.first_table,6),*range(guide.first_table,guide.last_page+1)}<=set(links[1])
    for half in range(2):
        start=4+6*guide.split*half
        end=min(guide.first_table,start+6*guide.split)
        assert links[2+half][2:2+end-start]==list(range(start,end))
    print(f'{total} pages, {sum(map(len,links.values()))} internal link regions, {len(guide.rows)*2} code excerpts verified')
    return doc,links


def check_zip(guide):
    folder=f'cpp23-v{guide.edition}'
    with ZipFile(folder+'-examples.zip') as z:
        assert z.testzip() is None
        assert z.read(folder+'/scores.txt').decode()==content.fixture
        for r in guide.rows:
            assert z.read(folder+'/'+r.filename).decode()==r.program+'\n',r.num
            assert z.read(folder+f'/output/{r.num:02}.txt').decode()==r.answer+'\n',r.num
        print('ZIP matches checked programs and output:',len(guide.rows))


def check_web(guide,expected_html,extra=None):
    file=Path(f'cpp23-v{guide.edition}.html')
    assert read(file)==read(Path('index.html'))==expected_html and '<script' not in expected_html
    with sync_playwright() as pw:
        browser=pw.chromium.launch(channel=os.getenv('BROWSER_CHANNEL') or None)
        tab=browser.new_page(java_script_enabled=False,offline=True,viewport={'width':1240,'height':840})
        tab.goto(file.resolve().as_uri())
        assert tab.locator('.jump:visible').count()==len(guide.rows)
        assert tab.evaluate('Array.from(document.links).every(a=>a.hasAttribute("download") || (a.hash && document.getElementById(a.hash.slice(1))))')
        tab.get_by_text('All code',exact=True).click()
        assert tab.locator('.topic:visible').count()==len(guide.rows)
        for r,drill in zip(guide.rows,guide.recall,strict=True):
            panel=tab.locator(render.link(r.num))
            link=panel.locator('.download').first
            assert b64decode(link.get_attribute('href').split(',',1)[1]).decode()==r.program+'\n'
            assert panel.locator('.full').text_content()==r.program,r.num
            if r.fields[1]:
                assert panel.locator('.declarations').inner_text()==r.fields[1],r.num
            assert panel.locator('.body').inner_text()==r.fields[2],r.num
            assert panel.locator('.left .result pre').last.inner_text()==r.answer,r.num
            assert panel.locator('.note pre').all_inner_texts()==[snippet for snippet,_ in r.notes],r.num
            assert panel.locator('.related').get_attribute('href')==render.link(r.related)
            panel.locator('.practice > summary').click()
            field=panel.locator('.challenge input')
            field.fill('incorrect!')
            assert panel.locator('.check .no').is_visible(),r.num
            field.fill(drill[1])
            assert panel.locator('.check .yes').is_visible(),r.num
        tab.locator('header').get_by_text('Choose',exact=True).click()
        assert tab.locator('#choose .choice:visible').count()==sum(len(table[2]) for table in guide.tables)
        tab.locator('header label').click()
        for w in [320,390,820,1280]:
            tab.set_viewport_size({'width':w,'height':850})
            for target in ('#topics','#t39','#t40','#t41','#t42','#t62','#t75','#t82','#t84','#choose','#table8'):
                tab.evaluate('id=>document.querySelector(`a[href="${id}"]`).click()',target)
                assert tab.locator(target).is_visible() and tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),(w,target)
        if extra:
            extra(tab)
        browser.close()
    print('Offline reference, syntax checks, downloads, navigation and responsive views verified')


if __name__=='__main__':
    guide=catalogue()
    if '--site' not in sys.argv:
        check_book(guide,render.book(guide))
        check_zip(guide)
    if '--book' not in sys.argv:
        check_web(guide,render.website(guide))
