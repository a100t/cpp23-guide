"""Audit the published examples and their rendered contrasts against the tested sources."""
import os
from pathlib import Path
from zipfile import ZipFile
import pymupdf as pdf
from playwright.sync_api import sync_playwright

from publish import decisions, examples, read, source, syntax, website


def flat(s):
    return ' '.join(s.split())


def lines(s):
    return '\n'.join(x.rstrip() for x in s.splitlines() if x.strip())


def blocks(pg):
    return [pg.get_text('text',clip=d['rect']).rstrip('\n') for d in pg.get_drawings()
            if d['fill'] and abs(d['rect'].width-296)<.1 and d['rect'].height>10]


def contrast(r,panels):
    assert lines(panels[0])==lines(r.snippet()),(r.n,panels[0])
    assert flat(panels[1])==flat('OUTPUT '+r.output),(r.n,panels[1])
    minus,plus=panels[2].replace('−\n','−').replace('+\n','+').splitlines()
    assert minus[1:].lstrip()==r.old and plus[1:].lstrip()==r.new,(r.n,minus,plus)
    assert flat(panels[3])==flat('OUTPUT '+r.changed),(r.n,panels[3])


def inspect_book(edition,rows,sheets,total):
    book=pdf.open(f'cpp23-v{edition}.pdf')
    assert len(book)==total and [p for _,_,p in book.get_toc()]==list(range(1,total+1))
    links={}
    for n,pg in enumerate(book,1):
        assert pg.rect.width==332
        pg.get_pixmap(matrix=pdf.Matrix(.75,.75))
        for b in pg.get_text('dict',clip=pdf.INFINITE_RECT())['blocks']:
            for l in b.get('lines',[]):
                for s in l['spans']:
                    x,y,u,v=s['bbox']
                    assert 14<=x<u<=318 and 2<y<v<pg.rect.height-3 and '\ufffd' not in s['text'],(n,s)
        refs=pg.get_links()
        assert all(a['kind']==pdf.LINK_GOTO and a['from'] in pg.rect and 0<=a['page']<total for a in refs),n
        links[n]=[a['page']+1 for a in refs]
        assert links[n][-5:]==[1,2,39,total if n==1 else n-1,1 if n==total else n+1],n
        if 3<=n<=38:
            r=rows[n-3]
            s=sheets[n-3]
            panels=blocks(pg)
            contrast(r,panels)
            assert panels[4:]==[v for v in [s.context,*[c.code for c in s.cards],s.end] if v],n
            assert all(flat(c.gloss) in flat(pg.get_text().replace('-\n','-')) for c in s.cards),n
        if 39<=n<=44:
            entries=decisions()[n-39][2]
            assert links[n][2:10]==[item[0] for item in entries],n
            for _,task,form,rule in entries:
                assert flat(form) in flat(pg.get_text()),(n,form)
    assert set(range(3,45))<=set(links[1])
    print(len(book),'pages,',sum(map(len,links.values())),'internal links; 36 core examples, 180 forms and 48 decisions verified')
    return book,links


def inspect_zip(edition,rows,sheets):
    with ZipFile(f'cpp23-v{edition}-examples.zip') as z:
        assert z.testzip() is None
        base=f'cpp23-v{edition}/'
        for r in rows:
            folder=base+f'{r.n:02}/'
            assert z.read(folder+'main.cpp').decode()==r.program()+'\n'
            assert z.read(folder+'edit.cpp').decode()==r.program(True)+'\n'
            assert z.read(folder+'results.txt').decode()==f'main.cpp\n{r.output}\n\nedit.cpp\n{r.changed}\n'
        for name,text in syntax.listings(sheets).items():
            assert z.read(base+'forms/'+name).decode()==text
    print('Archive:',2*len(rows),'runnable variants and',len(sheets),'syntax files verified')


def inspect_web(edition,rows,sheets,extra=None):
    file=Path(f'cpp23-v{edition}.html')
    html=read(file)
    assert html==read(Path('index.html')) and '<script' not in html and '@@' not in html
    with sync_playwright() as pw:
        browser=pw.chromium.launch(channel=os.getenv('BROWSER_CHANNEL') or None)
        tab=browser.new_page(offline=True,java_script_enabled=False,viewport={'width':1280,'height':860})
        tab.set_default_timeout(10000)
        tab.goto(file.resolve().as_uri())
        assert tab.evaluate('Array.from(document.links).every(a=>a.hasAttribute("download")||(a.hash && document.getElementById(a.hash.slice(1))))')
        assert tab.locator('.sheet:visible').count()==1
        for r in rows[:36]:
            tab.evaluate('n=>document.querySelector(`.j${n}`).click()',r.n)
            panel=tab.locator(f'#s{r.n}')
            for edited in (False,True):
                if edited: panel.locator('.switch').click()
                active=panel.locator('.version:visible')
                assert active.locator('.sample').inner_text()==r.snippet(edited),r.n
                assert active.locator('.output pre').inner_text()==(r.changed if edited else r.output),r.n
                active.locator('summary').click()
                assert active.locator('.full').inner_text()==r.program(edited),r.n
        tab.locator('header a[href="#choose"]').click()
        assert tab.locator('.choice:visible').count()==48
        tab.locator('.choice').first.click()
        tab.get_by_text('Forms',exact=True).click()
        tab.evaluate('document.querySelector(".show-everything").click()')
        assert tab.locator('.form .example:visible').all_inner_texts()==[c.code for s in sheets for c in s.cards]
        tab.get_by_text('Write',exact=True).click()
        assert tab.locator('.challenge input:visible').count()==180
        assert tab.evaluate('''cards=>cards.every(([id,answer])=>{
            const field=document.getElementById(id);field.value='invalid!';if(field.validity.valid)return false;
            field.value=answer;return field.validity.valid;
        })''',[(f'gap-{s.n}-{i}',c.answer) for s in sheets for i,c in enumerate(s.cards,1)])
        assert tab.locator('.actions strong:visible').count()==36
        tab.get_by_text('Use',exact=True).click()
        tab.locator('.theme').click()
        for width in [320,390,800,1280]:
            tab.set_viewport_size({'width':width,'height':830})
            for dest in ('#topics','#s3','#s16','#s32','#choose'):
                tab.evaluate('dest=>document.querySelector(`a[href="${dest}"]`).click()',dest)
                assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),(dest,width)
        if extra: extra(tab)
        browser.close()
    print('Offline original/edit programs, outputs, forms, recall, decisions and responsive layout passed')


if __name__=='__main__':
    rows=examples()
    sheets=syntax.sheets()
    assert read(Path('cpp23-v13.typ'))==source(rows)
    assert read(Path('cpp23-v13.html'))==website(rows,sheets)
    inspect_book(13,rows,sheets,44)
    inspect_zip(13,rows,sheets)
    inspect_web(13,rows,sheets)
