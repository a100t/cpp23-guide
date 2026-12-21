"""Verify the actual teaching materials, including the kit downloaded while offline."""
import os
from pathlib import Path
import subprocess as sp
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import pymupdf as pdf
from playwright.sync_api import sync_playwright

import book
import course
from course import root, read
import site_v11


def lines(s):
    return '\n'.join(part.rstrip() for part in s.splitlines() if part.strip())


def flat(s):
    return ' '.join(s.split())


def panels(pg):
    return [pg.get_text('text',clip=b['rect']).rstrip('\n') for b in pg.get_drawings()
            if b['fill'] and abs(b['rect'].width-296)<.1 and b['rect'].height>10]


def inspect_book(rows):
    assert read(Path('cpp23-v11.typ')) == book.source(rows)
    d = pdf.open('cpp23-v11.pdf')
    assert len(d)==40 and [p for _,_,p in d.get_toc()]==list(range(2,41))
    for p,pg in enumerate(d,1):
        assert pg.rect.width==332
        pg.get_pixmap(matrix=pdf.Matrix(.75,.75))
        for b in pg.get_text('dict',clip=pdf.INFINITE_RECT())['blocks']:
            for line in b.get('lines',[]):
                for s in line['spans']:
                    a,bottom,c,top=s['bbox']
                    assert 14<=a<c<=318 and 2<bottom<top<pg.rect.height-3 and '\ufffd' not in s['text'],(p,s)
        links=pg.get_links()
        assert all(l['kind']==1 and l['from'] in pg.rect and 0<=l['page']<40 for l in links)
        if p>1:
            assert [l['page']+1 for l in links[-5:]]==[2,3,34,39,p+1 if p<40 else 2],p
        if p==2:
            assert {*range(3,35),39,40} <= {l['page']+1 for l in links}
        if 4<=p<=33:
            r=rows[p-4]
            first,*rest=panels(pg)
            assert lines(first)==lines(r['code']),(p,first)
            for data,result,label in [(*r['demo'],'OUTPUT'),(*r['checks'][0],'EXPECTED')]:
                if data:
                    header='DATA.TXT' if p==28 else 'INPUT'
                    assert flat(rest.pop(0))==flat(header+' '+data),p
                assert flat(rest.pop(0))==flat(label+' '+result),p
                if label=='OUTPUT':
                    assert rest[:3]==[piece for piece,_ in r['notes']],p
                    del rest[:3]
                    assert 'work/'+r['n']+'.cpp' in rest.pop(0),p
            assert not rest,p
    for p,name in [(35,'stock.hpp'),(36,'stock.cpp'),(37,'main.cpp'),(38,'CMakeLists.txt')]:
        assert lines(read(root/'stockroom'/name)) in [lines(s) for s in panels(d[p-1])],name
    print('40 pages: checked all listings, 90 snippets, exercise I/O, project files, links and page bounds')


def inspect_kit(rows):
    with ZipFile('cpp23-v11-examples.zip') as z:
        files=course.kit(rows)
        assert z.testzip() is None and len(z.namelist())==len(files)
        for name,data in files.items():
            assert z.read('cpp23-v11/'+name).decode()==data,name
    with TemporaryDirectory() as tmp:
        # A distinct implementation must pass. An almost-correct cutoff must fail specifically at equality.
        def shipping(operator):
            path=Path(tmp)/'delivery.cpp'
            path.write_text('#include <iostream>\nint main() { int n; std::cin >> n; '
                            f'std::cout << (n {operator} 5000 ? 0 : 350); }}\n',encoding='utf-8')
            return sp.run([sys.executable,root/'tests/check.py','07',path],capture_output=True,text=True,timeout=180)
        good,bad=shipping('>='),shipping('>')
        assert good.returncode==0 and bad.returncode==1 and "'5000'" in bad.stdout,(good,bad)
    print('Practice kit: all archived sources match; alternate answer accepted, boundary mistake caught')


def inspect_site(rows):
    html=read(Path('index.html'))
    assert html==read(Path('cpp23-v11.html'))==site_v11.website(rows)
    assert '<script' not in html and '@@' not in html
    with sync_playwright() as pw:
        browser=pw.chromium.launch(channel=os.environ.get('BROWSER_CHANNEL') or None)
        tab=browser.new_page(viewport={'width':1240,'height':850},java_script_enabled=False,offline=True)
        tab.set_default_timeout(12000)
        tab.goto(Path('index.html').resolve().as_uri())
        assert tab.evaluate('Array.from(document.links).every(a=>a.hasAttribute("download") || document.getElementById(a.hash.slice(1)))')
        for r in rows:
            n=r['n']
            unit=tab.locator('#lesson-'+n)
            assert unit.locator('.learn .source').inner_text()==r['code'],n
            unit.locator('.write-tab').click()
            assert unit.locator('textarea').input_value()==r['starter'],n
            assert unit.locator('tbody tr').count()==len(r['checks'])
            assert not unit.locator('.solution .source').is_visible()
            unit.locator('.solution summary').click()
            assert unit.locator('.solution .source').inner_text()==r['solution'],n
            unit.locator('.finish input').check()
            unit.locator('.finish a').click()
        assert tab.locator('#project').is_visible()
        assert tab.locator('#project tbody tr').count()==1+len(course.project_cases())
        tab.locator('header a[href="#setup"]').click()
        with tab.expect_download() as download:
            tab.locator('[download]').click()
        assert download.value.path().read_bytes()==Path('cpp23-v11-examples.zip').read_bytes()
        tab.locator('.brand').click()
        unit=tab.locator('#lesson-01')
        unit.locator('.write-tab').click()
        unit.locator('textarea').fill('my draft')
        unit.locator('.learn-tab').click()
        unit.locator('.write-tab').click()
        assert unit.locator('textarea').input_value()=='my draft'
        unit.locator('button').click()
        assert unit.locator('textarea').input_value()==rows[0]['starter']
        tab.locator('.theme').click()
        for width in (320,390,810,1280):
            tab.set_viewport_size({'width':width,'height':800})
            for target in ['#write-13','#learn-22','#project','#lessons','#older','#setup']:
                tab.evaluate('t=>document.querySelector(`a[href="${t}"]`).click()',target)
                assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),(target,width)
        browser.close()
    print('Offline: 30 lessons, editors, answers, project, embedded ZIP, drafts and mobile widths verified')


if __name__=='__main__':
    data=course.lessons()
    inspect_book(data)
    inspect_kit(data)
    inspect_site(data)
